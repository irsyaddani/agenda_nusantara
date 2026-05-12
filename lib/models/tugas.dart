class Tugas {
  final int? id;
  final String judul;
  final String deskripsi;
  final String tanggalJatuhTempo;
  final String kategori;
  final int isSelesai;
  final String createdAt;

  Tugas({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.tanggalJatuhTempo,
    required this.kategori,
    required this.isSelesai,
    required this.createdAt,
  });

  // Mengubah object Tugas menjadi Map agar bisa disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal_jatuh_tempo': tanggalJatuhTempo,
      'kategori': kategori,
      'is_selesai': isSelesai,
      'created_at': createdAt,
    };
  }

  // Mengubah data Map dari SQLite menjadi object Tugas
  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      tanggalJatuhTempo: map['tanggal_jatuh_tempo'],
      kategori: map['kategori'],
      isSelesai: map['is_selesai'],
      createdAt: map['created_at'],
    );
  }
}
