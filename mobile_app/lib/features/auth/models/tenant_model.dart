class TenantModel {
  final String id;
  final String kode;
  final String nama;
  final String? npsn;
  final String? logo;
  final String? kota;

  TenantModel({
    required this.id,
    required this.kode,
    required this.nama,
    this.npsn,
    this.logo,
    this.kota,
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: json['id'] as String? ?? '',
      kode: json['kode'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
      npsn: json['npsn'] as String?,
      logo: json['logo'] as String?,
      kota: json['kota'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode': kode,
      'nama': nama,
      'npsn': npsn,
      'logo': logo,
      'kota': kota,
    };
  }
}
