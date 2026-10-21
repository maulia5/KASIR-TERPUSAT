class Transaksi {
  final String token;
  final int total;
  String status;

  Transaksi({
    required this.token,
    required this.total,
    required this.status,
  });
}