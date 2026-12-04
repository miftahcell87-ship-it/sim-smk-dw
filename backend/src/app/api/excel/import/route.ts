import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { authorize, hashPassword } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import { ExcelService } from '@/lib/excel-service';

export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request, [
      Role.SUPER_ADMIN,
      Role.ADMIN_SEKOLAH,
      Role.KEPALA_SEKOLAH,
      Role.WAKA_KURIKULUM,
      Role.WAKA_KESISWAAN,
      Role.KTU,
      Role.OPERATOR,
    ]);

    let tenantId = auth.tenantId;
    if (!tenantId) {
      const defaultTenant = await prisma.tenant.findFirst({
        where: {
          OR: [
            { kode: 'SMK-DW-KROMENGAN' },
            { kode: 'SMK-SAS-1' },
          ],
        },
      });
      tenantId = defaultTenant?.id || (await prisma.tenant.findFirst())?.id || null;
    }

    if (!tenantId) {
      return errorResponse('Tenant ID tidak ditemukan', 400);
    }

    // Parse Body (JSON with base64 or FormData)
    const contentType = request.headers.get('content-type') || '';
    let buffer: Buffer;
    let type = 'siswa';
    let overwrite = true;
    let autoGenerateAccount = true;
    let syncPhotos = true;
    let previewOnly = false;
    let filename = '';
    let customRows: any[] | null = null;

    if (contentType.includes('application/json')) {
      const body = await request.json();
      type = (body.type || body.kategori || 'siswa').toLowerCase();
      overwrite = body.overwrite ?? true;
      autoGenerateAccount = body.autoGenerateAccount ?? true;
      syncPhotos = body.syncPhotos ?? true;
      previewOnly = body.previewOnly ?? false;
      filename = body.filename || '';
      customRows = body.customRows || null;

      if (!body.base64) {
        return errorResponse('Berkas Excel/CSV belum dipilih. Sertakan payload base64 berkas.', 400);
      }
      const cleanBase64 = body.base64.replace(/^data:.*?;base64,/, '');
      buffer = Buffer.from(cleanBase64, 'base64');
    } else {
      // Multipart/Form-Data
      const formData = await request.formData();
      const file = formData.get('file') as File | null;
      type = ((formData.get('type') || formData.get('kategori') || 'siswa') as string).toLowerCase();
      overwrite = formData.get('overwrite') === 'true';
      autoGenerateAccount = formData.get('autoGenerateAccount') !== 'false';
      syncPhotos = formData.get('syncPhotos') !== 'false';
      previewOnly = formData.get('previewOnly') === 'true';

      if (!file) {
        return errorResponse('Berkas file tidak ditemukan dalam permintaan unggah', 400);
      }
      filename = file.name;
      const arrayBuffer = await file.arrayBuffer();
      buffer = Buffer.from(arrayBuffer);
    }

    // 1. Parsing Berkas Sesuai Kategori
    let parsedRows: any[] = [];
    if (type.includes('guru') || type.includes('gtk')) {
      parsedRows = await ExcelService.parseGtkExcel(buffer);
    } else if (type.includes('rombel') || type.includes('kelas')) {
      parsedRows = await ExcelService.parseRombelExcel(buffer);
    } else if (type.includes('mapel') || type.includes('pelajaran')) {
      parsedRows = await ExcelService.parseMapelExcel(buffer);
    } else if (type.includes('jadwal')) {
      parsedRows = await ExcelService.parseJadwalExcel(buffer);
    } else {
      // Default: Siswa
      parsedRows = await ExcelService.parseSiswaExcel(buffer);
    }

    // Filter baris sesuai customRows jika pengguna menghapus nama siswa di pratinjau modal
    if (customRows && Array.isArray(customRows)) {
      if (type.includes('guru') || type.includes('gtk')) {
        const allowed = new Set(customRows.map(r => String(r.nip || r.col1 || '').trim()));
        parsedRows = parsedRows.filter(r => allowed.has(String(r.nip || '').trim()));
      } else if (type.includes('rombel') || type.includes('kelas')) {
        const allowed = new Set(customRows.map(r => String(r.nama || r.col1 || '').trim()));
        parsedRows = parsedRows.filter(r => allowed.has(String(r.nama || '').trim()));
      } else if (type.includes('mapel') || type.includes('pelajaran')) {
        const allowed = new Set(customRows.map(r => String(r.kode || r.col1 || '').trim()));
        parsedRows = parsedRows.filter(r => allowed.has(String(r.kode || '').trim()));
      } else if (type.includes('jadwal')) {
        const allowed = new Set(customRows.map(r => String(r.col1 || '').trim()));
        parsedRows = parsedRows.filter(r => allowed.has(String(r.col1 || '').trim()));
      } else {
        const allowedNis = new Set(customRows.map(r => String(r.nis || '').trim()).filter(Boolean));
        const allowedNama = new Set(customRows.map(r => String(r.nama || '').trim()).filter(Boolean));
        parsedRows = parsedRows.filter(r => 
          (r.nis && allowedNis.has(String(r.nis).trim())) || 
          (r.nama && allowedNama.has(String(r.nama).trim()))
        );
      }
    }

    if (parsedRows.length === 0) {
      return errorResponse('Tidak ada baris data valid yang terdeteksi dalam berkas Excel/CSV ini. Pastikan menggunakan format template resmi.', 422);
    }

    // 2. Mode Pratinjau (Preview Only)
    if (previewOnly) {
      return successResponse({
        filename,
        totalRows: parsedRows.length,
        previewRows: parsedRows.slice(0, 50),
        message: `Berhasil mendeteksi ${parsedRows.length} baris data siap diimpor`,
      });
    }

    // 3. Mode Impor Nyata (Simpan ke Database PostgreSQL)
    let insertedCount = 0;
    let updatedCount = 0;

    if (type.includes('guru') || type.includes('gtk')) {
      for (const row of parsedRows) {
        try {
          const nip = row.nip ? String(row.nip).trim() : null;
          const nik = row.nik ? String(row.nik).trim() : null;
          const nama = String(row.nama || 'Pendidik').trim();
          const email = row.email || (nip ? `guru.${nip}@smkdwkromengan.sch.id` : `guru.${Date.now()}@smkdw.id`);
          const password = row.password || 'password123';
          const username = nip ? `guru.${nip}` : `guru.${email.split('@')[0]}`;

          // Check existing GTK
          let existingGtk = null;
          if (nip) {
            existingGtk = await prisma.gtk.findFirst({
              where: { tenantId, nip },
              include: { user: true },
            });
          }

          if (existingGtk && !overwrite) continue;

          if (existingGtk && overwrite) {
            await prisma.gtk.update({
              where: { id: existingGtk.id },
              data: {
                namaLengkap: nama,
                nik,
                jenisKelamin: row.jk,
                tempatLahir: row.tempatLahir,
                statusKepegawaian: row.statusKepegawaian,
                sertifikasi: row.sertifikasi,
                jabatan: row.jabatan,
                bidangKeahlian: row.mapel,
                telepon: row.telepon,
                email,
              },
            });
            updatedCount++;
          } else {
            // Create user login or link
            let userId: string;
            const existingUser = await prisma.user.findFirst({
              where: { tenantId, username },
              include: { gtk: true },
            });

            if (existingUser) {
              userId = existingUser.id;
              if (existingUser.gtk) {
                // GTK sudah ada pada user ini, perbarui datanya
                await prisma.gtk.update({
                  where: { id: existingUser.gtk.id },
                  data: {
                    namaLengkap: nama,
                    nik,
                    jenisKelamin: row.jk,
                    tempatLahir: row.tempatLahir,
                    statusKepegawaian: row.statusKepegawaian,
                    sertifikasi: row.sertifikasi,
                    jabatan: row.jabatan,
                    bidangKeahlian: row.mapel,
                    telepon: row.telepon,
                    email,
                  },
                });
                updatedCount++;
                continue;
              }
            } else {
              const hashed = await hashPassword(password);
              const u = await prisma.user.create({
                data: {
                  tenantId,
                  username,
                  email,
                  password: hashed,
                  nama,
                  role: Role.GURU,
                  isActive: true,
                },
              });
              userId = u.id;
            }

            await prisma.gtk.create({
              data: {
                tenantId,
                userId,
                nip,
                nik,
                namaLengkap: nama,
                jenisKelamin: row.jk,
                tempatLahir: row.tempatLahir,
                statusKepegawaian: row.statusKepegawaian,
                sertifikasi: row.sertifikasi,
                jabatan: row.jabatan,
                bidangKeahlian: row.mapel,
                telepon: row.telepon,
                email,
              },
            });
            insertedCount++;
          }
        } catch (e) {
          console.warn('[IMPORT-GTK-ROW-ERR]', e);
        }
      }
    } else if (type.includes('rombel') || type.includes('kelas')) {
      // Find or create default tahun ajaran
      let ta = await prisma.tahunAjaran.findFirst({
        where: { tenantId, isActive: true },
      });
      if (!ta) {
        ta = await prisma.tahunAjaran.findFirst({ where: { tenantId } });
      }
      const taId = ta?.id || 'ta-2026';

      for (const row of parsedRows) {
        try {
          const nama = String(row.nama || row.col1 || '').trim();
          if (!nama) continue;

          const existing = await prisma.rombel.findFirst({
            where: { tenantId, nama, tahunAjaranId: taId },
          });

          if (existing && overwrite) {
            await prisma.rombel.update({
              where: { id: existing.id },
              data: {
                tingkat: row.tingkat || 10,
                kapasitas: row.kapasitas || 36,
              },
            });
            updatedCount++;
          } else if (!existing) {
            await prisma.rombel.create({
              data: {
                tenantId,
                nama,
                tingkat: row.tingkat || 10,
                tahunAjaranId: taId,
                kapasitas: row.kapasitas || 36,
              },
            });
            insertedCount++;
          }
        } catch (e) {
          console.warn('[IMPORT-ROMBEL-ROW-ERR]', e);
        }
      }
    } else if (type.includes('mapel') || type.includes('pelajaran')) {
      for (const row of parsedRows) {
        try {
          const kode = String(row.kode || row.col1 || '').trim();
          const nama = String(row.nama || row.col2 || '').trim();
          if (!kode || !nama) continue;

          const existing = await prisma.mataPelajaran.findFirst({
            where: { tenantId, kode },
          });

          if (existing && overwrite) {
            await prisma.mataPelajaran.update({
              where: { id: existing.id },
              data: {
                nama,
                kelompok: row.kelompok,
                jamPerMinggu: row.jamPerMinggu || 4,
              },
            });
            updatedCount++;
          } else if (!existing) {
            await prisma.mataPelajaran.create({
              data: {
                tenantId,
                kode,
                nama,
                kelompok: row.kelompok,
                jamPerMinggu: row.jamPerMinggu || 4,
                isActive: true,
              },
            });
            insertedCount++;
          }
        } catch (e) {
          console.warn('[IMPORT-MAPEL-ROW-ERR]', e);
        }
      }
    } else if (type.includes('jadwal')) {
      for (const row of parsedRows) {
        try {
          const hari = String(row.hari || 'Senin').trim();
          const jamKe = parseInt(row.jamKe || 1, 10);
          const jamMulai = String(row.jamMulai || '07:00').trim();
          const jamSelesai = String(row.jamSelesai || '08:30').trim();
          const rombelNama = String(row.rombel || '').trim();
          const mapelNama = String(row.mapel || '').trim();
          const guruNama = String(row.guru || '').trim();
          const ruangan = String(row.ruangan || 'Ruang Kelas').trim();

          // Find or create Rombel
          let rombel = await prisma.rombel.findFirst({
            where: { tenantId, nama: { equals: rombelNama, mode: 'insensitive' } },
          });
          if (!rombel && rombelNama) {
            let ta = await prisma.tahunAjaran.findFirst({ where: { tenantId } });
            rombel = await prisma.rombel.create({
              data: { tenantId, nama: rombelNama, tingkat: 10, tahunAjaranId: ta?.id || 'ta-2026' },
            });
          }

          // Find or create Mapel
          let mapel = await prisma.mataPelajaran.findFirst({
            where: {
              tenantId,
              OR: [
                { nama: { equals: mapelNama, mode: 'insensitive' } },
                { kode: { equals: mapelNama, mode: 'insensitive' } },
              ],
            },
          });
          if (!mapel && mapelNama) {
            const kodeGen = 'M-' + mapelNama.substring(0, 3).toUpperCase() + '-' + Math.floor(Math.random() * 90 + 10);
            mapel = await prisma.mataPelajaran.create({
              data: { tenantId, kode: kodeGen, nama: mapelNama, kelompok: 'Kejuruan (C)', jamPerMinggu: 4 },
            });
          }

          // Find or create GTK
          let guru = await prisma.gtk.findFirst({
            where: {
              tenantId,
              OR: [
                { namaLengkap: { contains: guruNama, mode: 'insensitive' } },
                { nip: guruNama },
              ],
            },
          });
          if (!guru) {
            guru = await prisma.gtk.findFirst({ where: { tenantId } });
          }

          if (rombel && mapel && guru) {
            const existing = await prisma.jadwalPelajaran.findFirst({
              where: {
                tenantId,
                rombelId: rombel.id,
                hari,
                jamKe,
              },
            });

            if (existing && overwrite) {
              await prisma.jadwalPelajaran.update({
                where: { id: existing.id },
                data: {
                  jamMulai,
                  jamSelesai,
                  mapelId: mapel.id,
                  guruId: guru.id,
                  ruangan,
                },
              });
              updatedCount++;
            } else if (!existing) {
              await prisma.jadwalPelajaran.create({
                data: {
                  tenantId,
                  tahunAjaran: '2026/2027',
                  hari,
                  jamKe,
                  jamMulai,
                  jamSelesai,
                  rombelId: rombel.id,
                  mapelId: mapel.id,
                  guruId: guru.id,
                  ruangan,
                },
              });
              insertedCount++;
            }
          }
        } catch (e) {
          console.warn('[IMPORT-JADWAL-ROW-ERR]', e);
        }
      }
    } else {
      // SISWA IMPORT
      for (const row of parsedRows) {
        try {
          const nis = row.nis ? String(row.nis).trim() : null;
          const nisn = row.nisn ? String(row.nisn).trim() : null;
          const nama = String(row.nama || 'Siswa Baru').trim();
          const email = row.email || (nis ? `siswa.${nis}@siswa.smkdwkromengan.sch.id` : `siswa.${Date.now()}@smkdw.id`);
          const password = row.password || 'password123';
          const username = nis ? `siswa.${nis}` : `siswa.${email.split('@')[0]}`;

          // Cocokkan Rombel
          let rombelId: string | null = null;
          if (row.rombel) {
            const foundR = await prisma.rombel.findFirst({
              where: { tenantId, nama: { equals: String(row.rombel).trim(), mode: 'insensitive' } },
            });
            if (foundR) rombelId = foundR.id;
          }

          let existingSiswa = null;
          if (nis || nisn) {
            existingSiswa = await prisma.siswa.findFirst({
              where: {
                tenantId,
                OR: [
                  ...(nis ? [{ nis }] : []),
                  ...(nisn ? [{ nisn }] : []),
                ],
              },
              include: { user: true },
            });
          }

          if (existingSiswa && !overwrite) continue;

          if (existingSiswa && overwrite) {
            await prisma.siswa.update({
              where: { id: existingSiswa.id },
              data: {
                namaLengkap: nama,
                nis,
                nisn,
                jenisKelamin: row.jk,
                tempatLahir: row.tempatLahir,
                agama: row.agama,
                alamat: row.alamat,
                teleponOrtu: row.waOrtu,
                foto: syncPhotos && row.foto ? row.foto : existingSiswa.foto,
                ...(rombelId ? { rombelId } : {}),
              },
            });
            if (existingSiswa.user && row.foto && syncPhotos) {
              await prisma.user.update({
                where: { id: existingSiswa.userId },
                data: { avatar: row.foto },
              });
            }
            updatedCount++;
          } else {
            // Create user account or link
            let userId: string;
            const existingU = await prisma.user.findFirst({
              where: { tenantId, username },
              include: { siswa: true },
            });

            if (existingU) {
              userId = existingU.id;
              if (existingU.siswa) {
                // Akun sudah memiliki data siswa, perbarui agar sinkron
                await prisma.siswa.update({
                  where: { id: existingU.siswa.id },
                  data: {
                    namaLengkap: nama,
                    nis,
                    nisn,
                    jenisKelamin: row.jk,
                    tempatLahir: row.tempatLahir,
                    agama: row.agama,
                    alamat: row.alamat,
                    teleponOrtu: row.waOrtu,
                    foto: syncPhotos && row.foto ? row.foto : existingU.siswa.foto,
                    ...(rombelId ? { rombelId } : {}),
                  },
                });
                updatedCount++;
                continue;
              }
            } else {
              const hashed = await hashPassword(password);
              const u = await prisma.user.create({
                data: {
                  tenantId,
                  username,
                  email,
                  password: hashed,
                  nama,
                  role: Role.SISWA,
                  isActive: true,
                  avatar: syncPhotos && row.foto ? row.foto : null,
                },
              });
              userId = u.id;
            }

            await prisma.siswa.create({
              data: {
                tenantId,
                userId,
                namaLengkap: nama,
                nis,
                nisn,
                jenisKelamin: row.jk,
                tempatLahir: row.tempatLahir,
                agama: row.agama,
                alamat: row.alamat,
                teleponOrtu: row.waOrtu,
                foto: row.foto || null,
                rombelId,
              },
            });
            insertedCount++;
          }
        } catch (e) {
          console.warn('[IMPORT-SISWA-ROW-ERR]', e);
        }
      }
    }

    // Catat Audit Log
    try {
      await prisma.logActivity.create({
        data: {
          tenantId,
          userId: auth.userId,
          action: `IMPORT_EXCEL_${type.toUpperCase()}`,
          module: 'MASTER_DATA',
          detail: `Impor Excel ${type}: ${insertedCount} baru ditambahkan, ${updatedCount} diperbarui dari berkas '${filename || 'upload.xlsx'}'`,
          ipAddress: request.headers.get('x-forwarded-for') || 'unknown',
        },
      });
    } catch (_) {}

    return successResponse({
      totalRows: parsedRows.length,
      insertedCount,
      updatedCount,
      data: parsedRows,
      message: `Berhasil mengimpor data ${type}: ${insertedCount} data baru berhasil ditambahkan, ${updatedCount} data diperbarui ke database.`,
    });
  } catch (error) {
    return handleApiError(error);
  }
}

