import { NextRequest, NextResponse } from 'next/server';
import { ExcelService } from '@/lib/excel-service';

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const type = (searchParams.get('type') || 'siswa').toLowerCase();

    let buffer: Buffer;
    let filename = `Template_Import_${type}_2026.xlsx`;

    if (type.includes('guru') || type.includes('gtk')) {
      buffer = await ExcelService.createGtkTemplate();
      filename = 'Template_Import_Guru_GTK_2026.xlsx';
    } else if (type.includes('rombel') || type.includes('kelas')) {
      buffer = await ExcelService.createRombelTemplate();
      filename = 'Template_Import_Rombel_2026.xlsx';
    } else if (type.includes('mapel') || type.includes('pelajaran')) {
      buffer = await ExcelService.createMapelTemplate();
      filename = 'Template_Import_Mata_Pelajaran_2026.xlsx';
    } else if (type.includes('jadwal')) {
      buffer = await ExcelService.createJadwalTemplate();
      filename = 'Template_Import_Jadwal_Pelajaran_2026.xlsx';
    } else {
      // Default: Siswa (14 kolom standar Dapodik)
      buffer = await ExcelService.createSiswaTemplate();
      filename = 'Template_Import_Siswa_2026.xlsx';
    }

    return new NextResponse(buffer as any, {
      status: 200,
      headers: {
        'Content-Type': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'Content-Disposition': `attachment; filename="${filename}"`,
        'Cache-Control': 'no-cache, no-store, must-revalidate',
      },
    });
  } catch (error: any) {
    console.error('[EXCEL-TEMPLATE-ERROR]', error);
    return NextResponse.json(
      { success: false, message: 'Gagal membuat file template Excel: ' + (error?.message || error) },
      { status: 500 }
    );
  }
}

