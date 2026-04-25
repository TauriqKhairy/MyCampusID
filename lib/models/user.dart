class User {
  final String nim;
  final String nama;
  final String prodi;
  final String kelas;
  final String tahunMasuk;
  final String password;
  final String imagePath;

  User({
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.kelas,
    required this.tahunMasuk,
    required this.password,
    this.imagePath = '',
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      nim: map['nim'] as String,
      nama: map['nama'] as String,
      prodi: map['prodi'] as String,
      kelas: map['kelas'] as String,
      tahunMasuk: map['tahun_masuk'] as String,
      password: map['password'] as String,
      imagePath: map['image_path'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nim': nim,
      'nama': nama,
      'prodi': prodi,
      'kelas': kelas,
      'tahun_masuk': tahunMasuk,
      'password': password,
      'image_path': imagePath,
    };
  }

  User copyWith({
    String? nim,
    String? nama,
    String? prodi,
    String? kelas,
    String? tahunMasuk,
    String? password,
    String? imagePath,
  }) {
    return User(
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      prodi: prodi ?? this.prodi,
      kelas: kelas ?? this.kelas,
      tahunMasuk: tahunMasuk ?? this.tahunMasuk,
      password: password ?? this.password,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
