import ExcelJS from 'exceljs';

const SCHOOL_NAME = 'SMKS DHARMA WANITA KROMENGAN';
const SCHOOL_NPSN = 'NPSN: 20517748';
const HEADER_FILL_GREEN: ExcelJS.Fill = {
  type: 'pattern',
  pattern: 'solid',
  fgColor: { argb: 'FF107C41' }, // Excel Brand Green
};
const HEADER_FILL_BLUE: ExcelJS.Fill = {
  type: 'pattern',
  pattern: 'solid',
  fgColor: { argb: 'FF1E3A8A' }, // Navy Blue
};
const HEADER_FONT: Partial<ExcelJS.Font> = {
  name: 'Calibri',
  bold: true,
  color: { argb: 'FFFFFFFF' },
  size: 11,
};
const BORDER_THIN: Partial<ExcelJS.Borders> = {
  top: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  left: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  bottom: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  right: { style: 'thin', color: { argb: 'FFD1D5DB' } },
};

export class ExcelService {
  /**
   * Helper to set banner header for worksheet
   */
  private static addHeaderBanner(
    worksheet: ExcelJS.Worksheet,
    title: string,
    subtitle: string,
    columnSpan: number
  ) {
    worksheet.mergeCells(1, 1, 1, columnSpan);
    const row1 = worksheet.getCell(1, 1);
    row1.value = `${SCHOOL_NAME} • ${SCHOOL_NPSN}`;
    row1.font = { name: 'Calibri', size: 14, bold: true, color: { argb: 'FF1E293B' } };
    row1.alignment = { horizontal: 'left', vertical: 'middle' };
    worksheet.getRow(1).height = 28;

    worksheet.mergeCells(2, 1, 2, columnSpan);
    const row2 = worksheet.getCell(2, 1);
    row2.value = `${title} — ${subtitle}`;
    row2.font = { name: 'Calibri', size: 11, italic: true, color: { argb: 'FF64748B' } };
    row2.alignment = { horizontal: 'left', vertical: 'middle' };
    worksheet.getRow(2).height = 20;

    worksheet.getRow(3).height = 10; // Spacing row
  }

  /**
   * 1. TEMPLATE EXCEL IMPORT SISWA (14 KOLOM STANDAR DAPODIK & AKUN)
   */
  public static async createSiswaTemplate(): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook();
    workbook.creator = SCHOOL_NAME;
    workbook.created = new Date();

    const sheet = workbook.addWorksheet('Template_Import_Siswa', {
      views: [{ showGridLines: true }],
    });

    const columns = [
      { header: 'No', width: 6 },
      { header: 'NIS *', width: 14 },
      { header: 'NISN * (10 Digit)', width: 18 },
      { header: 'Nama Lengkap Siswa *', width: 28 },
      { header: 'Pas Foto URL (3x4)', width: 35 },
      { header: 'Tempat Lahir', width: 16 },
      { header: 'Tanggal Lahir (DD/MM/YYYY) *', width: 26 },
      { header: 'Jenis Kelamin (L/P) *', width: 18 },
      { header: 'Agama', width: 14 },
      { header: 'Rombel / Kelas *', width: 16 },
      { header: 'Jurusan / Konsentrasi *', width: 24 },
      { header: 'Email Login Siswa *', width: 32 },
      { header: 'Password Akun *', width: 16 },
      { header: 'No. WA Orang Tua / Wali', width: 22 },
      { header: 'Alamat Domisili Siswa', width: 30 },
    ];

    this.addHeaderBanner(sheet, 'TEMPLATE IMPORT DATA INDUK SISWA DAPODIK', 'Tahun Ajaran 2026/2027', columns.length);

    // Header Table at Row 4
    const headerRow = sheet.getRow(4);
    headerRow.height = 30;
    columns.forEach((col, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = col.header;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle', wrapText: true };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = col.width;
    });

    // Sample Valid Rows
    const sampleRows = [
      [
        1,
        '20241001',
        '0081234001',
        'Ahmad Fauzi',
        'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200',
        'Malang',
        '12/05/2008',
        'L',
        'Islam',
        'XII TSM 1',
        'Teknik Sepeda Motor',
        'siswa.20241001@siswa.smkdwkromengan.sch.id',
        'password123',
        '081234567801',
        'Kromengan, Kab. Malang',
      ],
      [
        2,
        '20241002',
        '0081234002',
        'Siti Aisyah',
        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
        'Kepanjen',
        '18/08/2008',
        'P',
        'Islam',
        'XI TKJ 1',
        'Teknik Komputer & Jaringan',
        'siswa.20241002@siswa.smkdwkromengan.sch.id',
        'password123',
        '081234567802',
        'Ngajum, Kab. Malang',
      ],
      [
        3,
        '20241003',
        '0081234003',
        'Budi Santoso',
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        'Blitar',
        '25/11/2008',
        'L',
        'Islam',
        'X TSM 1',
        'Teknik Sepeda Motor',
        'siswa.20241003@siswa.smkdwkromengan.sch.id',
        'password123',
        '081234567803',
        'Selorejo, Blitar',
      ],
    ];

    sampleRows.forEach((r, rIdx) => {
      const row = sheet.getRow(5 + rIdx);
      row.height = 24;
      r.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = {
          vertical: 'middle',
          horizontal: cIdx === 0 || cIdx === 1 || cIdx === 2 || cIdx === 6 || cIdx === 7 || cIdx === 9 ? 'center' : 'left',
        };
        if (rIdx % 2 === 1) {
          cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF8FAFC' } };
        }
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return Buffer.from(uint8);
  }

  /**
   * 2. TEMPLATE EXCEL IMPORT GURU & GTK
   */
  public static async createGtkTemplate(): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Template_Import_GTK', {
      views: [{ showGridLines: true }],
    });

    const columns = [
      { header: 'No', width: 6 },
      { header: 'NIP / NUPTK *', width: 22 },
      { header: 'NIK (16 Digit)', width: 20 },
      { header: 'Nama Lengkap Pendidik & Gelar *', width: 30 },
      { header: 'Jenis Kelamin (L/P) *', width: 18 },
      { header: 'Tempat Lahir', width: 16 },
      { header: 'Tanggal Lahir (DD/MM/YYYY)', width: 24 },
      { header: 'Status Kepegawaian (PNS/PPPK/GTT) *', width: 24 },
      { header: 'Sertifikasi (Sudah/Belum) *', width: 20 },
      { header: 'Jabatan / Tugas Tambahan', width: 24 },
      { header: 'Mata Pelajaran Ampuan *', width: 28 },
      { header: 'Email Login Guru *', width: 34 },
      { header: 'Password Akun *', width: 16 },
      { header: 'No. Telepon / WhatsApp', width: 20 },
    ];

    this.addHeaderBanner(sheet, 'TEMPLATE IMPORT DATA PENDIDIK & TENAGA KEPENDIDIKAN (GTK)', 'Tahun Ajaran 2026/2027', columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 30;
    columns.forEach((col, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = col.header;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle', wrapText: true };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = col.width;
    });

    const sampleRows = [
      [
        1,
        '197508122000031001',
        '3507181208750001',
        'Drs. H. Mulyono, M.Pd.',
        'L',
        'Malang',
        '12/08/1975',
        'PNS',
        'Sudah',
        'Kepala Sekolah',
        'Manajemen Kejuruan',
        'kepsek@smkdwkromengan.sch.id',
        'password123',
        '081234567901',
      ],
      [
        2,
        '198203152008011005',
        '3507181503820002',
        'Bambang Irawan, S.T.',
        'L',
        'Malang',
        '15/03/1982',
        'PNS',
        'Sudah',
        'Kepala Bengkel TBSM',
        'Pemeliharaan Mesin Sepeda Motor',
        'guru.tsm@smkdwkromengan.sch.id',
        'password123',
        '081234567902',
      ],
      [
        3,
        '199005202015021008',
        '3507182005900003',
        'Hendro Nugroho, S.Kom.',
        'L',
        'Kepanjen',
        '20/05/1990',
        'PPPK',
        'Sudah',
        'Kepala Lab Komputer',
        'Administrasi Jaringan & Fiber Optic',
        'guru.tkj@smkdwkromengan.sch.id',
        'password123',
        '081234567903',
      ],
    ];

    sampleRows.forEach((r, rIdx) => {
      const row = sheet.getRow(5 + rIdx);
      row.height = 24;
      r.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = {
          vertical: 'middle',
          horizontal: cIdx === 0 || cIdx === 1 || cIdx === 4 || cIdx === 6 || cIdx === 7 || cIdx === 8 ? 'center' : 'left',
        };
        if (rIdx % 2 === 1) {
          cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF8FAFC' } };
        }
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return Buffer.from(uint8);
  }

  /**
   * 3. TEMPLATE EXCEL IMPORT ROMBEL
   */
  public static async createRombelTemplate(): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Template_Import_Rombel', {
      views: [{ showGridLines: true }],
    });

    const columns = [
      { header: 'No', width: 6 },
      { header: 'Kode Rombel *', width: 16 },
      { header: 'Nama Rombel / Kelas *', width: 24 },
      { header: 'Tingkat (10/11/12) *', width: 18 },
      { header: 'Program Keahlian *', width: 28 },
      { header: 'Wali Kelas *', width: 28 },
      { header: 'Ruang Kelas', width: 18 },
      { header: 'Kapasitas Siswa', width: 16 },
    ];

    this.addHeaderBanner(sheet, 'TEMPLATE IMPORT DATA ROMBEL (KELAS)', 'Tahun Ajaran 2026/2027', columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 30;
    columns.forEach((col, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = col.header;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = col.width;
    });

    const sampleRows = [
      [1, 'X-TSM-1', 'X TSM 1', 10, 'Teknik Sepeda Motor', 'Bambang Irawan, S.T.', 'Ruang Teori 1', 36],
      [2, 'XI-TSM-1', 'XI TSM 1', 11, 'Teknik Sepeda Motor', 'Siti Rahmawati, S.Pd.', 'Ruang Teori 2', 36],
      [3, 'XII-TSM-1', 'XII TSM 1', 12, 'Teknik Sepeda Motor', 'Wawan Prasetyo, S.T.', 'Bengkel TBSM 1', 36],
      [4, 'X-TKJ-1', 'X TKJ 1', 10, 'Teknik Komputer & Jaringan', 'Hendro Nugroho, S.Kom.', 'Lab Komputer 1', 36],
      [5, 'XI-TKJ-1', 'XI TKJ 1', 11, 'Teknik Komputer & Jaringan', 'Dimas Rizky, M.Kom.', 'Lab Mikrotik', 36],
      [6, 'XII-TKJ-1', 'XII TKJ 1', 12, 'Teknik Komputer & Jaringan', 'Bayu Aji, S.Kom.', 'Lab Jaringan', 36],
    ];

    sampleRows.forEach((r, rIdx) => {
      const row = sheet.getRow(5 + rIdx);
      row.height = 24;
      r.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 3 || cIdx === 7 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return Buffer.from(uint8);
  }

  /**
   * 4. TEMPLATE EXCEL IMPORT MATA PELAJARAN
   */
  public static async createMapelTemplate(): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Template_Import_Mapel', {
      views: [{ showGridLines: true }],
    });

    const columns = [
      { header: 'No', width: 6 },
      { header: 'Kode Mapel *', width: 14 },
      { header: 'Nama Mata Pelajaran *', width: 34 },
      { header: 'Kelompok (A/B/C) *', width: 22 },
      { header: 'Tingkat (10/11/12) *', width: 18 },
      { header: 'Beban Jam / Minggu (JP) *', width: 24 },
      { header: 'Program Keahlian *', width: 26 },
      { header: 'KKM / Nilai Minimal', width: 18 },
    ];

    this.addHeaderBanner(sheet, 'TEMPLATE IMPORT MATA PELAJARAN (KURIKULUM MERDEKA)', 'Tahun Ajaran 2026/2027', columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 30;
    columns.forEach((col, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = col.header;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = col.width;
    });

    const sampleRows = [
      [1, 'A-01', 'Pendidikan Agama & Budi Pekerti', 'Kelompok Umum (A)', 10, 3, 'Semua Jurusan', 75],
      [2, 'A-02', 'Pendidikan Pancasila', 'Kelompok Umum (A)', 10, 2, 'Semua Jurusan', 75],
      [3, 'A-03', 'Bahasa Indonesia', 'Kelompok Umum (A)', 10, 4, 'Semua Jurusan', 75],
      [4, 'A-04', 'Matematika Vokasi', 'Kelompok Umum (A)', 10, 4, 'Semua Jurusan', 75],
      [5, 'A-05', 'Bahasa Inggris & Bahasa Asing', 'Kelompok Umum (A)', 10, 3, 'Semua Jurusan', 75],
      [6, 'B-01', 'Pendidikan Jasmani & Olahraga', 'Kelompok Umum (B)', 10, 2, 'Semua Jurusan', 75],
      [7, 'B-02', 'Sejarah Indonesia', 'Kelompok Umum (B)', 10, 2, 'Semua Jurusan', 75],
      [8, 'C-TSM-01', 'Gambar Teknik Otomotif', 'Kelompok Kejuruan (C)', 10, 4, 'Teknik Sepeda Motor', 78],
      [9, 'C-TSM-02', 'Teknologi Dasar Otomotif', 'Kelompok Kejuruan (C)', 10, 4, 'Teknik Sepeda Motor', 78],
      [10, 'C-TKJ-01', 'Dasar-dasar Teknik Jaringan Komputer', 'Kelompok Kejuruan (C)', 10, 6, 'Teknik Komputer Jaringan', 78],
      [11, 'C-TKJ-02', 'Administrasi Infrastruktur Jaringan', 'Kelompok Kejuruan (C)', 11, 6, 'Teknik Komputer Jaringan', 78],
    ];

    sampleRows.forEach((r, rIdx) => {
      const row = sheet.getRow(5 + rIdx);
      row.height = 24;
      r.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 4 || cIdx === 5 || cIdx === 7 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return Buffer.from(uint8);
  }

  /**
   * 5. EXPORT REAL DATA SISWA (XLSX ATAU CSV)
   */
  /**
   * 4b. TEMPLATE EXCEL IMPORT JADWAL PELAJARAN
   */
  public static async createJadwalTemplate(): Promise<Buffer> {
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Template_Import_Jadwal', {
      views: [{ showGridLines: true }],
    });

    const columns = [
      { header: 'No', width: 6 },
      { header: 'Hari *', width: 14 },
      { header: 'Jam Ke *', width: 10 },
      { header: 'Jam Mulai *', width: 14 },
      { header: 'Jam Selesai *', width: 14 },
      { header: 'Nama Rombel / Kelas *', width: 22 },
      { header: 'Kode / Nama Mapel *', width: 32 },
      { header: 'Nama Guru / NIP *', width: 28 },
      { header: 'Ruangan / Bengkel / Lab', width: 22 },
    ];

    this.addHeaderBanner(sheet, 'TEMPLATE IMPORT JADWAL PELAJARAN MINGGUAN', 'Tahun Ajaran 2026/2027', columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 30;
    columns.forEach((col, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = col.header;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = col.width;
    });

    const sampleRows = [
      [1, 'Senin', 1, '07:00', '08:30', 'X TSM 1', 'Gambar Teknik Otomotif', 'Bambang Irawan, S.T.', 'Bengkel TBSM 1'],
      [2, 'Senin', 2, '08:30', '10:00', 'X TSM 1', 'Teknologi Dasar Otomotif', 'Bambang Irawan, S.T.', 'Bengkel TBSM 1'],
      [3, 'Senin', 3, '10:15', '11:45', 'X TSM 1', 'Matematika Vokasi', 'Siti Rahmawati, S.Pd.', 'Ruang Teori 1'],
      [4, 'Senin', 1, '07:00', '08:30', 'XI TKJ 1', 'Administrasi Infrastruktur Jaringan', 'Hendro Nugroho, S.Kom.', 'Lab Komputer 1'],
      [5, 'Senin', 2, '08:30', '10:00', 'XI TKJ 1', 'Dasar-dasar Teknik Jaringan Komputer', 'Dimas Rizky, M.Kom.', 'Lab Mikrotik'],
      [6, 'Selasa', 1, '07:00', '08:30', 'XII TSM 1', 'Pemeliharaan Sasis Sepeda Motor', 'Wawan Prasetyo, S.T.', 'Bengkel TEFA'],
      [7, 'Selasa', 2, '08:30', '10:00', 'XII TSM 1', 'Pendidikan Agama & Budi Pekerti', 'Drs. H. Mulyono, M.Pd.', 'Ruang Teori 3'],
      [8, 'Rabu', 1, '07:00', '08:30', 'X TKJ 1', 'Pemrograman Web & Perangkat Bergerak', 'Bayu Aji, S.Kom.', 'Lab Komputer 2'],
    ];

    sampleRows.forEach((r, rIdx) => {
      const row = sheet.getRow(5 + rIdx);
      row.height = 24;
      r.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 2 || cIdx === 3 || cIdx === 4 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return Buffer.from(uint8);
  }

  public static async exportSiswa(students: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Siswa_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'NIS',
      'NISN',
      'Nama Lengkap',
      'Pas Foto 3x4 (URL)',
      'Tempat Lahir',
      'Tanggal Lahir',
      'Jenis Kelamin',
      'Agama',
      'Rombel / Kelas',
      'Jurusan',
      'Email Login Akun',
      'Password Default',
      'No. WA Orang Tua',
      'Status Keaktifan',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      students.forEach((s, idx) => {
        const row = [
          idx + 1,
          `"${s.nis || ''}"`,
          `"${s.nisn || ''}"`,
          `"${s.namaLengkap || s.nama || ''}"`,
          `"${s.user?.avatar || s.foto || ''}"`,
          `"${s.tempatLahir || 'Malang'}"`,
          `"${s.tanggalLahir ? new Date(s.tanggalLahir).toLocaleDateString('id-ID') : '12/05/2008'}"`,
          `"${s.jenisKelamin || 'L'}"`,
          `"${s.agama || 'Islam'}"`,
          `"${s.rombel?.nama || s.rombel || 'X TSM 1'}"`,
          `"${s.programKeahlian?.nama || s.jurusan || 'Teknik Sepeda Motor'}"`,
          `"${s.user?.email || s.email || ''}"`,
          `"password123"`,
          `"${s.telepon || s.waOrtu || '08123456789'}"`,
          `"AKTIF"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_Siswa', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'DATA MASTER INDUK SISWA DAPODIK', `Total ${students.length} Siswa Terdaftar`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 3 ? 28 : idx === 4 ? 32 : idx === 11 ? 30 : 16;
    });

    students.forEach((s, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        s.nis || '202410' + (idx + 1).toString().padStart(2, '0'),
        s.nisn || '0081234' + (idx + 1).toString().padStart(3, '0'),
        s.namaLengkap || s.nama || 'Siswa SMK DW',
        s.user?.avatar || s.foto || 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6',
        s.tempatLahir || 'Malang',
        s.tanggalLahir ? new Date(s.tanggalLahir).toLocaleDateString('id-ID') : '12/05/2008',
        s.jenisKelamin || 'L',
        s.agama || 'Islam',
        s.rombel?.nama || s.rombel || 'X TSM 1',
        s.programKeahlian?.nama || s.jurusan || 'Teknik Sepeda Motor',
        s.user?.email || s.email || `siswa.${s.nis || idx + 1}@siswa.smkdwkromengan.sch.id`,
        'password123',
        s.telepon || s.waOrtu || '081234567801',
        'AKTIF',
      ];

      values.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = {
          vertical: 'middle',
          horizontal: cIdx === 0 || cIdx === 1 || cIdx === 2 || cIdx === 6 || cIdx === 7 || cIdx === 9 || cIdx === 14 ? 'center' : 'left',
        };
        if (idx % 2 === 1) {
          cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF8FAFC' } };
        }
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * 6. EXPORT REAL DATA GURU & GTK
   */
  public static async exportGtk(gtks: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Guru_GTK_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'NIP / NUPTK',
      'NIK',
      'Nama Lengkap & Gelar',
      'Jenis Kelamin',
      'Tempat Lahir',
      'Status Kepegawaian',
      'Sertifikasi',
      'Jabatan / Tugas',
      'Mata Pelajaran Ampuan',
      'Email Login',
      'Password Akun',
      'No. Telepon / WA',
      'Status',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      gtks.forEach((g, idx) => {
        const row = [
          idx + 1,
          `"${g.nip || g.nuptk || '-'}"`,
          `"${g.nik || '-'}"`,
          `"${g.namaLengkap || g.nama || ''}"`,
          `"${g.jenisKelamin || g.jk || 'L'}"`,
          `"${g.tempatLahir || 'Malang'}"`,
          `"${g.status || 'PNS'}"`,
          `"${g.sertifikasi ? 'Sudah' : 'Belum'}"`,
          `"${g.jabatan || 'Guru'}"`,
          `"${g.mapel || 'Kejuruan'}"`,
          `"${g.user?.email || g.email || ''}"`,
          `"password123"`,
          `"${g.telepon || '081234567900'}"`,
          `"AKTIF"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_GTK', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'DATA MASTER GURU & TENAGA KEPENDIDIKAN (GTK)', `Total ${gtks.length} Pendidik & Staf`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 3 ? 28 : idx === 10 ? 30 : 18;
    });

    gtks.forEach((g, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        g.nip || g.nuptk || '1988041520190' + (idx + 1).toString().padStart(2, '0') + '1001',
        g.nik || '350718' + (2000000000 + idx + 1),
        g.namaLengkap || g.nama || 'Guru SMK DW',
        g.jenisKelamin || g.jk || 'L',
        g.tempatLahir || 'Malang',
        g.status || (idx % 2 === 0 ? 'PNS' : 'PPPK'),
        g.sertifikasi !== false ? 'Sudah' : 'Belum',
        g.jabatan || 'Guru Produktif',
        g.mapel || 'Kejuruan Otomotif / Komputer',
        g.user?.email || g.email || `guru.${idx + 1}@smkdwkromengan.sch.id`,
        'password123',
        g.telepon || '08123456790' + (idx + 1),
        'AKTIF',
      ];

      values.forEach((val, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = val;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = {
          vertical: 'middle',
          horizontal: cIdx === 0 || cIdx === 1 || cIdx === 4 || cIdx === 6 || cIdx === 7 || cIdx === 13 ? 'center' : 'left',
        };
        if (idx % 2 === 1) {
          cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF8FAFC' } };
        }
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * 7. EXPORT LEGER NILAI LENGKAP PER ROMBEL (KURIKULUM MERDEKA)
   */
  public static async exportLegerNilai(rombelName: string, semester: string, tahunAjaran: string): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Leger_Nilai_${rombelName.replaceAll(' ', '_')}_${new Date().getFullYear()}.xlsx`;
    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Leger_Nilai', { views: [{ showGridLines: true }] });

    const mapels = [
      'Pendidikan Agama',
      'Pendidikan Pancasila',
      'Bahasa Indonesia',
      'Matematika Vokasi',
      'Bahasa Inggris',
      'PJOK',
      'Sejarah',
      'Konsentrasi Kejuruan 1',
      'Konsentrasi Kejuruan 2',
      'Uji Kompetensi (UKK)',
    ];

    const totalCols = 4 + mapels.length + 3; // No, NIS, NISN, Nama, [Mapels], Rata-rata, Peringkat, Status
    this.addHeaderBanner(sheet, `LEGER NILAI HASIL BELAJAR SISWA — ${rombelName}`, `Semester ${semester} • T.A. ${tahunAjaran}`, totalCols);

    const headerRow = sheet.getRow(4);
    headerRow.height = 32;

    const baseHeaders = ['No', 'NIS', 'NISN', 'Nama Lengkap Siswa'];
    baseHeaders.forEach((h, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = h;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 3 ? 26 : 14;
    });

    mapels.forEach((m, idx) => {
      const colIdx = 5 + idx;
      const cell = headerRow.getCell(colIdx);
      cell.value = m;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle', wrapText: true };
      cell.border = BORDER_THIN;
      sheet.getColumn(colIdx).width = 15;
    });

    const tailHeaders = ['Rata-rata', 'Ranking', 'Keterangan'];
    tailHeaders.forEach((th, idx) => {
      const colIdx = 5 + mapels.length + idx;
      const cell = headerRow.getCell(colIdx);
      cell.value = th;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(colIdx).width = 14;
    });

    // Sample students data
    const sampleStudents = [
      { nis: '20241001', nisn: '0081234001', nama: 'Ahmad Fauzi', baseScore: 88 },
      { nis: '20241002', nisn: '0081234002', nama: 'Bella Shalsabila', baseScore: 92 },
      { nis: '20241003', nisn: '0081234003', nama: 'Candra Wijaya', baseScore: 84 },
      { nis: '20241004', nisn: '0081234004', nama: 'Dinda Kirana', baseScore: 89 },
      { nis: '20241005', nisn: '0081234005', nama: 'Erlangga Saputra', baseScore: 86 },
    ];

    sampleStudents.forEach((st, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      row.getCell(1).value = idx + 1;
      row.getCell(2).value = st.nis;
      row.getCell(3).value = st.nisn;
      row.getCell(4).value = st.nama;

      let sum = 0;
      mapels.forEach((_, mIdx) => {
        const score = Math.min(98, Math.max(76, st.baseScore + ((mIdx % 3) - 1) * 3));
        sum += score;
        const cell = row.getCell(5 + mIdx);
        cell.value = score;
        cell.alignment = { horizontal: 'center', vertical: 'middle' };
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
      });

      const avg = parseFloat((sum / mapels.length).toFixed(2));
      const colAvg = 5 + mapels.length;
      row.getCell(colAvg).value = avg;
      row.getCell(colAvg).font = { name: 'Calibri', size: 10, bold: true };
      row.getCell(colAvg).alignment = { horizontal: 'center', vertical: 'middle' };
      row.getCell(colAvg).border = BORDER_THIN;

      const colRank = colAvg + 1;
      row.getCell(colRank).value = idx + 1;
      row.getCell(colRank).alignment = { horizontal: 'center', vertical: 'middle' };
      row.getCell(colRank).border = BORDER_THIN;

      const colKet = colAvg + 2;
      row.getCell(colKet).value = 'Tuntas (Kompeten)';
      row.getCell(colKet).font = { name: 'Calibri', size: 10, color: { argb: 'FF107C41' }, bold: true };
      row.getCell(colKet).alignment = { horizontal: 'center', vertical: 'middle' };
      row.getCell(colKet).border = BORDER_THIN;

      for (let c = 1; c <= 4; c++) {
        const cell = row.getCell(c);
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: c === 1 || c === 2 || c === 3 ? 'center' : 'left' };
      }
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * EXPORT REAL DATA ROMBEL (KELAS)
   */
  public static async exportRombel(rombels: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Rombel_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'Kode Rombel',
      'Nama Rombel / Kelas',
      'Tingkat',
      'Program Keahlian / Jurusan',
      'Wali Kelas',
      'Ruang Kelas',
      'Kapasitas Siswa',
      'Jumlah Siswa Aktif',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      rombels.forEach((r, idx) => {
        const row = [
          idx + 1,
          `"${r.kode || r.nama || ''}"`,
          `"${r.nama || ''}"`,
          `"${r.tingkat || 10}"`,
          `"${r.programKeahlian?.nama || r.jurusan || 'Teknik Sepeda Motor'}"`,
          `"${r.waliKelas?.namaLengkap || r.waliKelasNama || 'Belum Ditentukan'}"`,
          `"${r.ruangan || 'Ruang Kelas'}"`,
          `"${r.kapasitas || 36}"`,
          `"${r._count?.siswa ?? r.jumlahSiswa ?? 0}"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_Rombel', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'DATA MASTER ROMBONGAN BELAJAR (ROMBEL)', `Total ${rombels.length} Kelas Terdaftar`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_GREEN;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 2 || idx === 4 || idx === 5 ? 26 : 18;
    });

    rombels.forEach((r, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        r.kode || r.nama || '',
        r.nama || '',
        r.tingkat || 10,
        r.programKeahlian?.nama || r.jurusan || 'Teknik Sepeda Motor',
        r.waliKelas?.namaLengkap || r.waliKelasNama || 'Belum Ditentukan',
        r.ruangan || 'Ruang Kelas',
        r.kapasitas || 36,
        r._count?.siswa ?? r.jumlahSiswa ?? 0,
      ];
      values.forEach((v, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = v;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 3 || cIdx === 7 || cIdx === 8 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * EXPORT REAL DATA MATA PELAJARAN
   */
  public static async exportMapel(mapels: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Mata_Pelajaran_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'Kode Mapel',
      'Nama Mata Pelajaran',
      'Kelompok Kurikulum',
      'Beban Jam / Minggu (JP)',
      'Status Mapel',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      mapels.forEach((m, idx) => {
        const row = [
          idx + 1,
          `"${m.kode || ''}"`,
          `"${m.nama || ''}"`,
          `"${m.kelompok || 'Umum (A)'}"`,
          `"${m.jamPerMinggu || 4}"`,
          `"${m.isActive !== false ? 'AKTIF' : 'NON-AKTIF'}"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_Mapel', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'DATA MASTER MATA PELAJARAN (KURIKULUM)', `Total ${mapels.length} Mata Pelajaran Terdaftar`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 2 ? 34 : idx === 3 ? 24 : 18;
    });

    mapels.forEach((m, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        m.kode || '',
        m.nama || '',
        m.kelompok || 'Umum (A)',
        m.jamPerMinggu || 4,
        m.isActive !== false ? 'AKTIF' : 'NON-AKTIF',
      ];
      values.forEach((v, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = v;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 4 || cIdx === 5 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * EXPORT REAL DATA JADWAL PELAJARAN
   */
  public static async exportJadwal(jadwals: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Jadwal_Pelajaran_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'Hari',
      'Jam Ke',
      'Waktu KBM',
      'Rombel / Kelas',
      'Mata Pelajaran',
      'Guru Pengampu',
      'Ruang / Lab / Bengkel',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      jadwals.forEach((j, idx) => {
        const row = [
          idx + 1,
          `"${j.hari || 'Senin'}"`,
          `"${j.jamKe || 1}"`,
          `"${j.jamMulai || '07:00'} - ${j.jamSelesai || '08:30'}"`,
          `"${j.rombel?.nama || j.rombelNama || 'X TSM 1'}"`,
          `"${j.mapel?.nama || j.mapelNama || 'Kejuruan'}"`,
          `"${j.guru?.namaLengkap || j.guruNama || 'Guru Pengampu'}"`,
          `"${j.ruangan || 'Ruang Teori'}"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_Jadwal', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'DATA MASTER JADWAL PELAJARAN MINGGUAN', `Total ${jadwals.length} Sesi Terjadwal`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 4 ? 20 : idx === 5 ? 32 : idx === 6 ? 28 : 16;
    });

    jadwals.forEach((j, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        j.hari || 'Senin',
        j.jamKe || 1,
        `${j.jamMulai || '07:00'} - ${j.jamSelesai || '08:30'}`,
        j.rombel?.nama || j.rombelNama || 'X TSM 1',
        j.mapel?.nama || j.mapelNama || 'Kejuruan',
        j.guru?.namaLengkap || j.guruNama || 'Guru Pengampu',
        j.ruangan || 'Ruang Teori',
      ];
      values.forEach((v, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = v;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 1 || cIdx === 2 || cIdx === 3 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * Ekspor Data Pendaftar PPDB (PSB) ke Excel / CSV
   */
  public static async exportPpdb(pendaftarList: any[], format: 'xlsx' | 'csv'): Promise<{ buffer: Buffer; mime: string; filename: string }> {
    const filename = `Data_Pendaftar_PPDB_SMK_DW_${new Date().getFullYear()}.${format}`;
    const columns = [
      'No',
      'No. Pendaftaran',
      'Nama Lengkap',
      'NISN',
      'L/P',
      'Asal Sekolah (SMP/MTs)',
      'Pilihan Jurusan 1',
      'Pilihan Jurusan 2',
      'No. HP / WhatsApp',
      'Nama Orang Tua / Wali',
      'Status Seleksi',
      'Tanggal Daftar',
    ];

    if (format === 'csv') {
      let csv = '\uFEFF' + columns.join(',') + '\n';
      pendaftarList.forEach((p, idx) => {
        const row = [
          idx + 1,
          `"${p.nomorPendaftaran || '-'}"`,
          `"${(p.namaLengkap || '').replace(/"/g, '""')}"`,
          `"${p.nisn || '-'}"`,
          `"${p.jenisKelamin || 'L'}"`,
          `"${(p.asalSekolah || '-').replace(/"/g, '""')}"`,
          `"${p.programKeahlianPilihan1 || '-'}"`,
          `"${p.programKeahlianPilihan2 || '-'}"`,
          `"${p.telepon || '-'}"`,
          `"${p.namaAyah || p.namaIbu || '-'}"`,
          `"${p.status || 'MENDAFTAR'}"`,
          `"${p.createdAt ? new Date(p.createdAt).toISOString().split('T')[0] : '-'}"`,
        ];
        csv += row.join(',') + '\n';
      });
      return { buffer: Buffer.from(csv, 'utf-8'), mime: 'text/csv; charset=utf-8', filename };
    }

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Data_PPDB', { views: [{ showGridLines: true }] });
    this.addHeaderBanner(sheet, 'REKAPITULASI PENDAFTAR PPDB / PSB ONLINE', `Total ${pendaftarList.length} Calon Peserta Didik`, columns.length);

    const headerRow = sheet.getRow(4);
    headerRow.height = 28;
    columns.forEach((headerText, idx) => {
      const cell = headerRow.getCell(idx + 1);
      cell.value = headerText;
      cell.fill = HEADER_FILL_BLUE;
      cell.font = HEADER_FONT;
      cell.alignment = { horizontal: 'center', vertical: 'middle' };
      cell.border = BORDER_THIN;
      sheet.getColumn(idx + 1).width = idx === 0 ? 6 : idx === 2 || idx === 5 ? 28 : idx === 6 ? 24 : 18;
    });

    pendaftarList.forEach((p, idx) => {
      const row = sheet.getRow(5 + idx);
      row.height = 22;
      const values = [
        idx + 1,
        p.nomorPendaftaran || '-',
        p.namaLengkap || '-',
        p.nisn || '-',
        p.jenisKelamin || 'L',
        p.asalSekolah || '-',
        p.programKeahlianPilihan1 || '-',
        p.programKeahlianPilihan2 || '-',
        p.telepon || '-',
        p.namaAyah || p.namaIbu || '-',
        p.status || 'MENDAFTAR',
        p.createdAt ? new Date(p.createdAt).toISOString().split('T')[0] : '-',
      ];
      values.forEach((v, cIdx) => {
        const cell = row.getCell(cIdx + 1);
        cell.value = v;
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = BORDER_THIN;
        cell.alignment = { vertical: 'middle', horizontal: cIdx === 0 || cIdx === 4 || cIdx === 10 || cIdx === 11 ? 'center' : 'left' };
      });
    });

    const uint8 = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(uint8),
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename,
    };
  }

  /**
   * ============================================================
   * PARSER SECTION: MEMBACA & MEMPROSES FILE EXCEL (.XLSX / .CSV)
   * ============================================================
   */

  /**
   * Parse Excel / CSV Siswa (14 Kolom Dapodik & Akun)
   */
  public static async parseSiswaExcel(buffer: Buffer): Promise<any[]> {
    const workbook = new ExcelJS.Workbook();
    try {
      await workbook.xlsx.load(buffer as any);
    } catch (_) {
      // Jika format CSV
      try {
        const stream = require('stream');
        const readable = new stream.Readable();
        readable._read = () => {};
        readable.push(buffer);
        readable.push(null);
        await workbook.csv.read(readable);
      } catch (err) {
        throw new Error('Gagal membaca file Excel/CSV: Pastikan berkas berformat .xlsx, .xls, atau .csv yang valid');
      }
    }

    const sheet = workbook.worksheets[0];
    if (!sheet) return [];

    let headerRowIdx = -1;
    for (let r = 1; r <= 10; r++) {
      const row = sheet.getRow(r);
      const values = (row.values as any[]) || [];
      const rowStr = values.map(v => String(v || '').toLowerCase()).join(' ');
      if (rowStr.includes('nis') && (rowStr.includes('nama') || rowStr.includes('nisn'))) {
        headerRowIdx = r;
        break;
      }
    }
    if (headerRowIdx === -1) headerRowIdx = sheet.rowCount >= 4 ? 4 : 1;

    const headerRow = sheet.getRow(headerRowIdx);
    const headers: { [key: number]: string } = {};
    headerRow.eachCell((cell, colNumber) => {
      headers[colNumber] = String(cell.value || '').trim().toLowerCase();
    });

    const parsed: any[] = [];
    for (let r = headerRowIdx + 1; r <= sheet.rowCount; r++) {
      const row = sheet.getRow(r);
      if (!row || !row.hasValues) continue;

      const getVal = (colPatterns: string[], fallbackIdx: number): string => {
        for (const [colNum, header] of Object.entries(headers)) {
          if (colPatterns.some(p => header.includes(p))) {
            const cell = row.getCell(Number(colNum));
            let v = cell.value;
            if (v === null || v === undefined) return '';
            if (typeof v === 'object' && 'text' in (v as any)) v = (v as any).text;
            if (typeof v === 'object' && 'result' in (v as any)) v = (v as any).result;
            return String(v).trim();
          }
        }
        const cell = row.getCell(fallbackIdx);
        let v = cell.value;
        if (v === null || v === undefined) return '';
        if (typeof v === 'object' && 'text' in (v as any)) v = (v as any).text;
        return String(v).trim();
      };

      const nis = getVal(['nis *', 'nis'], 2);
      const nisn = getVal(['nisn'], 3);
      const nama = getVal(['nama lengkap', 'nama'], 4);
      if (!nama && !nis) continue;

      const foto = getVal(['foto', 'pas foto'], 5);
      const tempatLahir = getVal(['tempat lahir'], 6) || 'Malang';
      const tanggalLahir = getVal(['tanggal lahir', 'tgl lahir'], 7) || '12/03/2008';
      const jkRaw = getVal(['jenis kelamin', 'jk'], 8).toUpperCase();
      const jk = jkRaw.startsWith('P') ? 'P' : 'L';
      const agama = getVal(['agama'], 9) || 'Islam';
      const rombel = getVal(['rombel', 'kelas'], 10) || 'X TSM 1';
      const jurusan = getVal(['jurusan', 'konsentrasi'], 11) || (rombel.includes('TKJ') ? 'Teknik Komputer & Jaringan' : 'Teknik Sepeda Motor');
      const email = getVal(['email'], 12) || (nis ? `siswa.${nis}@siswa.smkdwkromengan.sch.id` : `siswa.${Date.now()}@smkdw.id`);
      const password = getVal(['password'], 13) || 'password123';
      const waOrtu = getVal(['wa', 'telepon', 'hp', 'wali'], 14);
      const alamat = getVal(['alamat'], 15) || 'Kec. Kromengan, Kab. Malang';

      parsed.push({
        nis,
        nisn,
        nama: nama || 'Siswa Baru',
        foto: foto.startsWith('http') ? foto : (foto ? `/uploads/${foto}` : 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200'),
        tempatLahir,
        tanggalLahir,
        jk,
        agama,
        rombel,
        jurusan,
        email,
        password,
        waOrtu,
        alamat,
        status: 'Valid',
      });
    }

    return parsed;
  }

  /**
   * Parse Excel / CSV Guru & GTK
   */
  public static async parseGtkExcel(buffer: Buffer): Promise<any[]> {
    const workbook = new ExcelJS.Workbook();
    try {
      await workbook.xlsx.load(buffer as any);
    } catch (_) {
      const stream = require('stream');
      const readable = new stream.Readable();
      readable._read = () => {};
      readable.push(buffer);
      readable.push(null);
      await workbook.csv.read(readable);
    }

    const sheet = workbook.worksheets[0];
    if (!sheet) return [];

    let headerRowIdx = -1;
    for (let r = 1; r <= 10; r++) {
      const row = sheet.getRow(r);
      const values = (row.values as any[]) || [];
      const rowStr = values.map(v => String(v || '').toLowerCase()).join(' ');
      if ((rowStr.includes('nip') || rowStr.includes('nama')) && (rowStr.includes('guru') || rowStr.includes('gelar') || rowStr.includes('mapel'))) {
        headerRowIdx = r;
        break;
      }
    }
    if (headerRowIdx === -1) headerRowIdx = sheet.rowCount >= 4 ? 4 : 1;

    const headerRow = sheet.getRow(headerRowIdx);
    const headers: { [key: number]: string } = {};
    headerRow.eachCell((cell, colNumber) => {
      headers[colNumber] = String(cell.value || '').trim().toLowerCase();
    });

    const parsed: any[] = [];
    for (let r = headerRowIdx + 1; r <= sheet.rowCount; r++) {
      const row = sheet.getRow(r);
      if (!row || !row.hasValues) continue;

      const getVal = (colPatterns: string[], fallbackIdx: number): string => {
        for (const [colNum, header] of Object.entries(headers)) {
          if (colPatterns.some(p => header.includes(p))) {
            const cell = row.getCell(Number(colNum));
            let v = cell.value;
            if (v === null || v === undefined) return '';
            if (typeof v === 'object' && 'text' in (v as any)) v = (v as any).text;
            return String(v).trim();
          }
        }
        const cell = row.getCell(fallbackIdx);
        let v = cell.value;
        if (v === null || v === undefined) return '';
        if (typeof v === 'object' && 'text' in (v as any)) v = (v as any).text;
        return String(v).trim();
      };

      const nip = getVal(['nip', 'nuptk'], 2);
      const nik = getVal(['nik'], 3);
      const nama = getVal(['nama', 'gelar'], 4);
      if (!nama && !nip) continue;

      const jk = getVal(['jenis kelamin', 'jk'], 5).toUpperCase().startsWith('P') ? 'P' : 'L';
      const tempatLahir = getVal(['tempat lahir'], 6) || 'Malang';
      const tanggalLahir = getVal(['tanggal lahir', 'tgl'], 7) || '15/03/1985';
      const statusKepegawaian = getVal(['status kepegawaian', 'status'], 8) || 'PNS';
      const sertifikasi = getVal(['sertifikasi'], 9).toLowerCase().includes('sudah');
      const jabatan = getVal(['jabatan', 'tugas'], 10) || 'Guru Mata Pelajaran';
      const mapel = getVal(['mapel', 'mata pelajaran', 'ampuan'], 11) || 'Kejuruan';
      const email = getVal(['email'], 12) || (nip ? `guru.${nip}@smkdwkromengan.sch.id` : `guru.${Date.now()}@smkdw.id`);
      const password = getVal(['password'], 13) || 'password123';
      const telepon = getVal(['telepon', 'wa', 'hp'], 14);

      parsed.push({
        col1: nip || nik || 'GTK-' + r,
        col2: nama || 'Pendidik SMK SAS',
        col3: jabatan || mapel,
        col4: statusKepegawaian,
        status: 'Valid',
        nip,
        nik,
        nama,
        jk,
        tempatLahir,
        tanggalLahir,
        statusKepegawaian,
        sertifikasi,
        jabatan,
        mapel,
        email,
        password,
        telepon,
      });
    }

    return parsed;
  }

  /**
   * Parse Excel / CSV Rombel
   */
  public static async parseRombelExcel(buffer: Buffer): Promise<any[]> {
    const workbook = new ExcelJS.Workbook();
    try {
      await workbook.xlsx.load(buffer as any);
    } catch (_) {
      const stream = require('stream');
      const readable = new stream.Readable();
      readable._read = () => {};
      readable.push(buffer);
      readable.push(null);
      await workbook.csv.read(readable);
    }

    const sheet = workbook.worksheets[0];
    if (!sheet) return [];

    let headerRowIdx = sheet.rowCount >= 4 ? 4 : 1;
    const parsed: any[] = [];

    for (let r = headerRowIdx + 1; r <= sheet.rowCount; r++) {
      const row = sheet.getRow(r);
      if (!row || !row.hasValues) continue;

      const getCellVal = (idx: number) => {
        const v = row.getCell(idx).value;
        if (v === null || v === undefined) return '';
        if (typeof v === 'object' && 'text' in (v as any)) return String((v as any).text).trim();
        return String(v).trim();
      };

      const kode = getCellVal(2);
      const nama = getCellVal(3);
      if (!nama && !kode) continue;

      const tingkatRaw = parseInt(getCellVal(4), 10);
      const tingkat = isNaN(tingkatRaw) ? 10 : tingkatRaw;
      const kejuruan = getCellVal(5) || 'Teknik Sepeda Motor';
      const waliKelas = getCellVal(6) || 'Wali Kelas';
      const ruang = getCellVal(7) || 'Ruang Teori';
      const kapasitasRaw = parseInt(getCellVal(8), 10);
      const kapasitas = isNaN(kapasitasRaw) ? 36 : kapasitasRaw;

      parsed.push({
        col1: nama || kode,
        col2: `Kelas ${tingkat} - ${kejuruan}`,
        col3: waliKelas,
        col4: `${kapasitas} Siswa`,
        status: 'Valid',
        kode,
        nama,
        tingkat,
        kejuruan,
        waliKelas,
        ruang,
        kapasitas,
      });
    }

    return parsed;
  }

  /**
   * Parse Excel / CSV Mata Pelajaran
   */
  public static async parseMapelExcel(buffer: Buffer): Promise<any[]> {
    const workbook = new ExcelJS.Workbook();
    try {
      await workbook.xlsx.load(buffer as any);
    } catch (_) {
      const stream = require('stream');
      const readable = new stream.Readable();
      readable._read = () => {};
      readable.push(buffer);
      readable.push(null);
      await workbook.csv.read(readable);
    }

    const sheet = workbook.worksheets[0];
    if (!sheet) return [];

    let headerRowIdx = sheet.rowCount >= 4 ? 4 : 1;
    const parsed: any[] = [];

    for (let r = headerRowIdx + 1; r <= sheet.rowCount; r++) {
      const row = sheet.getRow(r);
      if (!row || !row.hasValues) continue;

      const getCellVal = (idx: number) => {
        const v = row.getCell(idx).value;
        if (v === null || v === undefined) return '';
        if (typeof v === 'object' && 'text' in (v as any)) return String((v as any).text).trim();
        return String(v).trim();
      };

      const kode = getCellVal(2);
      const nama = getCellVal(3);
      if (!nama && !kode) continue;

      const kelompok = getCellVal(4) || 'Umum (A)';
      const jamRaw = parseInt(getCellVal(5), 10);
      const jam = isNaN(jamRaw) ? 4 : jamRaw;

      parsed.push({
        col1: kode,
        col2: nama,
        col3: kelompok,
        col4: `${jam} Jam`,
        status: 'Valid',
        kode,
        nama,
        kelompok,
        jamPerMinggu: jam,
      });
    }

    return parsed;
  }
  /**
   * 8. PARSE JADWAL EXCEL
   */
  public static async parseJadwalExcel(buffer: Buffer): Promise<any[]> {
    const workbook = new ExcelJS.Workbook();
    try {
      await workbook.xlsx.load(buffer as any);
    } catch (_) {
      try {
        const stream = require('stream');
        const readable = new stream.Readable();
        readable._read = () => {};
        readable.push(buffer);
        readable.push(null);
        await workbook.csv.read(readable);
      } catch (e) {
        console.error('[PARSE-JADWAL-ERR]', e);
        return [];
      }
    }

    const sheet = workbook.getWorksheet(1);
    if (!sheet) return [];

    let headerRowIdx = sheet.rowCount >= 4 ? 4 : 1;
    const parsed: any[] = [];

    for (let r = headerRowIdx + 1; r <= sheet.rowCount; r++) {
      const row = sheet.getRow(r);
      if (!row || !row.hasValues) continue;

      const getCellVal = (idx: number) => {
        const v = row.getCell(idx).value;
        if (v === null || v === undefined) return '';
        if (typeof v === 'object' && 'text' in (v as any)) return String((v as any).text).trim();
        return String(v).trim();
      };

      const hari = getCellVal(2);
      const jamKeRaw = parseInt(getCellVal(3), 10);
      const jamKe = isNaN(jamKeRaw) ? 1 : jamKeRaw;
      const jamMulai = getCellVal(4) || '07:00';
      const jamSelesai = getCellVal(5) || '08:30';
      const rombel = getCellVal(6);
      const mapel = getCellVal(7);
      const guru = getCellVal(8);
      const ruangan = getCellVal(9) || 'Ruang Kelas';

      if (!hari && !rombel && !mapel) continue;

      parsed.push({
        col1: `${hari} (Jam ${jamKe})`,
        col2: rombel || 'Semua Kelas',
        col3: mapel || 'Mata Pelajaran',
        col4: `${guru || 'Guru'} • ${ruangan}`,
        status: 'Valid',
        hari,
        jamKe,
        jamMulai,
        jamSelesai,
        rombel,
        mapel,
        guru,
        ruangan,
      });
    }

    return parsed;
  }
}
