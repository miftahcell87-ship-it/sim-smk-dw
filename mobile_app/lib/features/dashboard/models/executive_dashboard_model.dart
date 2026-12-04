class ExecutiveDashboardModel {
  final TenantHeaderInfo tenant;
  final UserHeaderInfo user;
  final SmsDashboardData sms;
  final MlsDashboardData mls;
  final String timestamp;

  const ExecutiveDashboardModel({
    required this.tenant,
    required this.user,
    required this.sms,
    required this.mls,
    required this.timestamp,
  });

  factory ExecutiveDashboardModel.fromJson(Map<String, dynamic> json) {
    return ExecutiveDashboardModel(
      tenant: TenantHeaderInfo.fromJson(json['tenant'] ?? {}),
      user: UserHeaderInfo.fromJson(json['user'] ?? {}),
      sms: SmsDashboardData.fromJson(json['sms'] ?? {}),
      mls: MlsDashboardData.fromJson(json['mls'] ?? {}),
      timestamp: json['timestamp'] ?? '',
    );
  }

  // Fallback baseline model if offline or initial load
  factory ExecutiveDashboardModel.fallback() {
    return ExecutiveDashboardModel(
      tenant: TenantHeaderInfo(
        id: 'a1b2c3d4-e5f6-4a1b-8c2d-3e4f5a6b7c8d',
        kode: 'SMK-DW-KROMENGAN',
        nama: 'SMKS DHARMA WANITA KROMENGAN',
        npsn: '20517715',
        kota: 'Kabupaten Malang',
        logo: null,
      ),
      user: UserHeaderInfo(
        nama: 'Abdul Gofur, S.Pd., M.Pd.',
        role: 'KEPALA_SEKOLAH',
        isOnline: true,
      ),
      sms: SmsDashboardData.fallback(),
      mls: MlsDashboardData.fallback(),
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}

class TenantHeaderInfo {
  final String id;
  final String kode;
  final String nama;
  final String npsn;
  final String kota;
  final String? logo;

  TenantHeaderInfo({
    required this.id,
    required this.kode,
    required this.nama,
    required this.npsn,
    required this.kota,
    this.logo,
  });

  factory TenantHeaderInfo.fromJson(Map<String, dynamic> json) {
    return TenantHeaderInfo(
      id: json['id'] ?? '',
      kode: json['kode'] ?? '',
      nama: json['nama'] ?? 'SMKS Dharma Wanita Kromengan',
      npsn: json['npsn'] ?? '20517715',
      kota: json['kota'] ?? 'Malang',
      logo: json['logo'],
    );
  }
}

class UserHeaderInfo {
  final String nama;
  final String role;
  final bool isOnline;

  UserHeaderInfo({
    required this.nama,
    required this.role,
    this.isOnline = true,
  });

  factory UserHeaderInfo.fromJson(Map<String, dynamic> json) {
    return UserHeaderInfo(
      nama: json['nama'] ?? 'Abdul Gofur, S.Pd., M.Pd.',
      role: json['role'] ?? 'KEPALA_SEKOLAH',
      isOnline: json['isOnline'] ?? true,
    );
  }
}

class SmsDashboardData {
  final int totalSiswa;
  final String siswaTambahan;
  final int totalGtk;
  final String gtkTambahan;
  final int totalRombel;
  final int totalPrestasi;
  final String prestasiTambahan;
  final double kehadiranHariIniPersen;
  final String kehadiranStatus;
  final AttendanceDonutData kehadiranBulanIni;
  final List<PrestasiItem> prestasiTerbaru;
  final List<AgendaItem> agendaKegiatan;
  final List<PengumumanItem> pengumumanTerbaru;

  SmsDashboardData({
    required this.totalSiswa,
    required this.siswaTambahan,
    required this.totalGtk,
    required this.gtkTambahan,
    required this.totalRombel,
    required this.totalPrestasi,
    required this.prestasiTambahan,
    required this.kehadiranHariIniPersen,
    required this.kehadiranStatus,
    required this.kehadiranBulanIni,
    required this.prestasiTerbaru,
    required this.agendaKegiatan,
    required this.pengumumanTerbaru,
  });

  factory SmsDashboardData.fromJson(Map<String, dynamic> json) {
    return SmsDashboardData(
      totalSiswa: json['totalSiswa'] ?? 260,
      siswaTambahan: json['siswaTambahan'] ?? '+12 Rombel Baru',
      totalGtk: json['totalGtk'] ?? 42,
      gtkTambahan: json['gtkTambahan'] ?? 'Guru & Tendik',
      totalRombel: json['totalRombel'] ?? 12,
      totalPrestasi: json['totalPrestasi'] ?? 24,
      prestasiTambahan: json['prestasiTambahan'] ?? '+6 Tingkat Prov',
      kehadiranHariIniPersen: (json['kehadiranHariIniPersen'] as num?)?.toDouble() ?? 96.3,
      kehadiranStatus: json['kehadiranStatus'] ?? 'Sangat Baik',
      kehadiranBulanIni: AttendanceDonutData.fromJson(json['kehadiranBulanIni'] ?? {}),
      prestasiTerbaru: (json['prestasiTerbaru'] as List?)
              ?.map((e) => PrestasiItem.fromJson(e))
              .toList() ??
          [],
      agendaKegiatan: (json['agendaKegiatan'] as List?)
              ?.map((e) => AgendaItem.fromJson(e))
              .toList() ??
          [],
      pengumumanTerbaru: (json['pengumumanTerbaru'] as List?)
              ?.map((e) => PengumumanItem.fromJson(e))
              .toList() ??
          [],
    );
  }

  factory SmsDashboardData.fallback() {
    return SmsDashboardData(
      totalSiswa: 260,
      siswaTambahan: '+12 Rombel Baru',
      totalGtk: 42,
      gtkTambahan: 'Guru & Tendik',
      totalRombel: 12,
      totalPrestasi: 24,
      prestasiTambahan: '+6 Tingkat Prov',
      kehadiranHariIniPersen: 96.3,
      kehadiranStatus: 'Sangat Baik',
      kehadiranBulanIni: AttendanceDonutData(hadir: 96.3, izin: 2.8, sakit: 0.6, alpha: 0.3),
      prestasiTerbaru: [
        PrestasiItem(judul: 'Juara 1 LKS Otomotif', tingkat: 'Tingkat Provinsi Jawa Timur', tanggal: '20/08'),
        PrestasiItem(judul: 'Juara 2 Kompetisi Robotik', tingkat: 'Tingkat Kabupaten Malang', tanggal: '18/08'),
        PrestasiItem(judul: 'Juara 3 MTQ Pelajar', tingkat: 'Tingkat Kecamatan Kromengan', tanggal: '15/08'),
      ],
      agendaKegiatan: [
        AgendaItem(tanggalLabel: '26 AGU', judul: 'Rapat Evaluasi Bulanan'),
        AgendaItem(tanggalLabel: '28 AGU', judul: 'Supervisi Pembelajaran'),
        AgendaItem(tanggalLabel: '02 SEP', judul: 'Kegiatan Literasi'),
        AgendaItem(tanggalLabel: '05 SEP', judul: 'Projek Showcase'),
      ],
      pengumumanTerbaru: [
        PengumumanItem(judul: 'SKTP 28 Juli 2026 untuk Non ASN sudah mulai meluncur.'),
        PengumumanItem(judul: 'Update Aplikasi GajiHub untuk Guru & Karyawan.'),
        PengumumanItem(judul: 'Kirab Tumpeng - Info Keamanan & Ketertiban Lingkungan.'),
      ],
    );
  }
}

class AttendanceDonutData {
  final double hadir;
  final double izin;
  final double sakit;
  final double alpha;

  AttendanceDonutData({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
  });

  factory AttendanceDonutData.fromJson(Map<String, dynamic> json) {
    return AttendanceDonutData(
      hadir: (json['hadir'] as num?)?.toDouble() ?? 96.3,
      izin: (json['izin'] as num?)?.toDouble() ?? 2.8,
      sakit: (json['sakit'] as num?)?.toDouble() ?? 0.6,
      alpha: (json['alpha'] as num?)?.toDouble() ?? 0.3,
    );
  }
}

class PrestasiItem {
  final String judul;
  final String tingkat;
  final String tanggal;
  final String? peringkat;
  final String? siswa;
  final String? rombel;

  PrestasiItem({
    required this.judul,
    required this.tingkat,
    required this.tanggal,
    this.peringkat,
    this.siswa,
    this.rombel,
  });

  factory PrestasiItem.fromJson(Map<String, dynamic> json) {
    return PrestasiItem(
      judul: json['judul'] ?? '',
      tingkat: json['tingkat'] ?? '',
      tanggal: json['tanggal'] ?? '',
      peringkat: json['peringkat'],
      siswa: json['siswa'],
      rombel: json['rombel'],
    );
  }
}

class AgendaItem {
  final String tanggalLabel;
  final String judul;
  final String? jenis;

  AgendaItem({
    required this.tanggalLabel,
    required this.judul,
    this.jenis,
  });

  factory AgendaItem.fromJson(Map<String, dynamic> json) {
    return AgendaItem(
      tanggalLabel: json['tanggalLabel'] ?? '',
      judul: json['judul'] ?? '',
      jenis: json['jenis'],
    );
  }
}

class PengumumanItem {
  final String judul;
  final String? jenis;
  final String? targetRole;

  PengumumanItem({
    required this.judul,
    this.jenis,
    this.targetRole,
  });

  factory PengumumanItem.fromJson(Map<String, dynamic> json) {
    return PengumumanItem(
      judul: json['judul'] ?? '',
      jenis: json['jenis'],
      targetRole: json['targetRole'],
    );
  }
}

class MlsDashboardData {
  final MlsSummary ringkasan;
  final Map<String, WakaPillarData> waka;
  final List<MlsScheduleRow> jadwalHariIni;
  final MlsMeetingAnnouncement pengumumanPimpinan;

  MlsDashboardData({
    required this.ringkasan,
    required this.waka,
    required this.jadwalHariIni,
    required this.pengumumanPimpinan,
  });

  factory MlsDashboardData.fromJson(Map<String, dynamic> json) {
    final wakaMap = <String, WakaPillarData>{};
    if (json['waka'] is Map) {
      (json['waka'] as Map).forEach((k, v) {
        wakaMap[k.toString()] = WakaPillarData.fromJson(v);
      });
    }

    return MlsDashboardData(
      ringkasan: MlsSummary.fromJson(json['ringkasan'] ?? {}),
      waka: wakaMap.isNotEmpty ? wakaMap : MlsDashboardData.fallback().waka,
      jadwalHariIni: (json['jadwalHariIni'] as List?)
              ?.map((e) => MlsScheduleRow.fromJson(e))
              .toList() ??
          MlsDashboardData.fallback().jadwalHariIni,
      pengumumanPimpinan: MlsMeetingAnnouncement.fromJson(json['pengumumanPimpinan'] ?? {}),
    );
  }

  factory MlsDashboardData.fallback() {
    return MlsDashboardData(
      ringkasan: MlsSummary(
        totalProgram: 128,
        kegiatanHariIni: 24,
        selesai: 82,
        selesaiPersen: 64.06,
        proses: 29,
        prosesPersen: 22.66,
        belum: 17,
        belumPersen: 13.28,
      ),
      waka: {
        'kurikulum': WakaPillarData(
          percent: 72,
          terlaksana: 23,
          proses: 6,
          belum: 3,
          logs: [
            {'t': 'Supervisi Pembelajaran', 'd': '26/08/2026'},
            {'t': 'Monitoring Perangkat Ajar', 'd': '25/08/2026'},
            {'t': 'Rapat MGMP Internal', 'd': '25/08/2026'},
            {'t': 'Evaluasi Pembelajaran', 'd': '24/08/2026'},
            {'t': 'Penyusunan Jadwal Ujian', 'd': '24/08/2026'},
          ],
        ),
        'kesiswaan': WakaPillarData(
          percent: 68,
          terlaksana: 19,
          proses: 7,
          belum: 2,
          logs: [
            {'t': 'Pembinaan Disiplin Siswa', 'd': '26/08/2026'},
            {'t': 'Rapat OSIS & MPK', 'd': '25/08/2026'},
            {'t': 'Kegiatan Ekstrakurikuler', 'd': '25/08/2026'},
            {'t': 'Upacara Bendera', 'd': '24/08/2026'},
            {'t': 'Pendataan Siswa Bermasalah', 'd': '24/08/2026'},
          ],
        ),
        'sarpras': WakaPillarData(
          percent: 65,
          terlaksana: 17,
          proses: 6,
          belum: 3,
          logs: [
            {'t': 'Pengecekan Ruang & Lab', 'd': '26/08/2026'},
            {'t': 'Perbaikan Sarpras Rusak', 'd': '25/08/2026'},
            {'t': 'Inventarisasi Barang Masuk', 'd': '25/08/2026'},
            {'t': 'Pengadaan ATK & Modul', 'd': '24/08/2026'},
            {'t': 'Perawatan Alat Bengkel', 'd': '24/08/2026'},
          ],
        ),
        'humas': WakaPillarData(
          percent: 70,
          terlaksana: 21,
          proses: 6,
          belum: 3,
          logs: [
            {'t': 'Koordinasi dengan DUDI', 'd': '26/08/2026'},
            {'t': 'Publikasi Media Sosial', 'd': '25/08/2026'},
            {'t': 'Kunjungan Industri AHM', 'd': '25/08/2026'},
            {'t': 'Kerja Sama / MoU Baru', 'd': '24/08/2026'},
            {'t': 'Informasi Loker & PPDB', 'd': '24/08/2026'},
          ],
        ),
      },
      jadwalHariIni: [
        MlsScheduleRow(tgl: '26 AGU', acara: 'Supervisi Pembelajaran', lokasi: 'Ruang Kelas X TKR 2', jam: '08:00 - 10:00'),
        MlsScheduleRow(tgl: '26 AGU', acara: 'Pembinaan Disiplin Siswa', lokasi: 'Aula SMK DW', jam: '10:30 - 12:00'),
        MlsScheduleRow(tgl: '26 AGU', acara: 'Pengecekan Sarpras', lokasi: 'Ruang Lab Komputer', jam: '13:00 - 15:00'),
        MlsScheduleRow(tgl: '26 AGU', acara: 'Koordinasi dengan DUDI', lokasi: 'Ruang Humas', jam: '15:30 - 17:00'),
      ],
      pengumumanPimpinan: MlsMeetingAnnouncement(
        judul: 'Rapat Pimpinan Sekolah',
        hariTanggal: 'Kamis, 28 Agustus 2026',
        waktu: '08:00 WIB',
        tempat: 'Ruang Kepala Sekolah',
        agenda: 'Evaluasi Program Agustus & Perencanaan September',
        catatan: 'Jangan lupa update jurnal kegiatan harian secara rutin dan tepat waktu.',
      ),
    );
  }
}

class MlsSummary {
  final int totalProgram;
  final int kegiatanHariIni;
  final int selesai;
  final double selesaiPersen;
  final int proses;
  final double prosesPersen;
  final int belum;
  final double belumPersen;

  MlsSummary({
    required this.totalProgram,
    required this.kegiatanHariIni,
    required this.selesai,
    required this.selesaiPersen,
    required this.proses,
    required this.prosesPersen,
    required this.belum,
    required this.belumPersen,
  });

  factory MlsSummary.fromJson(Map<String, dynamic> json) {
    return MlsSummary(
      totalProgram: json['totalProgram'] ?? 128,
      kegiatanHariIni: json['kegiatanHariIni'] ?? 24,
      selesai: json['selesai'] ?? 82,
      selesaiPersen: (json['selesaiPersen'] as num?)?.toDouble() ?? 64.06,
      proses: json['proses'] ?? 29,
      prosesPersen: (json['prosesPersen'] as num?)?.toDouble() ?? 22.66,
      belum: json['belum'] ?? 17,
      belumPersen: (json['belumPersen'] as num?)?.toDouble() ?? 13.28,
    );
  }
}

class WakaPillarData {
  final int percent;
  final int terlaksana;
  final int proses;
  final int belum;
  final List<Map<String, String>> logs;

  WakaPillarData({
    required this.percent,
    required this.terlaksana,
    required this.proses,
    required this.belum,
    required this.logs,
  });

  factory WakaPillarData.fromJson(Map<String, dynamic> json) {
    final rawLogs = json['logs'] as List? ?? [];
    final parsedLogs = rawLogs.map((item) {
      if (item is Map) {
        return {
          't': (item['t'] ?? item['program'] ?? '').toString(),
          'd': (item['d'] ?? item['updatedAt'] ?? '').toString(),
        };
      }
      return {'t': '', 'd': ''};
    }).toList();

    return WakaPillarData(
      percent: json['percent'] ?? 0,
      terlaksana: json['terlaksana'] ?? 0,
      proses: json['proses'] ?? 0,
      belum: json['belum'] ?? 0,
      logs: parsedLogs,
    );
  }
}

class MlsScheduleRow {
  final String tgl;
  final String acara;
  final String lokasi;
  final String jam;

  MlsScheduleRow({
    required this.tgl,
    required this.acara,
    required this.lokasi,
    required this.jam,
  });

  factory MlsScheduleRow.fromJson(Map<String, dynamic> json) {
    return MlsScheduleRow(
      tgl: json['tgl'] ?? '26 AGU',
      acara: json['acara'] ?? '',
      lokasi: json['lokasi'] ?? '',
      jam: json['jam'] ?? '',
    );
  }
}

class MlsMeetingAnnouncement {
  final String judul;
  final String hariTanggal;
  final String waktu;
  final String tempat;
  final String agenda;
  final String catatan;

  MlsMeetingAnnouncement({
    required this.judul,
    required this.hariTanggal,
    required this.waktu,
    required this.tempat,
    required this.agenda,
    required this.catatan,
  });

  factory MlsMeetingAnnouncement.fromJson(Map<String, dynamic> json) {
    return MlsMeetingAnnouncement(
      judul: json['judul'] ?? 'Rapat Pimpinan Sekolah',
      hariTanggal: json['hariTanggal'] ?? 'Kamis, 28 Agustus 2026',
      waktu: json['waktu'] ?? '08:00 WIB',
      tempat: json['tempat'] ?? 'Ruang Kepala Sekolah',
      agenda: json['agenda'] ?? 'Evaluasi Program Agustus & Perencanaan September',
      catatan: json['catatan'] ?? 'Jangan lupa update jurnal kegiatan harian secara rutin dan tepat waktu.',
    );
  }
}

class ProgramKerjaDetailItem {
  final String id;
  final String bidang;
  final String program;
  final String kegiatan;
  final String sasaran;
  final String target;
  final double anggaran;
  final String pic;
  final String? deadline;
  final String status; // SELESAI, PROSES, BELUM
  final String hasil;
  final String kendala;
  final String evaluasi;
  final String tindakLanjut;
  final String updatedAt;

  ProgramKerjaDetailItem({
    required this.id,
    required this.bidang,
    required this.program,
    required this.kegiatan,
    required this.sasaran,
    required this.target,
    required this.anggaran,
    required this.pic,
    this.deadline,
    required this.status,
    required this.hasil,
    required this.kendala,
    required this.evaluasi,
    required this.tindakLanjut,
    required this.updatedAt,
  });

  factory ProgramKerjaDetailItem.fromJson(Map<String, dynamic> json) {
    return ProgramKerjaDetailItem(
      id: json['id'] ?? '',
      bidang: json['bidang'] ?? '',
      program: json['program'] ?? '',
      kegiatan: json['kegiatan'] ?? '',
      sasaran: json['sasaran'] ?? '',
      target: json['target'] ?? '',
      anggaran: (json['anggaran'] as num?)?.toDouble() ?? 0.0,
      pic: json['pic'] ?? 'Waka',
      deadline: json['deadline'],
      status: json['status'] ?? 'BELUM',
      hasil: json['hasil'] ?? '',
      kendala: json['kendala'] ?? '',
      evaluasi: json['evaluasi'] ?? '',
      tindakLanjut: json['tindakLanjut'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

