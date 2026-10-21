class DashboardSummary {
  final int totalPenjualanHariIni;
  final int jumlahTransaksiHariIni;
  final int totalPenjualanBulanIni;
  final int jumlahTransaksiBulanIni;
  final int totalProduk;
  final int totalStok;
  final int produkHabis;

  DashboardSummary({
    required this.totalPenjualanHariIni,
    required this.jumlahTransaksiHariIni,
    required this.totalPenjualanBulanIni,
    required this.jumlahTransaksiBulanIni,
    required this.totalProduk,
    required this.totalStok,
    required this.produkHabis,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalPenjualanHariIni: (json['penjualan_hari_ini']?['total'] ?? 0) as int,
      jumlahTransaksiHariIni: (json['penjualan_hari_ini']?['transaksi'] ?? 0) as int,
      totalPenjualanBulanIni: (json['penjualan_bulan_ini']?['total'] ?? 0) as int,
      jumlahTransaksiBulanIni: (json['penjualan_bulan_ini']?['transaksi'] ?? 0) as int,
      totalProduk: (json['stok']?['total_produk'] ?? 0) as int,
      totalStok: (json['stok']?['total_stok'] ?? 0) as int,
      produkHabis: (json['stok']?['produk_habis'] ?? 0) as int,
    );
  }
}

class ProdukTerlaris {
  final String nama;
  final int totalTerjual;
  final int totalRevenue;

  ProdukTerlaris({
    required this.nama,
    required this.totalTerjual,
    required this.totalRevenue,
  });

  factory ProdukTerlaris.fromJson(Map<String, dynamic> json) {
    return ProdukTerlaris(
      nama: json['product_name'] ?? 'Unknown',
      totalTerjual: (json['total_terjual'] ?? 0) as int,
      totalRevenue: (json['total_revenue'] ?? 0) as int,
    );
  }
}

class StatusStok {
  final int id;
  final String nama;
  final int harga;
  final int stok;
  final String kategori;
  final String statusStok; // 'habis', 'warning', 'normal'

  StatusStok({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.kategori,
    required this.statusStok,
  });

  factory StatusStok.fromJson(Map<String, dynamic> json) {
    return StatusStok(
      id: json['id'] ?? 0,
      nama: json['nama'] ?? 'Unknown',
      harga: (json['harga'] ?? 0) as int,
      stok: (json['stok'] ?? 0) as int,
      kategori: json['kategori'] ?? 'Uncategorized',
      statusStok: json['status_stok'] ?? 'normal',
    );
  }
}

class TransaksiPerJam {
  final int jam;
  final int jumlah;
  final int totalRevenue;

  TransaksiPerJam({
    required this.jam,
    required this.jumlah,
    required this.totalRevenue,
  });

  factory TransaksiPerJam.fromJson(Map<String, dynamic> json) {
    return TransaksiPerJam(
      jam: (json['jam'] ?? 0) as int,
      jumlah: (json['jumlah'] ?? 0) as int,
      totalRevenue: (json['total_revenue'] ?? 0) as int,
    );
  }
}
