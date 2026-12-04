import { NextRequest } from 'next/server';
import prisma from '@/lib/db';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { getWibDateString } from '@/lib/date-wib';

const ALLOWED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.WAKA_SARPRAS,
  Role.WAKA_HUMAS,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
  Role.WALI_KELAS,
  Role.GURU,
  Role.GURU_BK,
  Role.KOORDINATOR_BK,
  Role.KEPALA_BENGKEL,
  Role.KEPALA_LAB_KOMPUTER,
  Role.KEPALA_LAB_IPAS,
  Role.TEKNISI_LABORAN,
  Role.KTU,
  Role.STAF_TU,
  Role.BENDAHARA,
];

// GET /api/tugas-tambahan?roleJabatan=WAKA_KURIKULUM&tahunAjaran=2026/2027
export async function GET(request: NextRequest) {
  try {
    const auth = authorize(request, ALLOWED_ROLES);
    const { searchParams } = new URL(request.url);

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const defaultTenant = await prisma.tenant.findFirst({
        where: { OR: [{ kode: 'SMK-DW-KROMENGAN' }, { kode: 'SMK-SAS-1' }] },
      });
      tenantId = defaultTenant?.id || (await prisma.tenant.findFirst())?.id || null;
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const roleJabatan = searchParams.get('roleJabatan');
    const gtkId = searchParams.get('gtkId');
    const status = searchParams.get('status');
    const tahunAjaran = searchParams.get('tahunAjaran') || '2026/2027';

    // Auto-seed if empty
    const totalExisting = await prisma.tugasTambahan.count({ where: { tenantId } });
    if (totalExisting === 0) {
      // Auto-trigger internal seed
      const { DEFAULT_JOBDESK_TEMPLATES } = await import('./seed/route');
      for (const item of DEFAULT_JOBDESK_TEMPLATES) {
        await prisma.tugasTambahan.create({
          data: {
            tenantId,
            tahunAjaran: '2026/2027',
            semester: 1,
            roleJabatan: item.roleJabatan,
            urutan: item.urutan,
            judulTugas: item.judulTugas,
            kategori: item.kategori,
            deskripsi: item.deskripsi,
            targetOutput: item.targetOutput,
            bobotKpi: item.bobotKpi,
            status: item.status,
          },
        });
      }
    }

    const whereClause: any = { tenantId, tahunAjaran };

    if (roleJabatan && roleJabatan !== 'SEMUA') {
      whereClause.roleJabatan = roleJabatan.toUpperCase();
    }

    if (gtkId) {
      whereClause.gtkId = gtkId;
    }

    if (status && status !== 'SEMUA') {
      whereClause.status = status.toUpperCase();
    }

    const tasks = await prisma.tugasTambahan.findMany({
      where: whereClause,
      include: {
        gtk: {
          select: {
            id: true,
            namaLengkap: true,
            nip: true,
            jabatan: true,
            foto: true,
          },
        },
      },
      orderBy: [{ roleJabatan: 'asc' }, { urutan: 'asc' }],
    });

    // 1. Group tasks by roleJabatan to calculate sequential locking state accurately
    const tasksByRole: { [key: string]: typeof tasks } = {};
    for (const t of tasks) {
      const rKey = t.roleJabatan;
      if (!tasksByRole[rKey]) tasksByRole[rKey] = [];
      tasksByRole[rKey].push(t);
    }

    // 2. Validate and enforce sequential lock state
    const processedTasks: any[] = [];
    let totalWeight = 0;
    let approvedWeight = 0;
    let weightedScoreSum = 0;
    let approvedCount = 0;
    let pendingValidationCount = 0;
    let inProgressCount = 0;
    let lockedCount = 0;
    let openCount = 0;

    for (const rKey in tasksByRole) {
      const roleGroup = tasksByRole[rKey].sort((a: any, b: any) => a.urutan - b.urutan);
      let previousTaskApproved = true; // Urutan 1 selalu bisa dibuka jika belum mulai

      for (let i = 0; i < roleGroup.length; i++) {
        const t = roleGroup[i];
        totalWeight += t.bobotKpi;

        let computedStatus = t.status;
        let isExecutable = false;

        if (t.status === 'DISETUJUI') {
          approvedCount++;
          approvedWeight += t.bobotKpi;
          const score = t.nilaiSkor ?? 90;
          weightedScoreSum += score * t.bobotKpi;
          previousTaskApproved = true;
        } else if (t.status === 'MENUNGGU_VALIDASI') {
          pendingValidationCount++;
          previousTaskApproved = false;
        } else if (t.status === 'SEDANG_DIKERJAKAN') {
          inProgressCount++;
          isExecutable = true;
          previousTaskApproved = false;
        } else if (t.status === 'PERLU_REVISI') {
          isExecutable = true;
          previousTaskApproved = false;
        } else {
          // Status TERKUNCI atau TERBUKA
          if (previousTaskApproved) {
            computedStatus = 'TERBUKA';
            isExecutable = true;
            openCount++;
          } else {
            computedStatus = 'TERKUNCI';
            lockedCount++;
          }
          previousTaskApproved = false;
        }

        processedTasks.push({
          id: t.id,
          roleJabatan: t.roleJabatan,
          urutan: t.urutan,
          judulTugas: t.judulTugas,
          kategori: t.kategori || 'JOBDESK',
          deskripsi: t.deskripsi,
          targetOutput: t.targetOutput || '',
          deadline: t.deadline ? getWibDateString(t.deadline) : null,
          bobotKpi: t.bobotKpi,
          status: computedStatus,
          isExecutable,
          tanggalMulai: t.tanggalMulai ? t.tanggalMulai.toISOString() : null,
          tanggalSelesai: t.tanggalSelesai ? t.tanggalSelesai.toISOString() : null,
          laporanHasil: t.laporanHasil || '',
          buktiFisikUrl: t.buktiFisikUrl || '',
          buktiFisikType: t.buktiFisikType || 'FOTO',
          buktiFisikVideoLink: t.buktiFisikVideoLink || '',
          namaFileBukti: t.namaFileBukti || '',
          catatanValidasi: t.catatanValidasi || '',
          nilaiSkor: t.nilaiSkor,
          divalidasiOleh: t.divalidasiOleh || '',
          tanggalValidasi: t.tanggalValidasi ? t.tanggalValidasi.toISOString() : null,
          gtk: t.gtk,
        });
      }
    }

    // 3. Compute Cumulative KPI & Performance Metrics
    const kpiPercent = totalWeight > 0 ? Math.round((approvedWeight / totalWeight) * 100) : 0;
    const averageScore = approvedWeight > 0 ? Math.round((weightedScoreSum / approvedWeight) * 10) / 10 : 0;

    let predikatKinerja = 'Cukup';
    if (kpiPercent >= 90) predikatKinerja = 'Istimewa (Sangat Memuaskan)';
    else if (kpiPercent >= 80) predikatKinerja = 'Amat Baik';
    else if (kpiPercent >= 70) predikatKinerja = 'Baik';

    let statusInsentifBonus = 'Dalam Progres Capaian';
    if (kpiPercent >= 90) {
      statusInsentifBonus = 'Memenuhi Syarat 100% Insentif Penuh & Bonus Tahunan';
    } else if (kpiPercent >= 75) {
      statusInsentifBonus = 'Memenuhi Syarat 80% Insentif Proporsional';
    }

    return successResponse({
      summary: {
        totalTugas: processedTasks.length,
        disetujui: approvedCount,
        menungguValidasi: pendingValidationCount,
        sedangDikerjakan: inProgressCount,
        terbuka: openCount,
        terkunci: lockedCount,
        kpiPercent,
        averageScore,
        predikatKinerja,
        statusInsentifBonus,
        kontribusiRaporMutu: `${Math.round((kpiPercent * 0.95))}% (Kategori Terakreditasi Unggul)`,
      },
      tasks: processedTasks,
    }, 'Daftar Tugas Tambahan & KPI berhasil dimuat');
  } catch (error) {
    return handleApiError(error);
  }
}

// POST /api/tugas-tambahan
// Menambah tugas baru ke urutan oleh Kepala Sekolah/Admin
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
    ]);

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const defaultTenant = await prisma.tenant.findFirst();
      tenantId = defaultTenant?.id || null;
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    const body = await request.json();
    const { roleJabatan, judulTugas, deskripsi, targetOutput, deadline, bobotKpi, gtkId, kategori } = body;

    if (!roleJabatan || !judulTugas || !deskripsi) {
      return errorResponse('Jabatan, Judul Tugas, dan Deskripsi Jobdesk wajib diisi', 400);
    }

    // Hitung urutan terakhir untuk roleJabatan ini
    const lastTask = await prisma.tugasTambahan.findFirst({
      where: { tenantId, roleJabatan: roleJabatan.toUpperCase() },
      orderBy: { urutan: 'desc' },
    });

    const nextUrutan = (lastTask?.urutan ?? 0) + 1;

    // Jika ini tugas pertama di role tersebut, status = TERBUKA, jika urutan > 1, status = TERKUNCI
    const initialStatus = nextUrutan === 1 ? 'TERBUKA' : 'TERKUNCI';

    const newTask = await prisma.tugasTambahan.create({
      data: {
        tenantId,
        tahunAjaran: body.tahunAjaran || '2026/2027',
        semester: body.semester || 1,
        roleJabatan: roleJabatan.toUpperCase(),
        gtkId: gtkId || null,
        urutan: nextUrutan,
        judulTugas,
        kategori: kategori || 'JOBDESK',
        deskripsi,
        targetOutput: targetOutput || null,
        deadline: deadline ? new Date(deadline) : null,
        bobotKpi: bobotKpi ? parseFloat(bobotKpi) : 10.0,
        status: initialStatus,
      },
    });

    return successResponse(newTask, `Tugas Tambahan ke-${nextUrutan} untuk ${roleJabatan} berhasil ditambahkan`, 201);
  } catch (error) {
    return handleApiError(error);
  }
}
