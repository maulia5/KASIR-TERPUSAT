import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class StatistikaProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _allTransactions = [];
  bool _loading = true;
  String _filterPeriod = 'minggu'; // 'minggu', 'bulan', 'tahun', 'kustom'
  String _searchQuery = '';
  int? _hoveredBarIndex;
  DateTime? _startDate;
  DateTime? _endDate;
  int? _userId;

  List<Map<String, dynamic>> get allTransactions => _allTransactions;
  bool get loading => _loading;
  String get filterPeriod => _filterPeriod;
  String get searchQuery => _searchQuery;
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

  /// Daftar transaksi terfilter yang dicocokkan dengan query pencarian
  List<Map<String, dynamic>> get searchedTransactions {
    final list = filteredTransactions;
    if (_searchQuery.isEmpty) return list;
    return list.where((token) {
      final code = (token['no_transaksi'] ?? token['transaction_number'] ?? '')
          .toString()
          .toLowerCase();
      final customer = (token['customer_name'] ?? '').toString().toLowerCase();
      final product = (token['product_name'] ?? '').toString().toLowerCase();
      return code.contains(_searchQuery.toLowerCase()) ||
          customer.contains(_searchQuery.toLowerCase()) ||
          product.contains(_searchQuery.toLowerCase());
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
          final price = (item['price'] as num?)?.toInt() ??
              int.tryParse(item['price']?.toString() ?? '') ??
              (item['unit_price'] as num?)?.toInt() ??
              0;
          total += qty * price;
        }
      }
      return total;
    } else {
      if (token['user_id']?.toString() == userId.toString()) {
        final nominal = token['total'] ??
            token['harga'] ??
            token['nominal'] ??
            token['total_harga'] ??
            0;
        return (nominal as num).toDouble();
      }
    }
    return 0.0;
  }

  /// Total Omzet khusus kantin ini (Hanya status Paid / Terbayar)
  int get totalRevenue {
    int total = 0;
    if (_userId == null) return 0;
    for (var token in filteredTransactions) {
      final String statusStr = (token['status'] ??
              token['order_status'] ??
              token['status_text'] ??
              '')
          .toString()
          .toLowerCase();
      final bool isPaid = statusStr == 'paid' ||
          statusStr == 'selesai' ||
          statusStr == 'completed' ||
          statusStr == 'success' ||
          statusStr == '2' ||
          token['status'] == 2;
      if (isPaid) {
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
      final String statusStr = (token['status'] ??
              token['order_status'] ??
              token['status_text'] ??
              '')
          .toString()
          .toLowerCase();
      final bool isPaid = statusStr == 'paid' ||
          statusStr == 'selesai' ||
          statusStr == 'completed' ||
          statusStr == 'success' ||
          statusStr == '2' ||
          token['status'] == 2;
      if (isPaid) {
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

  /// Membentuk data agregasi batang grafik kustom
  List<ChartDataPoint> get chartData {
    final now = DateTime.now();
    final data = filteredTransactions;
    if (_userId == null) return [];

    if (_filterPeriod == 'minggu') {
      // 7 Hari Terakhir (Senin - Minggu)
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
        final dayLabelFull = DateFormat('EEEE, dd MMM').format(targetDate);

        double dailyTotal = 0;
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null && _isSameDay(parsedDate, targetDate)) {
            final String statusStr = (token['status'] ??
                    token['order_status'] ??
                    token['status_text'] ??
                    '')
                .toString()
                .toLowerCase();
            final bool isPaid = statusStr == 'paid' ||
                statusStr == 'selesai' ||
                statusStr == 'completed' ||
                statusStr == 'success' ||
                statusStr == '2' ||
                token['status'] == 2;
            if (isPaid) {
              dailyTotal += getTransactionRevenueForUser(token, _userId!);
            }
          }
        }

        points.add(ChartDataPoint(
          label: dayLabel,
          labelFull: dayLabelFull,
          value: dailyTotal,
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
            labelFull: 'Mgg 1 (Tgl 1-7)',
            startDay: 1,
            endDay: 7),
        ChartWeekRange(
            label: 'Mgg 2',
            labelFull: 'Mgg 2 (Tgl 8-14)',
            startDay: 8,
            endDay: 14),
        ChartWeekRange(
            label: 'Mgg 3',
            labelFull: 'Mgg 3 (Tgl 15-21)',
            startDay: 15,
            endDay: 21),
        ChartWeekRange(
            label: 'Mgg 4',
            labelFull: 'Mgg 4 (Tgl 22-$lastDay)',
            startDay: 22,
            endDay: lastDay),
      ];

      for (var range in weekRanges) {
        double weeklyTotal = 0;
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null &&
              parsedDate.month == now.month &&
              parsedDate.year == now.year) {
            if (parsedDate.day >= range.startDay &&
                parsedDate.day <= range.endDay) {
              final String statusStr = (token['status'] ??
                      token['order_status'] ??
                      token['status_text'] ??
                      '')
                  .toString()
                  .toLowerCase();
              final bool isPaid = statusStr == 'paid' ||
                  statusStr == 'selesai' ||
                  statusStr == 'completed' ||
                  statusStr == 'success' ||
                  statusStr == '2' ||
                  token['status'] == 2;
              if (isPaid) {
                weeklyTotal += getTransactionRevenueForUser(token, _userId!);
              }
            }
          }
        }

        points.add(ChartDataPoint(
          label: range.label,
          labelFull: range.labelFull,
          value: weeklyTotal,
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
        // Rentang pendek: Tampilkan harian secara presisi
        for (int i = 0; i <= daysDiff; i++) {
          final targetDate = _startDate!.add(Duration(days: i));
          final dayLabel = DateFormat('dd/MM').format(targetDate);
          final dayLabelFull =
              DateFormat('EEEE, dd MMM yyyy').format(targetDate);

          double dailyTotal = 0;
          for (var token in data) {
            final dateRaw = token['created_at']?.toString() ?? '';
            final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
            if (parsedDate != null && _isSameDay(parsedDate, targetDate)) {
              final String statusStr = (token['status'] ??
                      token['order_status'] ??
                      token['status_text'] ??
                      '')
                  .toString()
                  .toLowerCase();
              final bool isPaid = statusStr == 'paid' ||
                  statusStr == 'selesai' ||
                  statusStr == 'completed' ||
                  statusStr == 'success' ||
                  statusStr == '2' ||
                  token['status'] == 2;
              if (isPaid) {
                dailyTotal += getTransactionRevenueForUser(token, _userId!);
              }
            }
          }

          points.add(ChartDataPoint(
            label: dayLabel,
            labelFull: dayLabelFull,
            value: dailyTotal,
          ));
        }
      } else {
        // Rentang panjang: bagi menjadi 5 segmen pilar grafik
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
                final String statusStr = (token['status'] ??
                        token['order_status'] ??
                        token['status_text'] ??
                        '')
                    .toString()
                    .toLowerCase();
                final bool isPaid = statusStr == 'paid' ||
                    statusStr == 'selesai' ||
                    statusStr == 'completed' ||
                    statusStr == 'success' ||
                    statusStr == '2' ||
                    token['status'] == 2;
                if (isPaid) {
                  segmentTotal += getTransactionRevenueForUser(token, _userId!);
                }
              }
            }
          }

          points.add(ChartDataPoint(
            label: label,
            labelFull: labelFull,
            value: segmentTotal,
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
        for (var token in data) {
          final dateRaw = token['created_at']?.toString() ?? '';
          final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
          if (parsedDate != null &&
              parsedDate.month == m &&
              parsedDate.year == now.year) {
            final String statusStr = (token['status'] ??
                    token['order_status'] ??
                    token['status_text'] ??
                    '')
                .toString()
                .toLowerCase();
            final bool isPaid = statusStr == 'paid' ||
                statusStr == 'selesai' ||
                statusStr == 'completed' ||
                statusStr == 'success' ||
                statusStr == '2' ||
                token['status'] == 2;
            if (isPaid) {
              monthlyTotal += getTransactionRevenueForUser(token, _userId!);
            }
          }
        }

        points.add(ChartDataPoint(
          label: monthNames[m - 1],
          labelFull: '${monthNamesFull[m - 1]} ${now.year}',
          value: monthlyTotal,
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

  ChartDataPoint({
    required this.label,
    required this.labelFull,
    required this.value,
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
