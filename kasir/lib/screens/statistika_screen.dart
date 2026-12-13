import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../viewmodels/statistika_provider.dart';
import '../theme/app_colors.dart';

class StatistikaScreen extends StatefulWidget {
  final int userId;
  const StatistikaScreen({super.key, required this.userId});

  @override
  State<StatistikaScreen> createState() => _StatistikaScreenState();
}

class _StatistikaScreenState extends State<StatistikaScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatistikaProvider>().loadData(widget.userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatCurrency(int val) {
    final format =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return format.format(val);
  }

  String _formatCompact(double val) {
    if (val >= 1000000) {
      return 'Rp${(val / 1000000).toStringAsFixed(1)}jt';
    } else if (val >= 1000) {
      return 'Rp${(val / 1000).toStringAsFixed(0)}rb';
    }
    return 'Rp${val.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardKantinProvider>();
    final statsProvider = context.watch<StatistikaProvider>();

    final isDark = dashboardProvider.isDarkMode;
    final c = AppColors.adaptive(isDark);
    final primaryColor = c.primary;
    final accentColor = c.accent;
    final bgColor = isDark ? const Color(0xFF101114) : const Color(0xFFF7F9FC);
    final cardColor = c.card;
    final borderColor = c.outline.withOpacity(isDark ? 0.25 : 0.65);
    final textColor = c.textPrimary;
    final subTextColor = c.textSecondary;

    final bool isLoading = statsProvider.loading;
    final List<Map<String, dynamic>> displayedTokens =
        statsProvider.searchedTransactions;
    final List<ChartDataPoint> chartPoints = statsProvider.chartData;

    final int totalOmzet = statsProvider.totalRevenue;
    final int totalSukses = statsProvider.successCount;
    final int totalPendingGagal = statsProvider.pendingFailedCount;
    final int rataRata = statsProvider.averageTransactionSize;
    final List<Map<String, dynamic>> topProducts = statsProvider.topProducts;
    final Map<String, dynamic> paymentStats = statsProvider.paymentMethodStats;

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: bgColor,
      ),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 0. HERO HEADER BANNER (Standardized Navigation)
                    _buildHeroBanner(
                      isDark,
                      textColor,
                      subTextColor,
                      primaryColor,
                      borderColor,
                      statsProvider,
                    ),
                    const SizedBox(height: 22),

                    if (isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 80),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: CircularProgressIndicator(
                                  color: primaryColor,
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Memuat data performa kantin...',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      // 1. PERIOD SELECTOR (Pill Switcher)
                      _buildPeriodSelector(
                            statsProvider,
                            primaryColor,
                            cardColor,
                            borderColor,
                            textColor,
                            subTextColor,
                            isDark,
                          ),
                          const SizedBox(height: 22),

                          // 3. 4-METRIC KPI GRID
                          _buildMetricGrid(
                            totalOmzet,
                            totalSukses,
                            totalPendingGagal,
                            rataRata,
                            cardColor,
                            borderColor,
                            textColor,
                            subTextColor,
                            primaryColor,
                            isDark,
                          ),
                          const SizedBox(height: 24),

                          // 4. INTERACTIVE REVENUE CHART
                          _buildChartSection(
                            statsProvider,
                            chartPoints,
                            cardColor,
                            borderColor,
                            textColor,
                            subTextColor,
                            primaryColor,
                            accentColor,
                            isDark,
                          ),
                          const SizedBox(height: 24),

                          // 5. DUAL INSIGHT SECTION: Top Menu & Payment Breakdown
                          _buildDualInsightSection(
                            topProducts,
                            paymentStats,
                            cardColor,
                            borderColor,
                            textColor,
                            subTextColor,
                            primaryColor,
                            accentColor,
                            isDark,
                          ),
                          const SizedBox(height: 24),

                          // 6. HISTORICAL TOKEN TRANSACTIONS WITH TABS
                          _buildHistorySection(
                            statsProvider,
                            displayedTokens,
                            cardColor,
                            borderColor,
                            textColor,
                            subTextColor,
                            primaryColor,
                            isDark,
                          ),
                          const SizedBox(height: 32),
                        ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  }

  // =========================================================================
  // 0. HERO BANNER (Standardized Navigation & Header)
  // =========================================================================
  Widget _buildHeroBanner(
    bool isDark,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    Color borderColor,
    StatistikaProvider statsProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0B2522), const Color(0xFF003835)]
              : [const Color(0xFFE0F2F1), const Color(0xFFB2DFDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? const Color(0xFF005F5A).withOpacity(0.3)
              : const Color(0xFF80CBC4).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF005F5A).withOpacity(isDark ? 0.15 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 650;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tombol Kembali Ke Dashboard (Sama persis dengan di Pesanan)
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.6),
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFF80CBC4).withOpacity(0.3),
                    ),
                  ),
                ),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: isDark ? Colors.white : const Color(0xFF005F5A),
                  size: 18,
                ),
                tooltip: 'Kembali ke Beranda',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? const Color(0xFF7DD6CE)
                                : const Color(0xFF005F5A))
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'FOOD BYTE • ANALYTICS & INSIGHTS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFF7DD6CE)
                              : const Color(0xFF005F5A),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Statistika & Performa',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isMobile ? 26 : 34,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF0A2B27),
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Analisis omzet, menu terlaris, dan tren penjualan kantin Anda secara langsung.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isMobile ? 13 : 14.5,
                        color: isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF2C5E5A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(isDark ? 0.05 : 0.45),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 46,
                    color:
                        isDark ? const Color(0xFF7DD6CE) : const Color(0xFF005F5A),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // =========================================================================
  // 1. PERIOD SELECTOR
  // =========================================================================
  Widget _buildPeriodSelector(
    StatistikaProvider statsProvider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    bool isDark,
  ) {
    final currentPeriod = statsProvider.filterPeriod;
    final now = DateTime.now();
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final monthName = months[now.month - 1];
    final dateRangeStr = currentPeriod == 'minggu'
        ? '7 Hari Terakhir (Senin s/d Hari ini)'
        : currentPeriod == 'bulan'
            ? 'Bulan Ini ($monthName ${now.year})'
            : currentPeriod == 'tahun'
                ? 'Tahun Berjalan (${now.year})'
                : statsProvider.startDate != null &&
                        statsProvider.endDate != null
                    ? '${DateFormat('dd MMM yyyy').format(statsProvider.startDate!)} s/d ${DateFormat('dd MMM yyyy').format(statsProvider.endDate!)}'
                    : 'Rentang Kustom';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, color: primaryColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Pilih Rentang Waktu',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  dateRangeStr,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterButton(
                  statsProvider,
                  'minggu',
                  '7 Hari Terakhir',
                  Icons.view_week_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor,
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  statsProvider,
                  'bulan',
                  'Bulan Ini',
                  Icons.calendar_view_month_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor,
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  statsProvider,
                  'tahun',
                  'Tahun Ini',
                  Icons.calendar_today_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor,
                ),
                const SizedBox(width: 8),
                _buildCustomCalendarButton(
                  statsProvider,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    StatistikaProvider statsProvider,
    String key,
    String label,
    IconData icon,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final bool isSelected = statsProvider.filterPeriod == key;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => statsProvider.setPeriod(key),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? primaryColor : borderColor,
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : textColor.withOpacity(0.65),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : textColor.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomCalendarButton(
    StatistikaProvider statsProvider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final bool isSelected = statsProvider.filterPeriod == 'kustom';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          final DateTimeRange? picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2023),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            initialDateRange: statsProvider.startDate != null &&
                    statsProvider.endDate != null
                ? DateTimeRange(
                    start: statsProvider.startDate!, end: statsProvider.endDate!)
                : DateTimeRange(
                    start: DateTime.now().subtract(const Duration(days: 7)),
                    end: DateTime.now(),
                  ),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: primaryColor,
                    onPrimary: Colors.white,
                    surface: cardColor,
                    onSurface: textColor,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            statsProvider.setCustomRange(picked.start, picked.end);
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? primaryColor : borderColor,
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range_rounded,
                size: 15,
                color: isSelected ? Colors.white : primaryColor,
              ),
              const SizedBox(width: 7),
              Text(
                'Pilih Tanggal',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : textColor.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 3. 4-METRIC KPI GRID
  // =========================================================================
  Widget _buildMetricGrid(
    int totalOmzet,
    int totalSukses,
    int totalPendingGagal,
    int rataRata,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 620;
        final int columns = isMobile ? 2 : 4;
        final double spacing = 12;
        final double itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            _buildMetricCard(
              title: 'Total Omzet',
              value: _formatCurrency(totalOmzet),
              icon: Icons.payments_rounded,
              iconColor: const Color(0xFF10B981),
              iconBg: const Color(0xFF10B981).withOpacity(0.12),
              badgeLabel: 'Terbayar',
              badgeColor: const Color(0xFF10B981),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              width: itemWidth,
            ),
            _buildMetricCard(
              title: 'Pesanan Sukses',
              value: '$totalSukses Pesanan',
              icon: Icons.task_alt_rounded,
              iconColor: const Color(0xFF0284C7),
              iconBg: const Color(0xFF0284C7).withOpacity(0.12),
              badgeLabel: 'Selesai',
              badgeColor: const Color(0xFF0284C7),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              width: itemWidth,
            ),
            _buildMetricCard(
              title: 'Pending / Gagal',
              value: '$totalPendingGagal Pesanan',
              icon: Icons.hourglass_top_rounded,
              iconColor: const Color(0xFFF59E0B),
              iconBg: const Color(0xFFF59E0B).withOpacity(0.12),
              badgeLabel: totalPendingGagal > 0 ? 'Perlu Cek' : 'Bersih',
              badgeColor: const Color(0xFFF59E0B),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              width: itemWidth,
            ),
            _buildMetricCard(
              title: 'Rata-Rata Order',
              value: _formatCurrency(rataRata),
              icon: Icons.pie_chart_outline_rounded,
              iconColor: const Color(0xFF8B5CF6),
              iconBg: const Color(0xFF8B5CF6).withOpacity(0.12),
              badgeLabel: 'AOV',
              badgeColor: const Color(0xFF8B5CF6),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              width: itemWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String badgeLabel,
    required Color badgeColor,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: subTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. INTERACTIVE REVENUE CHART
  // =========================================================================
  Widget _buildChartSection(
    StatistikaProvider statsProvider,
    List<ChartDataPoint> data,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    Color accentColor,
    bool isDark,
  ) {
    double maxVal = 10000;
    ChartDataPoint? peakPoint;
    for (var d in data) {
      if (d.value > maxVal) {
        maxVal = d.value;
      }
      if (peakPoint == null || d.value > peakPoint.value) {
        peakPoint = d;
      }
    }
    maxVal = maxVal * 1.2; // Headroom 20%

    final int? hoveredIndex = statsProvider.hoveredBarIndex;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bar_chart_rounded,
                            color: primaryColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Tren Omzet Terbayar',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ketuk atau arahkan kursor ke batang diagram untuk rincian harian',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (peakPoint != null && peakPoint.value > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF10B981).withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_upward_rounded,
                          color: Color(0xFF10B981), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Puncak: ${_formatCompact(peakPoint.value)} (${peakPoint.label})',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),

          // Area Batang & Garis Grafik
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Sumbu Y
                SizedBox(
                  width: 58,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_formatCompact(maxVal),
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: subTextColor)),
                      Text(_formatCompact(maxVal * 0.75),
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: subTextColor)),
                      Text(_formatCompact(maxVal * 0.5),
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: subTextColor)),
                      Text(_formatCompact(maxVal * 0.25),
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: subTextColor)),
                      Text('Rp0',
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: subTextColor)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Garis Pemisah Sumbu Y
                Container(width: 1.2, color: borderColor),
                const SizedBox(width: 10),

                // Area Batang Grafik
                Expanded(
                  child: Stack(
                    children: [
                      // Grid Lines Horizontal
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Divider(color: borderColor.withOpacity(0.4), height: 1),
                          Divider(color: borderColor.withOpacity(0.4), height: 1),
                          Divider(color: borderColor.withOpacity(0.4), height: 1),
                          Divider(color: borderColor.withOpacity(0.4), height: 1),
                          const SizedBox(height: 1),
                        ],
                      ),

                      // Bar Columns
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(data.length, (index) {
                          final point = data[index];
                          final double heightFactor = (point.value / maxVal)
                              .clamp(point.value > 0 ? 0.05 : 0.015, 1.0);
                          final bool isHovered = hoveredIndex == index;

                          return Expanded(
                            child: GestureDetector(
                              onTapDown: (_) =>
                                  statsProvider.setHoveredBarIndex(index),
                              child: MouseRegion(
                                onEnter: (_) =>
                                    statsProvider.setHoveredBarIndex(index),
                                onExit: (_) =>
                                    statsProvider.setHoveredBarIndex(null),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: FractionallySizedBox(
                                          heightFactor: heightFactor,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: isHovered
                                                    ? [
                                                        accentColor,
                                                        primaryColor
                                                      ]
                                                    : point.value > 0
                                                        ? [
                                                            primaryColor,
                                                            primaryColor
                                                                .withOpacity(
                                                                    0.75)
                                                          ]
                                                        : [
                                                            borderColor,
                                                            borderColor
                                                                .withOpacity(0.5)
                                                          ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                      top: Radius.circular(8)),
                                              boxShadow: isHovered
                                                  ? [
                                                      BoxShadow(
                                                        color: primaryColor
                                                            .withOpacity(0.4),
                                                        blurRadius: 12,
                                                        offset: const Offset(
                                                            0, -3),
                                                      )
                                                    ]
                                                  : [],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sumbu X Baseline
          Padding(
            padding: const EdgeInsets.only(left: 68.0),
            child: Container(height: 1.2, color: borderColor),
          ),
          const SizedBox(height: 8),

          // Label Sumbu X
          Padding(
            padding: const EdgeInsets.only(left: 68.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: data.map((pt) {
                return Expanded(
                  child: Text(
                    pt.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: subTextColor,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Floating Detail Card saat Bar Disorot
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: hoveredIndex != null
                ? Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: primaryColor.withOpacity(0.25), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.touch_app_rounded,
                                  color: primaryColor, size: 16),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data[hoveredIndex].labelFull,
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: subTextColor,
                                  ),
                                ),
                                Text(
                                  '${data[hoveredIndex].orderCount} Pesanan Terbayar',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          _formatCurrency(data[hoveredIndex].value.toInt()),
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 5. DUAL INSIGHT SECTION: Top Menu & Payment Methods
  // =========================================================================
  Widget _buildDualInsightSection(
    List<Map<String, dynamic>> topProducts,
    Map<String, dynamic> paymentStats,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    Color accentColor,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 750;

        if (isMobile) {
          return Column(
            children: [
              _buildTopProductsCard(topProducts, cardColor, borderColor,
                  textColor, subTextColor, primaryColor, accentColor),
              const SizedBox(height: 18),
              _buildPaymentMethodCard(paymentStats, cardColor, borderColor,
                  textColor, subTextColor, primaryColor, accentColor),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: _buildTopProductsCard(topProducts, cardColor, borderColor,
                  textColor, subTextColor, primaryColor, accentColor),
            ),
            const SizedBox(width: 18),
            Expanded(
              flex: 4,
              child: _buildPaymentMethodCard(paymentStats, cardColor,
                  borderColor, textColor, subTextColor, primaryColor, accentColor),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopProductsCard(
    List<Map<String, dynamic>> topProducts,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    Color accentColor,
  ) {
    int maxQty = 1;
    for (var p in topProducts) {
      final qty = p['qty'] as int? ?? 1;
      if (qty > maxQty) maxQty = qty;
    }

    final rankColors = [
      const Color(0xFFF59E0B), // Emas
      const Color(0xFF94A3B8), // Perak
      const Color(0xFFD97706), // Perunggu
      primaryColor,
      primaryColor,
    ];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events_rounded,
                        color: Color(0xFFF59E0B), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Top 5 Menu Terlaris',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              Text(
                'Volume Terjual',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: subTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (topProducts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        size: 40, color: subTextColor.withOpacity(0.4)),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada data penjualan menu di periode ini',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topProducts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final item = topProducts[index];
                final name = (item['name'] ?? 'Menu').toString();
                final qty = (item['qty'] as num?)?.toInt() ??
                    int.tryParse(item['qty']?.toString() ?? '') ?? 0;
                final revenue = (item['revenue'] as num?)?.toInt() ??
                    int.tryParse(item['revenue']?.toString() ?? '') ?? 0;
                final double progress = (qty / maxQty).clamp(0.05, 1.0);
                final color = rankColors[index % rankColors.length];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Rank Badge
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: color,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Product Name
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Qty & Revenue
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$qty Porsi',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                            Text(
                              _formatCurrency(revenue),
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 10.5,
                                color: subTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: color.withOpacity(0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(
    Map<String, dynamic> paymentStats,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    Color accentColor,
  ) {
    final int cash = (paymentStats['cashAmount'] as num?)?.toInt() ?? 0;
    final int qris = (paymentStats['qrisAmount'] as num?)?.toInt() ?? 0;
    final int total = (paymentStats['totalAmount'] as num?)?.toInt() ?? 0;
    final int cashCount = (paymentStats['cashCount'] as num?)?.toInt() ?? 0;
    final int qrisCount = (paymentStats['qrisCount'] as num?)?.toInt() ?? 0;

    final double cashPercent = total > 0 ? (cash / total) : 0.0;
    final double qrisPercent = total > 0 ? (qris / total) : 0.0;
    final int flexCash = (cashPercent * 100).round().clamp(1, 100);
    final int flexQris = (qrisPercent * 100).round().clamp(1, 100);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: Color(0xFF0284C7), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'Metode Pembayaran',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Stacked Multi-Color Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  if (cashPercent > 0)
                    Expanded(
                      flex: flexCash,
                      child: Container(color: const Color(0xFF10B981)),
                    ),
                  if (qrisPercent > 0)
                    Expanded(
                      flex: flexQris,
                      child: Container(color: const Color(0xFF0284C7)),
                    ),
                  if (total == 0)
                    Expanded(
                      child: Container(color: borderColor),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Detail Cash Card
          _buildPaymentRow(
            title: 'Tunai (Cash)',
            amount: _formatCurrency(cash),
            count: '$cashCount Transaksi',
            percent: '${(cashPercent * 100).toStringAsFixed(1)}%',
            color: const Color(0xFF10B981),
            icon: Icons.money_rounded,
            borderColor: borderColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          const SizedBox(height: 12),

          // Detail QRIS / Digital Card
          _buildPaymentRow(
            title: 'QRIS & Digital',
            amount: _formatCurrency(qris),
            count: '$qrisCount Transaksi',
            percent: '${(qrisPercent * 100).toStringAsFixed(1)}%',
            color: const Color(0xFF0284C7),
            icon: Icons.qr_code_rounded,
            borderColor: borderColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          const SizedBox(height: 16),

          // Highlight Insight
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (qrisPercent >= cashPercent
                      ? const Color(0xFF0284C7)
                      : const Color(0xFF10B981))
                  .withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.insights_rounded,
                  color: qrisPercent >= cashPercent
                      ? const Color(0xFF0284C7)
                      : const Color(0xFF10B981),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    total == 0
                        ? 'Belum ada transaksi di periode ini'
                        : qrisPercent >= cashPercent
                            ? 'Pembayaran QRIS/Digital mendominasi ${(qrisPercent * 100).toStringAsFixed(0)}% omzet'
                            : 'Pembayaran Tunai mendominasi ${(cashPercent * 100).toStringAsFixed(0)}% omzet',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: qrisPercent >= cashPercent
                          ? const Color(0xFF0369A1)
                          : const Color(0xFF047857),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentRow({
    required String title,
    required String amount,
    required String count,
    required String percent,
    required Color color,
    required IconData icon,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                Text(
                  count,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10.5,
                    color: subTextColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              Text(
                percent,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 6. HISTORICAL TOKEN TRANSACTIONS WITH STATUS CHIPS
  // =========================================================================
  Widget _buildHistorySection(
    StatistikaProvider statsProvider,
    List<Map<String, dynamic>> tokens,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Transaksi Pelanggan',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total ${tokens.length} transaksi pada filter aktif',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11.5,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search Field
          TextField(
            controller: _searchController,
            onChanged: (val) => statsProvider.setSearchQuery(val),
            style: TextStyle(fontSize: 13.5, color: textColor),
            decoration: InputDecoration(
              hintText: 'Cari nomor token, nama pelanggan, atau nama menu...',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                color: subTextColor.withOpacity(0.6),
              ),
              prefixIcon: Icon(Icons.search_rounded,
                  size: 20, color: subTextColor.withOpacity(0.7)),
              suffixIcon: statsProvider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        statsProvider.setSearchQuery('');
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: primaryColor, width: 1.5),
              ),
              fillColor: isDark
                  ? Colors.white.withOpacity(0.04)
                  : const Color(0xFFF8FAFC),
              filled: true,
            ),
          ),
          const SizedBox(height: 14),

          // Filter Status Chips (Semua, Terbayar, Pending, Gagal)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Row(
              children: [
                _buildStatusChip(statsProvider, 'semua', 'Semua Status',
                    primaryColor, cardColor, borderColor, textColor),
                const SizedBox(width: 8),
                _buildStatusChip(statsProvider, 'paid', 'Terbayar',
                    const Color(0xFF10B981), cardColor, borderColor, textColor),
                const SizedBox(width: 8),
                _buildStatusChip(statsProvider, 'pending', 'Pending',
                    const Color(0xFFF59E0B), cardColor, borderColor, textColor),
                const SizedBox(width: 8),
                _buildStatusChip(statsProvider, 'failed', 'Gagal / Batal',
                    const Color(0xFFEF4444), cardColor, borderColor, textColor),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Transaction List or Empty State
          if (tokens.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.receipt_long_rounded,
                          size: 40, color: subTextColor.withOpacity(0.4)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada riwayat transaksi yang cocok.',
                      style: TextStyle(
                        color: textColor,
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Coba ubah kata kunci pencarian atau sesuaikan filter status di atas.',
                      style: TextStyle(
                        color: subTextColor,
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tokens.length,
              separatorBuilder: (_, __) =>
                  Divider(color: borderColor.withOpacity(0.6), height: 22),
              itemBuilder: (context, index) {
                final token = tokens[index];
                final code = (token['token'] ??
                        token['no_transaksi'] ??
                        token['transaction_number'] ??
                        '-')
                    .toString();
                final customerName = (token['customer_name'] ?? 'Pelanggan').toString();
                final nominal = statsProvider.getTransactionRevenueForUser(
                    token, widget.userId);
                final dateRaw = token['created_at']?.toString() ?? '';
                final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
                final String dateStr = parsedDate != null
                    ? DateFormat('dd MMM yyyy, HH:mm').format(parsedDate)
                    : '-';

                // Item count for this kantin
                final itemsList = token['items'] as List<dynamic>? ?? [];
                int itemCount = 0;
                for (var it in itemsList) {
                  if (it['user_id']?.toString() == widget.userId.toString()) {
                    itemCount +=
                        int.tryParse(it['quantity']?.toString() ?? '1') ?? 1;
                  }
                }

                // Status Badge Info
                final bool isPaid = StatistikaProvider.isPaidToken(token);
                final bool isFailed = StatistikaProvider.isFailedToken(token);

                Color badgeBg;
                Color badgeText;
                String badgeLabel;

                if (isPaid) {
                  badgeBg = const Color(0xFF10B981).withOpacity(0.12);
                  badgeText = const Color(0xFF059669);
                  badgeLabel = 'Terbayar';
                } else if (isFailed) {
                  badgeBg = const Color(0xFFEF4444).withOpacity(0.12);
                  badgeText = const Color(0xFFDC2626);
                  badgeLabel = 'Gagal';
                } else {
                  badgeBg = const Color(0xFFF59E0B).withOpacity(0.12);
                  badgeText = const Color(0xFFD97706);
                  badgeLabel = 'Pending';
                }

                return InkWell(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text('Nomor Token $code disalin ke clipboard!'),
                          ],
                        ),
                        backgroundColor: primaryColor,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Row(
                      children: [
                        // Icon Token Ticket
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isPaid
                                ? const Color(0xFF10B981).withOpacity(0.1)
                                : isFailed
                                    ? const Color(0xFFEF4444).withOpacity(0.1)
                                    : const Color(0xFFF59E0B).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            isPaid
                                ? Icons.receipt_long_rounded
                                : Icons.receipt_outlined,
                            color: isPaid
                                ? const Color(0xFF059669)
                                : isFailed
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFFD97706),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Detail Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    code,
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: textColor,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(Icons.copy_rounded,
                                      size: 13,
                                      color: subTextColor.withOpacity(0.6)),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Text(
                                    customerName,
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 12,
                                      color: textColor.withOpacity(0.85),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (itemCount > 0) ...[
                                    Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      width: 3,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: subTextColor.withOpacity(0.5),
                                      ),
                                    ),
                                    Text(
                                      '$itemCount Menu',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 11,
                                        color: subTextColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                dateStr,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10.5,
                                  color: subTextColor.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Nominal & Status
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatCurrency(nominal.toInt()),
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
                                color: isPaid ? textColor : subTextColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badgeLabel,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: badgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(
    StatistikaProvider statsProvider,
    String key,
    String label,
    Color activeColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final bool isSelected = statsProvider.statusFilter == key;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => statsProvider.setStatusFilter(key),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withOpacity(0.15) : cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? activeColor : borderColor,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: activeColor,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? activeColor : textColor.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
