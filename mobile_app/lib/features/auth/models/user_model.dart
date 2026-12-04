import 'tenant_model.dart';

class UserModel {
  final String id;
  final String username;
  final String nama;
  final String? email;
  final String? avatar;
  final String role;
  final TenantModel? tenant;

  UserModel({
    required this.id,
    required this.username,
    required this.nama,
    this.email,
    this.avatar,
    required this.role,
    this.tenant,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
      email: json['email'] as String?,
      avatar: json['avatar'] as String?,
      role: json['role'] as String? ?? 'SISWA',
      tenant: json['tenant'] != null ? TenantModel.fromJson(json['tenant']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nama': nama,
      'email': email,
      'avatar': avatar,
      'role': role,
      'tenant': tenant?.toJson(),
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? nama,
    String? email,
    String? avatar,
    String? role,
    TenantModel? tenant,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      tenant: tenant ?? this.tenant,
    );
  }

  // Helper role checkers
  bool get isSuperAdmin => role == 'SUPER_ADMIN';
  bool get isAdminSekolah => role == 'ADMIN_SEKOLAH';
  bool get isKepalaSekolah => role == 'KEPALA_SEKOLAH';
  bool get isGuru => role == 'GURU' || role == 'WALI_KELAS' || role.startsWith('WAKA_');
  bool get isSiswa => role == 'SISWA';
  bool get isSatpam => role == 'SATPAM';
  bool get isPerpustakaan => role == 'KEPALA_PERPUSTAKAAN' || role == 'PETUGAS_PERPUSTAKAAN';
  bool get isBendahara => role == 'BENDAHARA';
  bool get isKantin => role == 'PETUGAS_KANTIN';
  bool get isUks => role == 'PETUGAS_UKS';

  String get roleDisplayLabel {
    switch (role) {
      case 'SUPER_ADMIN':
        return 'Super Administrator';
      case 'ADMIN_SEKOLAH':
        return 'Admin Sekolah';
      case 'KEPALA_SEKOLAH':
        return 'Kepala Sekolah';
      case 'WAKA_KURIKULUM':
        return 'Waka Kurikulum';
      case 'WAKA_KESISWAAN':
        return 'Waka Kesiswaan';
      case 'WAKA_SARPRAS':
        return 'Waka Sarpras';
      case 'WAKA_HUMAS':
        return 'Waka Humas / Hubin';
      case 'KTU':
        return 'Kepala Tata Usaha';
      case 'STAF_TU':
        return 'Staf Tata Usaha';
      case 'BENDAHARA':
        return 'Bendahara Sekolah';
      case 'OPERATOR':
        return 'Operator Dapodik';
      case 'KAPROG_TSM':
        return 'Kaprog TSM';
      case 'KAPROG_TKJ':
        return 'Kaprog TKJ';
      case 'GURU':
        return 'Guru Mata Pelajaran';
      case 'WALI_KELAS':
        return 'Wali Kelas';
      case 'KOORDINATOR_BK':
        return 'Koordinator BK';
      case 'GURU_BK':
        return 'Guru BK';
      case 'KEPALA_BENGKEL':
        return 'Kepala Bengkel TSM';
      case 'KEPALA_LAB_IPAS':
        return 'Kepala Lab IPAS';
      case 'KEPALA_LAB_KOMPUTER':
        return 'Kepala Lab Komputer';
      case 'TEKNISI_LABORAN':
        return 'Teknisi / Laboran';
      case 'KEPALA_PERPUSTAKAAN':
        return 'Kepala Perpustakaan';
      case 'PETUGAS_PERPUSTAKAAN':
        return 'Petugas Perpustakaan';
      case 'SATPAM':
        return 'Petugas Satpam / Keamanan';
      case 'PETUGAS_UKS':
        return 'Petugas UKS';
      case 'PETUGAS_KANTIN':
        return 'Petugas Kantin';
      case 'PETUGAS_MARKETPLACE':
        return 'Petugas Marketplace';
      case 'SOPIR':
        return 'Sopir Transportasi';
      case 'PETUGAS_KEBERSIHAN':
        return 'Petugas Kebersihan';
      case 'ORANG_TUA':
        return 'Orang Tua / Wali';
      case 'SISWA':
        return 'Siswa';
      case 'ALUMNI':
        return 'Alumni';
      default:
        return role;
    }
  }
}
