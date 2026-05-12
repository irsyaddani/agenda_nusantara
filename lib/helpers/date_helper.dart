class DateHelper {
  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String formatDatabase(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
  }

  static String formatDisplay(String value) {
    final tanggal = DateTime.tryParse(value);
    if (tanggal == null) {
      return value;
    }

    return '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';
  }
}
