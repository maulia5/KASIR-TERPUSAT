import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class StatistikaProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _allTransactions = [];
  bool _loading = true;
  String _filterPeriod = 'minggu'; // 'minggu', 'bulan', 'tahun', 'kustom'
  String _searchQuery = '';
  String _statusFilter = 'semua'; // 'semua', 'paid', 'pending', 'failed'
  int? _hoveredBarIndex;
  DateTime? _startDate;
  DateTime? _endDate;
  int? _userId;

  List<Map<String, dynamic>> get allTransactions => _allTransactions;
  bool get loading => _loading;
  String get filterPeriod => _filterPeriod;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  int? get hoveredBarIndex => _hoveredBarIndex;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  int? get userId => _userId;

  // Setters & Actions
  void setPeriod(String period) {
    _filterPeriod = period;
    _hoveredBarIndex = null;
    notifyListeners();
  }

  void setCustomRange(DateTime start, DateTime end) {
    _filterPeriod = 'kustom';
    _startDate = start;
    _endDate = end;
    _hoveredBarIndex = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setHoveredBarIndex(int? index) {
    _hoveredBarIndex = index;
    notifyListeners();
  }

  /// Memuat transaksi dari backend secara independen
  Future<void> loadData(int userId) async {
    _userId = userId;
    _loading = true;
    notifyListeners();
    try {
      final list = await ApiService.getTransaksiList();
      final my = list.where((e) {
        if (e['user_id']?.toString() == userId.toString()) return true;
        final itemsList = e['items'] as List<dynamic>? ?? [];
        return itemsList
            .any((item) => item['user_id']?.toString() == userId.toString());
      }).toList();
      my.sort(
        (a, b) => (b['created_at'] ?? '').toString().compareTo(
              (a['created_at'] ?? '').toString(),
            ),
      );
      _allTransactions = my;
    } catch (_) {
      _allTransactions = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Helper untuk mengecek apakah transaksi berstatus lunas / paid
  static bool isPaidToken(Map<String, dynamic> token) {
    final String statusStr = (token['status'] ??
            token['order_status'] ??
            token['status_text'] ??
            token['payment_status'] ??
            '')
        .toString()
        .toLowerCase();
    return statusStr == 'paid' ||
        statusStr == 'selesai' ||
        statusStr == 'completed' ||
        statusStr == 'success' ||
        statusStr == '2' ||
        token['status'] == 2;
  }

  /// Helper untuk status gagal / dibatalkan
  static bool isFailedToken(Map<String, dynamic> token) {
    final String statusStr = (token['status'] ??
            token['order_status'] ??
            token['status_text'] ??
            token['payment_status'] ??
            '')
        .toString()
        .toLowerCase();
    return statusStr == 'failed' ||
        statusStr == 'gagal' ||
        statusStr == 'batal' ||
        statusStr == 'cancelled' ||
        statusStr == '3' ||
        token['status'] == 3;
  }

  /// Daftar transaksi yang lolos saringan rentang periode terfilter
  List<Map<String, dynamic>> get filteredTransactions {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_filterPeriod == 'minggu') {
      // 7 Hari Terakhir
      final startLimit = today.subtract(const Duration(days: 6));
      return _allTransactions.where((token) {
        final dateRaw = token['created_at']?.toString() ?? '';
        final pDate = DateTime.tryParse(dateRaw)?.toLocal();
        if (pDate == null) return false;
        return pDate.isAfter(startLimit) || _isSameDay(pDate, startLimit);
      }).toList();
    } else if (_filterPeriod == 'bulan') {
      // Bulan Berjalan (Month to Date)
      final startLimit = DateTime(now.year, now.month, 1);
      return _allTransactions.where((token) {
        final dateRaw = token['created_at']?.toString() ?? '';
        final pDate = DateTime.tryParse(dateRaw)?.toLocal();
        if (pDate == null) return false;
        return pDate.isAfter(startLimit) || _isSameDay(pDate, startLimit);
      }).toList();
    } else if (_filterPeriod == 'tahun') {
      // Tahun Berjalan (Year to Date)
      final startLimit = DateTime(now.year, 1, 1);
      return _allTransactions.where((token) {
        final dateRaw = token['created_at']?.toString() ?? '';
        final pDate = DateTime.tryParse(dateRaw)?.toLocal();
        if (pDate == null) return false;
        return pDate.isAfter(startLimit) || _isSameDay(pDate, startLimit);
      }).toList();
    } else if (_filterPeriod == 'kustom' &&
        _startDate != null &&
        _endDate != null) {
      // Rentang Tanggal Kustom
      return _allTransactions.where((token) {
        final dateRaw = token['created_at']?.toString() ?? '';
        final pDate = DateTime.tryParse(dateRaw)?.toLocal();
        if (pDate == null) return false;
        final start =
            DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
        final end = DateTime(
            _endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
        return (pDate.isAfter(start) && pDate.isBefore(end)) ||
            _isSameDay(pDate, start) ||
            _isSameDay(pDate, end);
      }).toList();
    } else {
      return _allTransactions;
    }
  }

  /// Daftar transaksi terfilter yang dicocokkan dengan query pencarian & filter status
  List<Map<String, dynamic>> get searchedTransactions {
    final list = filteredTransactions;
    return list.where((token) {
      // Saringan Status
      if (_statusFilter == 'paid') {
        if (!isPaidToken(token)) return false;
      } else if (_statusFilter == 'failed') {
        if (!isFailedToken(token)) return false;
      } else if (_statusFilter == 'pending') {
        if (isPaidToken(token) || isFailedToken(token)) return false;
      }

      // Saringan Query Text
      if (_searchQuery.isEmpty) return true;
      final code = (token['token'] ??
              token['no_transaksi'] ??
              token['transaction_number'] ??
              '')
          .toString()
          .toLowerCase();
      final customer = (token['customer_name'] ?? '').toString().toLowerCase();

      final itemsList = token['items'] as List<dynamic>? ?? [];
      final hasProductMatch = itemsList.any((it) => (it['product_name'] ?? '')
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()));

      return code.contains(_searchQuery.toLowerCase()) ||
          customer.contains(_searchQuery.toLowerCase()) ||
          hasProductMatch;
    }).toList();
  }

  /// Helper untuk memisahkan nominal transaksi khusus kantin ini
  double getTransactionRevenueForUser(Map<String, dynamic> token, int userId) {
    final itemsList = token['items'] as List<dynamic>? ?? [];
    if (itemsList.isNotEmpty) {
      double total = 0;
      for (final item in itemsList) {
        if (item['user_id']?.toString() == userId.toString()) {
          final qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
          final priceRaw = item['price'] ?? item['unit_price'] ?? 0;
          final int price = priceRaw is num
              ? priceRaw.toInt()
              : int.tryParse(priceRaw.toString().split('.').first) ?? 0;
          total += qty * price;
        }
      }
      return total;
    } else {
      if (token['user_id']?.toString() == userId.toString()) {
        final raw = token['total'] ??
            token['harga'] ??
            token['nominal'] ??
            token['total_harga'] ??
            0;
        if (raw is num) return raw.toDouble();
        return double.tryParse(raw.toString()) ?? 0.0;
      }
    }
    return 0.0;
  }

  /// Total Omzet khusus kantin ini (Hanya status Paid / Terbayar)
  int get totalRevenue {
    int total = 0;
    if (_userId == null) return 0;
    for (var token in filteredTransactions) {
      if (isPaidToken(token)) {
        total += getTransactionRevenueForUser(token, _userId!).toInt();
      }
    }
    return total;
  }

  /// Jumlah pesanan sukses terbayar khusus kantin ini
  int get successCount {
    int count = 0;
    if (_userId == null) return 0;
    for (var token in filteredTransactions) {
      if (isPaidToken(token)) {
        final itemsList = token['items'] as List<dynamic>? ?? [];
        if (itemsList.isNotEmpty) {
          if (itemsList.any(
              (item) => item['user_id']?.toString() == _userId.toString())) {
            count++;
          }
        } else {
          if (token['user_id']?.toString() == _userId.toString()) {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Jumlah pesanan tertunda (pending) atau batal (gagal)
  int get pendingFailedCount {
    return filteredTransactions.length - successCount;
  }

  /// Nilai transaksi rata-rata khusus kantin ini
  int get averageTransactionSize {
    final success = successCount;
    return success > 0 ? (totalRevenue ~/ success) : 0;
  }

  /// Total kuantitas item / menu yang terjual di periode terfilter
  int get totalItemsSold {
    if (_userId == null) return 0;
    int qtyTotal = 0;
    for (var token in filteredTransactions) {
      if (!isPaidToken(token)) continue;
      final items = token['items'] as List<dynamic>? ?? [];
      for (var it in items) {
        if (it['user_id']?.toString() == _userId.toString()) {
          qtyTotal += int.tryParse(it['quantity']?.toString() ?? '1') ?? 1;
        }
      }
    }
    return qtyTotal;
  }

  /// Tingkat Keberhasilan Pesanan (Success Rate)
  double get successRate {
    if (filteredTransactions.isEmpty) return 0.0;
    return (successCount / filteredTransactions.length) * 100.0;
  }

  /// Top 5 Menu Terlaris untuk kantin ini pada periode aktif
  List<Map<String, dynamic>> get topProducts {
    if (_userId == null) return [];
    final Map<String, Map<String, dynamic>> map = {};

    for (var token in filteredTransactions) {
      if (!isPaidToken(token)) continue;
      final items = token['items'] as List<dynamic>? ?? [];
      for (var item in items) {
        if (item['user_id']?.toString() == _userId.toString()) {
          final name = (item['product_name'] ?? item['name'] ?? 'Menu').toString();
          final qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
          final priceRaw = item['price'] ?? item['unit_price'] ?? 0;
          final int price = priceRaw is num
              ? priceRaw.toInt()
              : int.tryParse(priceRaw.toString().split('.').first) ?? 0;

          if (!map.containsKey(name)) {
            map[name] = {'name': name, 'qty': 0, 'revenue': 0};
          }
          map[name]!['qty'] = (map[name]!['qty'] as int) + qty;
          map[name]!['revenue'] = (map[name]!['revenue'] as int) + (qty * price);
        }
      }
    }

    final list = map.values.toList();
    list.sort((a, b) => (b['qty'] as int).compareTo(a['qty'] as int));
    return list.take(5).toList();
  }

  /// Distribusi Metode Pembayaran (Cash vs QRIS / Digital)
  Map<String, dynamic> get paymentMethodStats {
    if (_userId == null) {
      return {
        'cashAmount': 0,
        'cashCount': 0,
        'qrisAmount': 0,
        'qrisCount': 0,
        'otherAmount': 0,
        'otherCount': 0,
        'totalAmount': 0,
      };
    }

    int cashAmount = 0;
    int cashCount = 0;
    int qrisAmount = 0;
    int qrisCount = 0;
    int otherAmount = 0;
    int otherCount = 0;

    for (var token in filteredTransactions) {
      if (!isPaidToken(token)) continue;
      final rev = getTransactionRevenueForUser(token, _userId!).toInt();
      final method = (token['payment_method'] ?? 'cash').toString().toLowerCase();

      if (method == 'cash' || method == 'tunai') {
        cashAmount += rev;
        cashCount++;
      } else if (method == 'qris' ||
          method == 'midtrans' ||
          method == 'gateway' ||
          method == 'bank_transfer') {
        qrisAmount += rev;
        qrisCount++;
      } else {
        otherAmount += rev;
        otherCount++;
      }
    }

    final totalAmount = cashAmount + qrisAmount + otherAmount;

    return {
      'cashAmount': cashAmount,
      'cashCount': cashCount,
      'qrisAmount': qrisAmount,
      'qrisCount': qrisCount,
      'otherAmount': otherAmount,
      'otherCount': otherCount,
      'totalAmount': totalAmount,
    };
  }

  /// Membentuk data agregasi batang grafik kustom
  List<ChartDataPoint> get chartData {
    final now = DateTime.now();
    final data = filteredTransactions;
    if (_userId == null) return [];

    if (_filterPeriod == 'minggu') {
      // 7 Hari Terakhir
      final List<ChartDataPoint> points = [];
      final List<String> dayNames = [
        'Min',
        'Sen',
        'Sel',
        'Rab',
        'Kam',
        'Jum',
        'Sab'
      ];

      for (int i = 6; i >= 0; i--) {
        final targetDate = now.subtract(Duration(days: i));
        final dayLabel = dayNames[targetDate.weekday % 7];
        final dayLabelFull = DateFormat('EEEE, dd MMM yyyy').format(targetDate);

        double dailyTotal = 0;
        int dailyOrders = 0;
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null && _isSameDay(parsedDate, targetDate)) {
            if (isPaidToken(token)) {
              final rev = getTransactionRevenueForUser(token, _userId!);
              if (rev > 0) {
                dailyTotal += rev;
                dailyOrders++;
              }
            }
          }
        }

        points.add(ChartDataPoint(
          label: dayLabel,
          labelFull: dayLabelFull,
          value: dailyTotal,
          orderCount: dailyOrders,
        ));
      }
      return points;
    } else if (_filterPeriod == 'bulan') {
      // Bulanan: Kelompokkan berdasarkan 4 Minggu berjalan
      final List<ChartDataPoint> points = [];
      final int lastDay = DateTime(now.year, now.month + 1, 0).day;

      final weekRanges = [
        ChartWeekRange(
            label: 'Mgg 1',
            labelFull: 'Minggu 1 (Tgl 1-7)',
            startDay: 1,
            endDay: 7),
        ChartWeekRange(
            label: 'Mgg 2',
            labelFull: 'Minggu 2 (Tgl 8-14)',
            startDay: 8,
            endDay: 14),
        ChartWeekRange(
            label: 'Mgg 3',
            labelFull: 'Minggu 3 (Tgl 15-21)',
            startDay: 15,
            endDay: 21),
        ChartWeekRange(
            label: 'Mgg 4',
            labelFull: 'Minggu 4 (Tgl 22-$lastDay)',
            startDay: 22,
            endDay: lastDay),
      ];

      for (var range in weekRanges) {
        double weeklyTotal = 0;
        int weeklyOrders = 0;
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null &&
              parsedDate.month == now.month &&
              parsedDate.year == now.year) {
            if (parsedDate.day >= range.startDay &&
                parsedDate.day <= range.endDay) {
              if (isPaidToken(token)) {
                final rev = getTransactionRevenueForUser(token, _userId!);
                if (rev > 0) {
                  weeklyTotal += rev;
                  weeklyOrders++;
                }
              }
            }
          }
        }

        points.add(ChartDataPoint(
          label: range.label,
          labelFull: range.labelFull,
          value: weeklyTotal,
          orderCount: weeklyOrders,
        ));
      }
      return points;
    } else if (_filterPeriod == 'kustom' &&
        _startDate != null &&
        _endDate != null) {
      // Rentang Tanggal Kustom reaktif
      final List<ChartDataPoint> points = [];
      final int daysDiff = _endDate!.difference(_startDate!).inDays;

      if (daysDiff <= 12) {
        // Rentang pendek: Tampilkan harian
        for (int i = 0; i <= daysDiff; i++) {
          final targetDate = _startDate!.add(Duration(days: i));
          final dayLabel = DateFormat('dd/MM').format(targetDate);
          final dayLabelFull =
              DateFormat('EEEE, dd MMM yyyy').format(targetDate);

          double dailyTotal = 0;
          int dailyOrders = 0;
          for (var token in data) {
            final dateRaw = token['created_at']?.toString() ?? '';
            final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
            if (parsedDate != null && _isSameDay(parsedDate, targetDate)) {
              if (isPaidToken(token)) {
                final rev = getTransactionRevenueForUser(token, _userId!);
                if (rev > 0) {
                  dailyTotal += rev;
                  dailyOrders++;
                }
              }
            }
          }

          points.add(ChartDataPoint(
            label: dayLabel,
            labelFull: dayLabelFull,
            value: dailyTotal,
            orderCount: dailyOrders,
          ));
        }
      } else {
        // Rentang panjang: bagi menjadi 5 segmen
        final double segmentSize = (daysDiff + 1) / 5.0;
        for (int i = 0; i < 5; i++) {
          final segmentStart =
              _startDate!.add(Duration(days: (i * segmentSize).round()));
          var segmentEnd = _startDate!
              .add(Duration(days: (((i + 1) * segmentSize).round() - 1)));
          if (segmentEnd.isAfter(_endDate!)) segmentEnd = _endDate!;

          final label =
              "${DateFormat('dd/MM').format(segmentStart)}-${DateFormat('dd/MM').format(segmentEnd)}";
          final labelFull =
              "${DateFormat('dd MMM yyyy').format(segmentStart)} s/d ${DateFormat('dd MMM yyyy').format(segmentEnd)}";

          double segmentTotal = 0;
          int segmentOrders = 0;
          for (var token in data) {
            final dateRaw = token['created_at']?.toString() ?? '';
            final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
            if (parsedDate != null) {
              final start = DateTime(
                  segmentStart.year, segmentStart.month, segmentStart.day);
              final end = DateTime(segmentEnd.year, segmentEnd.month,
                  segmentEnd.day, 23, 59, 59);
              if ((parsedDate.isAfter(start) && parsedDate.isBefore(end)) ||
                  _isSameDay(parsedDate, start) ||
                  _isSameDay(parsedDate, end)) {
                if (isPaidToken(token)) {
                  final rev = getTransactionRevenueForUser(token, _userId!);
                  if (rev > 0) {
                    segmentTotal += rev;
                    segmentOrders++;
                  }
                }
              }
            }
          }

          points.add(ChartDataPoint(
            label: label,
            labelFull: labelFull,
            value: segmentTotal,
            orderCount: segmentOrders,
          ));
        }
      }
      return points;
    } else {
      // Tahunan: Kelompokkan berdasarkan 12 Bulan (Jan - Des)
      final List<ChartDataPoint> points = [];
      final List<String> monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Ags',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      final List<String> monthNamesFull = [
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
        'Desember'
      ];

      for (int m = 1; m <= 12; m++) {
        double monthlyTotal = 0;
        int monthlyOrders = 0;
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null &&
              parsedDate.month == m &&
              parsedDate.year == now.year) {
            if (isPaidToken(token)) {
              final rev = getTransactionRevenueForUser(token, _userId!);
              if (rev > 0) {
                monthlyTotal += rev;
                monthlyOrders++;
              }
            }
          }
        }

        points.add(ChartDataPoint(
          label: monthNames[m - 1],
          labelFull: '${monthNamesFull[m - 1]} ${now.year}',
          value: monthlyTotal,
          orderCount: monthlyOrders,
        ));
      }
      return points;
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

/// Model data bantu untuk representasi batang diagram
class ChartDataPoint {
  final String label;
  final String labelFull;
  final double value;
  final int orderCount;

  ChartDataPoint({
    required this.label,
    required this.labelFull,
    required this.value,
    this.orderCount = 0,
  });
}

/// Model data bantu pembagian rentang tanggal mingguan
class ChartWeekRange {
  final String label;
  final String labelFull;
  final int startDay;
  final int endDay;

  ChartWeekRange({
    required this.label,
    required this.labelFull,
    required this.startDay,
    required this.endDay,
  });
}
