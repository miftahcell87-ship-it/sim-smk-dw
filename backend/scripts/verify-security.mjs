#!/usr/bin/env node
/**
 * SIM-SMK SAS — Permanent Automated Security & E2E Regression Suite
 * Usage: npm run test:security (or BASE_WEB=http://localhost:3300 node scripts/verify-security.mjs)
 */
import zlib from 'zlib';

const BASE_WEB = process.env.BASE_WEB || 'http://localhost:3300';
const BASE_API = `${BASE_WEB}/api`;

let passed = 0;
let failed = 0;

function check(name, cond, detail = '') {
  if (cond) {
    passed++;
    console.log(`  [PASS] ${name}`);
  } else {
    failed++;
    console.error(`  [FAIL] ${name}${detail ? ` -> ${detail}` : ''}`);
  }
}

async function req(url, { method = 'GET', token = null, body = null, headers = {} } = {}) {
  const hdrs = { ...headers };
  if (token) hdrs['Authorization'] = `Bearer ${token}`;
  let payload;
  if (body !== null) {
    payload = JSON.stringify(body);
    hdrs['Content-Type'] = 'application/json';
  }
  const resp = await fetch(url, { method, headers: hdrs, body: payload });
  const buf = Buffer.from(await resp.arrayBuffer());
  const outHeaders = {};
  resp.headers.forEach((v, k) => { outHeaders[k.toLowerCase()] = v; });
  return { status: resp.status, buf, text: buf.toString('utf8'), headers: outHeaders };
}

async function login(username, password = 'password123', ip = '198.51.100.10') {
  const r = await req(`${BASE_API}/auth/login`, {
    method: 'POST',
    body: { username, password },
    headers: { 'CF-Connecting-IP': ip },
  });
  if (r.status !== 200) throw new Error(`Login failed (${username}): HTTP ${r.status} ${r.text.slice(0, 150)}`);
  const j = JSON.parse(r.text);
  return { token: j.data.accessToken, user: j.data.user };
}

async function main() {
  console.log('========================================================================');
  console.log('SIM-SMK SAS — AUTOMATED SECURITY & RELIABILITY TEST SUITE');
  console.log(`Target: ${BASE_WEB}`);
  console.log('========================================================================');

  // 1. Webroot & Security Headers & CORS
  console.log('\n[1] Webroot Hygiene, Security Headers & CORS');
  for (const f of ['akun.txt', 'daftar-akun.txt', 'DAFTAR_AKUN_SMK_DHARMA_WANITA.txt']) {
    const r = await req(`${BASE_WEB}/${f}`);
    check(`GET /${f} blocked (404)`, r.status === 404, `got ${r.status}`);
  }
  const health = await req(`${BASE_API}/health`);
  check('GET /api/health returns 200', health.status === 200, `got ${health.status}`);
  check('X-Content-Type-Options: nosniff', Boolean(health.headers['x-content-type-options']?.includes('nosniff')), JSON.stringify(health.headers));
  check('X-Frame-Options: SAMEORIGIN', Boolean(health.headers['x-frame-options']?.includes('SAMEORIGIN')), JSON.stringify(health.headers));

  const evilCors = await req(`${BASE_API}/health`, { headers: { Origin: 'https://evil.example' } });
  check('Untrusted Origin rejected by CORS', evilCors.headers['access-control-allow-origin'] !== 'https://evil.example');

  const goodCors = await req(`${BASE_API}/health`, { headers: { Origin: 'https://app.smkdw.id' } });
  check('Trusted Origin allowed by CORS', goodCors.headers['access-control-allow-origin'] === 'https://app.smkdw.id');

  const admin = await login('admin.dw', 'password123', '198.51.100.21');
  const siswa = await login('siswa.dw', 'password123', '198.51.100.22');

  // 2. One-Time Download Ticket (TTL 60s, single-use)
  console.log('\n[2] Single-Use Download Ticket Auth');
  const tktRes = await req(`${BASE_API}/auth/download-ticket`, { method: 'POST', token: admin.token });
  check('POST /api/auth/download-ticket -> 200', tktRes.status === 200, `got ${tktRes.status}`);
  if (tktRes.status === 200) {
    const ticket = JSON.parse(tktRes.text).data.ticket;
    const use1 = await req(`${BASE_API}/excel/export?type=siswa&ticket=${encodeURIComponent(ticket)}`);
    check('1st use of ?ticket= succeeds (200)', use1.status === 200 && use1.buf.length > 500, `got ${use1.status}`);
    const use2 = await req(`${BASE_API}/excel/export?type=siswa&ticket=${encodeURIComponent(ticket)}`);
    check('2nd replay of ?ticket= rejected (401)', use2.status === 401, `got ${use2.status}`);
  }

  // 3. Uploads E2E
  console.log('\n[3] Runtime Upload & Nginx Static Serving (/uploads/)');
  const unauthUp = await req(`${BASE_API}/upload`, { method: 'POST', body: { base64: 'aGVsbG8=', filename: 'x.png' } });
  check('Unauthenticated POST /api/upload -> 401', unauthUp.status === 401);

  const png1x1 = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
  const up = await req(`${BASE_API}/upload`, { method: 'POST', token: admin.token, body: { base64: png1x1, filename: 'ci_probe.png' } });
  check('Authenticated POST /api/upload -> 200', up.status === 200);
  if (up.status === 200) {
    const url = JSON.parse(up.text).data.url;
    const dl = await req(`${BASE_WEB}${url}`);
    check(`GET ${url} served live (200 + nosniff)`, dl.status === 200 && dl.buf.length > 20 && dl.headers['x-content-type-options'] === 'nosniff');
  }

  // 4. RBAC & IDOR
  console.log('\n[4] RBAC, CBT, RFID, IDOR & Input Validation');
  check('GET /api/cbt/bank-soal as SISWA -> 403', (await req(`${BASE_API}/cbt/bank-soal`, { token: siswa.token })).status === 403);
  check('GET /api/cbt/bank-soal as ADMIN -> 200', (await req(`${BASE_API}/cbt/bank-soal`, { token: admin.token })).status === 200);
  check('POST /api/rfid/tap as SISWA -> 403', (await req(`${BASE_API}/rfid/tap`, { method: 'POST', token: siswa.token, body: { uid: 'X' } })).status === 403);
  check('POST /api/rfid/tap unknown UID -> 404', (await req(`${BASE_API}/rfid/tap`, { method: 'POST', token: admin.token, body: { uid: 'UNKNOWN-CI-999' } })).status === 404);
  check('POST /api/tefa/pesanan as SISWA -> 403', (await req(`${BASE_API}/tefa/pesanan`, { method: 'POST', token: siswa.token, body: { pelanggan: 'X', itemPesanan: 'Y' } })).status === 403);
  check('PATCH /api/tefa/pesanan/x as SISWA -> 403', (await req(`${BASE_API}/tefa/pesanan/x`, { method: 'PATCH', token: siswa.token, body: { status: 'DIAMBIL_LUNAS' } })).status === 403);
  check('GET /api/keuangan/dps as SISWA -> 403', (await req(`${BASE_API}/keuangan/dps`, { token: siswa.token })).status === 403);
  check('GET /api/keuangan/tagihan-tahunan as SISWA -> 403', (await req(`${BASE_API}/keuangan/tagihan-tahunan`, { token: siswa.token })).status === 403);
  check('GET /api/laporan/pdf/rekap-absensi as SISWA -> 403', (await req(`${BASE_API}/laporan/pdf/rekap-absensi?format=html`, { token: siswa.token })).status === 403);
  check('POST /api/marketplace/produk negative price rejected (400)', (await req(`${BASE_API}/marketplace/produk`, { method: 'POST', token: siswa.token, body: { nama: 'Test', harga: -5000 } })).status === 400);
  check('POST /api/ewallet/pay negative nominal rejected (400)', (await req(`${BASE_API}/ewallet/pay`, { method: 'POST', token: siswa.token, body: { nominal: -1000 } })).status === 400);
  check('POST /api/absensi/gps invalid latitude rejected (400)', (await req(`${BASE_API}/absensi/gps`, { method: 'POST', token: siswa.token, body: { latitude: 999, longitude: 112 } })).status === 400);
  check('POST /api/helpdesk/ticket empty judul rejected (400)', (await req(`${BASE_API}/helpdesk/ticket`, { method: 'POST', token: siswa.token, body: { judul: '' } })).status === 400);
  check('POST /api/chat/messages empty content & file rejected (400)', (await req(`${BASE_API}/chat/messages`, { method: 'POST', token: siswa.token, body: { roomId: 'test-room' } })).status === 400);
  check('POST /api/bk/pelanggaran zero poin rejected (400)', (await req(`${BASE_API}/bk/pelanggaran`, { method: 'POST', token: admin.token, body: { siswaId: 's1', jenis: 'Terlambat', poin: 0 } })).status === 400);

  const m = await req(`${BASE_API}/master?type=siswa`, { token: admin.token });
  const rows = m.status === 200 ? (JSON.parse(m.text).data?.siswa || JSON.parse(m.text).data || []) : [];
  const other = rows.find((s) => s.userId !== siswa.user.id);
  if (other) {
    for (const ep of ['rapor', 'ijazah', 'skl']) {
      check(`IDOR blocked: SISWA -> /laporan/pdf/${ep}/<other> (403)`, (await req(`${BASE_API}/laporan/pdf/${ep}/${other.id}?format=html`, { token: siswa.token })).status === 403);
    }
  }
  for (const ep of ['rapor', 'ijazah', 'skl', 'kuitansi']) {
    check(`Nonexistent /laporan/pdf/${ep} -> 404`, (await req(`${BASE_API}/laporan/pdf/${ep}/nonexistent-999?format=html`, { token: admin.token })).status === 404);
  }

  // 5. XSS Escaping
  console.log('\n[5] XSS Escaping');
  const xss = '<img src=x onerror=alert(1)>';
  const enc = encodeURIComponent(xss);
  const ppdbX = await req(`${BASE_API}/laporan/pdf/ppdb/${enc}`);
  check('PPDB PDF XSS -> 404 & unreflected', ppdbX.status === 404 && !ppdbX.text.includes(xss));
  const legerX = await req(`${BASE_API}/laporan/pdf/leger/${enc}?format=html`, { token: admin.token });
  check('Leger PDF XSS escaped', legerX.status === 200 && !legerX.text.includes(xss) && legerX.text.includes('&lt;img'));
  const suratX = await req(`${BASE_API}/surat/generate`, { method: 'POST', token: admin.token, body: { templateId: 'SK-01', keperluan: xss, nomorSurat: xss } });
  const suratHtml = suratX.status === 200 ? JSON.parse(suratX.text).data?.html || '' : '';
  check('Surat Generate HTML XSS escaped', suratX.status === 200 && !suratHtml.includes(xss) && suratHtml.includes('&lt;img'));

  // 6. Backup & WhatsApp & e-Wallet
  console.log('\n[6] Real pg_dump Backup, WhatsApp Transparency & e-Wallet');
  const bck = await req(`${BASE_API}/system/backup`, { method: 'POST', token: admin.token, body: { action: 'CREATE_BACKUP' } });
  check('POST /api/system/backup CREATE_BACKUP -> 200', bck.status === 200);
  if (bck.status === 200) {
    const arch = JSON.parse(bck.text).archive;
    const dl = await req(`${BASE_WEB}${arch.downloadUrl}&token=${encodeURIComponent(admin.token)}`);
    let validDump = false;
    try {
      const sql = zlib.gunzipSync(dl.buf).toString('utf8');
      validDump = sql.includes('PostgreSQL database dump') || sql.includes('CREATE TABLE');
    } catch {}
    check('Instant backup is valid gzipped PostgreSQL dump', dl.status === 200 && arch.rawBytes > 5000 && validDump);
  }
  check('POST /api/system/backup RESTORE -> 501', (await req(`${BASE_API}/system/backup`, { method: 'POST', token: admin.token, body: { action: 'RESTORE' } })).status === 501);
  check('GET /api/whatsapp/send as SISWA -> 403', (await req(`${BASE_API}/whatsapp/send`, { token: siswa.token })).status === 403);
  const topup = await req(`${BASE_API}/ewallet/topup`, { method: 'POST', token: siswa.token, body: { nominal: 50000 } });
  check('Student e-Wallet topup forced PENDING', [200, 201].includes(topup.status) && JSON.parse(topup.text).data?.status === 'PENDING');

  console.log('\n========================================================================');
  console.log(`FINAL RESULT: ${passed} PASSED, ${failed} FAILED (Total: ${passed + failed})`);
  console.log('========================================================================');
  process.exit(failed === 0 ? 0 : 1);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
