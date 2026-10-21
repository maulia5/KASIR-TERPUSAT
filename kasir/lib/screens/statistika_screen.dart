import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardKantinProvider>();
    final statsProvider = context.watch<StatistikaProvider>();

    final isDark = dashboardProvider.isDarkMode;

    final c = AppColors.adaptive(isDark);
    final primaryColor = c.primary;
    final accentColor = c.accent;
    final bgColor = c.background;
    final cardColor = c.card;
    final borderColor = c.outline;
    final textColor = c.textPrimary;
    final subTextColor = c.textSecondary;
    final shadowColor = isDark
        ? Colors.black.withOpacity(0.4)
        : const Color(0xFF005F5A).withOpacity(0.04);

    final bool isLoading = statsProvider.loading;
    final List<Map<String, dynamic>> displayedTokens =
        statsProvider.searchedTransactions;
    final List<ChartDataPoint> chartPoints = statsProvider.chartData;

    final int totalOmzet = statsProvider.totalRevenue;
    final int totalSukses = statsProvider.successCount;
    final int totalPendingGagal = statsProvider.pendingFailedCount;
    final int rataRataTransaksi = statsProvider.averageTransactionSize;

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: bgColor,
      ),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: cardColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                color: textColor, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Statistika Bisnis',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(color: borderColor.withOpacity(0.5), height: 1),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.refresh_rounded,
                      color: primaryColor, size: 22),
                  onPressed: () {
                    statsProvider.loadData(widget.userId);
                  },
                ),
              ),
            )
          ],
        ),
        body: SafeArea(
          child: isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: primaryColor,
                        strokeWidth: 3,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Memuat data statistik...',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14,
                          color: subTextColor,
                        ),
                      )
                    ],
                  ),
                )
              : SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Banner Ringkasan ---
                      _buildWelcomeBanner(
                          isDark, primaryColor, accentColor, totalOmzet),
                      const SizedBox(height: 24),

                      // --- Segmented Control Periode ---
                      _buildPeriodSelector(statsProvider, primaryColor,
                          cardColor, borderColor, textColor),
                      const SizedBox(height: 20),

                      // --- Metrik Grid ---
                      _buildMetricGrid(
                        totalOmzet,
                        totalSukses,
                        totalPendingGagal,
                        rataRataTransaksi,
                        cardColor,
                        borderColor,
                        textColor,
                        subTextColor,
                        shadowColor,
                        primaryColor,
                        accentColor,
                      ),
                      const SizedBox(height: 24),

                      // --- Grafik Kustom Periodik ---
                      _buildCustomChartSection(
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

                      // --- Daftar Token Riwayat ---
                      _buildHistorySection(
                        statsProvider,
                        displayedTokens,
                        cardColor,
                        borderColor,
                        textColor,
                        subTextColor,
                        primaryColor,
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  /// Banner Sambutan Ringkasan
  Widget _buildWelcomeBanner(
      bool isDark, Color primaryColor, Color accentColor, int totalOmzet) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF141416), const Color(0xFF1A1A1E)]
              : [primaryColor, const Color(0xFF007A73)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(isDark ? 0.1 : 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.trending_up_rounded,
              size: 140,
              color: Colors.white.withOpacity(0.06),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, color: Color(0xFFFFF3E0), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Live Performance',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white.withOpacity(0.95),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.white.withOpacity(0.15), height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pendapatan Bersih',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatCurrency(totalOmzet),
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  )
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15);
  }

  /// Segmented Control Filter Periode (Mendukung kalender kustom)
  Widget _buildPeriodSelector(
    StatistikaProvider statsProvider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final dateRangeStr = statsProvider.filterPeriod == 'minggu'
        ? '7 Hari Terakhir'
        : statsProvider.filterPeriod == 'bulan'
            ? 'Bulan Ini (Month to Date)'
            : statsProvider.filterPeriod == 'tahun'
                ? 'Tahun Ini (Year to Date)'
                : statsProvider.startDate != null &&
                        statsProvider.endDate != null
                    ? '${DateFormat('dd MMM yyyy').format(statsProvider.startDate!)} s/d ${DateFormat('dd MMM yyyy').format(statsProvider.endDate!)}'
                    : 'Pilih rentang tanggal';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rentang Waktu Laporan',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        // List Pill Horizontal (Bagus & Tidak Sempit)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            children: [
              _buildFilterPill(
                  statsProvider,
                  'minggu',
                  'Mingguan',
                  Icons.calendar_view_week_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor),
              const SizedBox(width: 8),
              _buildFilterPill(
                  statsProvider,
                  'bulan',
                  'Bulanan',
                  Icons.calendar_view_month_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor),
              const SizedBox(width: 8),
              _buildFilterPill(
                  statsProvider,
                  'tahun',
                  'Tahunan',
                  Icons.calendar_today_rounded,
                  primaryColor,
                  cardColor,
                  borderColor,
                  textColor),
              const SizedBox(width: 8),
              _buildCalendarPickerPill(statsProvider, primaryColor, cardColor,
                  borderColor, textColor),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Banner info aktif premium
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: primaryColor.withOpacity(0.12), width: 1.2),
          ),
          child: Row(
            children: [
              Icon(Icons.date_range_rounded, color: primaryColor, size: 18),
              const SizedBox(width: 10),
              Text(
                'Periode Terfilter:',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: textColor.withOpacity(0.7),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dateRangeStr,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08);
  }

  Widget _buildFilterPill(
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
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : borderColor.withOpacity(0.8),
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.2),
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
                size: 16,
                color: isSelected ? Colors.white : textColor.withOpacity(0.6),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.white : textColor.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarPickerPill(
    StatistikaProvider statsProvider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final bool isSelected = statsProvider.filterPeriod == 'kustom';
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: 'Pilih Rentang Tanggal Kustom',
        child: InkWell(
          onTap: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              initialDateRange: statsProvider.startDate != null &&
                      statsProvider.endDate != null
                  ? DateTimeRange(
                      start: statsProvider.startDate!,
                      end: statsProvider.endDate!)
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
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [primaryColor, const Color(0xFF007A73)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : borderColor.withOpacity(0.8),
                width: 1.2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.2),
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
                  size: 16,
                  color: isSelected ? Colors.white : primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Pilih Tanggal',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color:
                        isSelected ? Colors.white : textColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Metric Cards Grid
  Widget _buildMetricGrid(
    int totalOmzet,
    int totalSukses,
    int totalPendingGagal,
    int rataRata,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color shadowColor,
    Color primaryColor,
    Color accentColor,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final columns = isMobile ? 2 : 4;
        final double itemWidth =
            (constraints.maxWidth - (12 * (columns - 1))) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            HoverMetricCard(
              title: 'Total Omzet',
              value: _formatCurrency(totalOmzet),
              icon: Icons.monetization_on_rounded,
              iconColor: primaryColor,
              iconBg: primaryColor.withOpacity(0.08),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              shadowColor: shadowColor,
              width: itemWidth,
              trendLabel: '+12.4%',
              isPositiveTrend: true,
            ),
            HoverMetricCard(
              title: 'Pesanan Sukses',
              value: '$totalSukses',
              icon: Icons.check_circle_rounded,
              iconColor: const Color(0xFF2E7D32),
              iconBg: const Color(0xFFE8F5E9),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              shadowColor: shadowColor,
              width: itemWidth,
              trendLabel: 'Selesai',
              isPositiveTrend: true,
            ),
            HoverMetricCard(
              title: 'Pending / Gagal',
              value: '$totalPendingGagal',
              icon: Icons.pending_actions_rounded,
              iconColor: const Color(0xFFE65100),
              iconBg: const Color(0xFFFFF3E0),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              shadowColor: shadowColor,
              width: itemWidth,
              trendLabel: 'Perhatian',
              isPositiveTrend: false,
            ),
            HoverMetricCard(
              title: 'Rata-rata Transaksi',
              value: _formatCurrency(rataRata),
              icon: Icons.analytics_rounded,
              iconColor: const Color(0xFF0071E3),
              iconBg: const Color(0xFFE3F2FD),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: textColor,
              subTextColor: subTextColor,
              shadowColor: shadowColor,
              width: itemWidth,
              trendLabel: 'Stabil',
              isPositiveTrend: true,
            ),
          ],
        );
      },
    );
  }
}

class HoverMetricCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color subTextColor;
  final Color shadowColor;
  final double width;
  final String trendLabel;
  final bool isPositiveTrend;

  const HoverMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.subTextColor,
    required this.shadowColor,
    required this.width,
    required this.trendLabel,
    required this.isPositiveTrend,
    super.key,
  });

  @override
  State<HoverMetricCard> createState() => _HoverMetricCardState();
}

class _HoverMetricCardState extends State<HoverMetricCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? widget.iconColor.withOpacity(0.5)
                  : widget.borderColor.withOpacity(0.7),
              width: _isHovered ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? widget.iconColor.withOpacity(0.12)
                    : widget.shadowColor,
                blurRadius: _isHovered ? 16 : 12,
                offset: _isHovered ? const Offset(0, 6) : const Offset(0, 4),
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
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: widget.iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, color: widget.iconColor, size: 18),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.isPositiveTrend
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.trendLabel,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: widget.isPositiveTrend
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFE65100),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: widget.subTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.value,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: widget.textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

extension _StatistikaScreenStateExtension on _StatistikaScreenState {
  /// Custom Interactive Bar Chart Section
  Widget _buildCustomChartSection(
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
    for (var d in data) {
      if (d.value > maxVal) {
        maxVal = d.value;
      }
    }
    maxVal = maxVal * 1.15; // Beri margin atas 15%

    final int? activeHoverIndex = statsProvider.hoveredBarIndex;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren Omzet Terbayar',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Visualisasi tren pendapatan periode ini',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: primaryColor.withOpacity(0.15)),
                ),
                child: Text(
                  statsProvider.filterPeriod == 'minggu'
                      ? '7 Hari Terakhir'
                      : statsProvider.filterPeriod == 'bulan'
                          ? 'Minggu Ini'
                          : '12 Bulan',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: primaryColor,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 36),
          // Area Utama Grafik
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Label Sumbu Y
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_formatCompactCurrency(maxVal),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: subTextColor)),
                    Text(_formatCompactCurrency(maxVal * 0.67),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: subTextColor)),
                    Text(_formatCompactCurrency(maxVal * 0.33),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: subTextColor)),
                    Text('Rp0',
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: subTextColor)),
                  ],
                ),
                const SizedBox(width: 12),
                // Garis Axis Vertikal
                Container(
                    width: 1,
                    height: double.infinity,
                    color: borderColor.withOpacity(0.5)),
                const SizedBox(width: 8),
                // Area Batang Grafik
                Expanded(
                  child: Stack(
                    children: [
                      // Grid lines horisontal di latar belakang
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Divider(
                              color:
                                  borderColor.withOpacity(isDark ? 0.05 : 0.3),
                              height: 1),
                          Divider(
                              color:
                                  borderColor.withOpacity(isDark ? 0.05 : 0.3),
                              height: 1),
                          Divider(
                              color:
                                  borderColor.withOpacity(isDark ? 0.05 : 0.3),
                              height: 1),
                          const SizedBox(height: 1),
                        ],
                      ),
                      // Batang grafik
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(data.length, (index) {
                          final point = data[index];
                          final double barHeightFactor = point.value / maxVal;
                          final bool isHovered = activeHoverIndex == index;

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
                                          heightFactor:
                                              barHeightFactor.clamp(0.04, 1.0),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 250),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: isHovered
                                                    ? [
                                                        accentColor,
                                                        primaryColor
                                                      ]
                                                    : [
                                                        primaryColor,
                                                        primaryColor
                                                            .withOpacity(0.75)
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
                                                            .withOpacity(0.35),
                                                        blurRadius: 10,
                                                        offset:
                                                            const Offset(0, -3),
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
          // Garis Axis Horisontal
          Padding(
            padding: const EdgeInsets.only(left: 36.0),
            child: Container(height: 1, color: borderColor.withOpacity(0.5)),
          ),
          const SizedBox(height: 8),
          // Label Sumbu X
          Padding(
            padding: const EdgeInsets.only(left: 38.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: data.map((point) {
                return Expanded(
                  child: Text(
                    point.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: subTextColor.withOpacity(0.85),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          // Tooltip Nilai yang Aktif Disorot
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: activeHoverIndex != null
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: primaryColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.info_outline_rounded,
                              color: primaryColor, size: 16),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${data[activeHoverIndex].labelFull}: ',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: subTextColor,
                          ),
                        ),
                        Text(
                          _formatCurrency(data[activeHoverIndex].value.toInt()),
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 14,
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
    ).animate().fadeIn(duration: 450.ms, delay: 100.ms).slideY(begin: 0.1);
  }

  /// List Section Riwayat Token Historis
  Widget _buildHistorySection(
    StatistikaProvider statsProvider,
    List<Map<String, dynamic>> tokens,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
    Color primaryColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar Riwayat Token Historis',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),
          // Kotak Pencarian Riwayat
          TextField(
            controller: _searchController,
            onChanged: (val) => statsProvider.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: 'Cari token, nama, atau produk...',
              hintStyle:
                  TextStyle(fontSize: 13, color: subTextColor.withOpacity(0.5)),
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
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: borderColor.withOpacity(0.6)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: borderColor.withOpacity(0.6)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: primaryColor, width: 1.5),
              ),
              fillColor: isDarkMode(context)
                  ? const Color(0xFF1A1A1E)
                  : const Color(0xFFF5F5F5),
              filled: true,
            ),
          ),
          const SizedBox(height: 20),
          // List Token
          if (tokens.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 48, color: subTextColor.withOpacity(0.3)),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada riwayat token terfilter.',
                      style: TextStyle(
                          color: subTextColor,
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13),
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
              separatorBuilder: (context, index) =>
                  Divider(color: borderColor.withOpacity(0.5), height: 24),
              itemBuilder: (context, index) {
                final token = tokens[index];
                final code =
                    token['no_transaksi'] ?? token['transaction_number'] ?? '-';
                final customerName = token['customer_name'] ?? '-';
                final nominal = statsProvider.getTransactionRevenueForUser(
                    token, widget.userId);
                final dateRaw = token['created_at']?.toString() ?? '';
                final parsedDate = DateTime.tryParse(dateRaw)?.toLocal();
                final String dateStr = parsedDate != null
                    ? DateFormat('dd MMM yyyy, HH:mm').format(parsedDate)
                    : 'Waktu tidak diketahui';

                // Status Badge
                final String statusStr = (token['status'] ??
                        token['order_status'] ??
                        token['status_text'] ??
                        '')
                    .toString()
                    .toLowerCase();
                Color statusBgColor;
                Color statusTextColor;
                String statusLabel;

                if (statusStr == 'paid' ||
                    statusStr == 'selesai' ||
                    statusStr == 'completed' ||
                    statusStr == 'success' ||
                    statusStr == '2' ||
                    token['status'] == 2) {
                  statusBgColor = const Color(0xFFE8F5E9);
                  statusTextColor = const Color(0xFF2E7D32);
                  statusLabel = 'Terbayar';
                } else if (statusStr == 'failed' ||
                    statusStr == 'gagal' ||
                    statusStr == '3' ||
                    token['status'] == 3) {
                  statusBgColor = const Color(0xFFFFEBEE);
                  statusTextColor = const Color(0xFFC62828);
                  statusLabel = 'Gagal';
                } else {
                  statusBgColor = const Color(0xFFFFF3E0);
                  statusTextColor = const Color(0xFFEF6C00);
                  statusLabel = 'Pending';
                }

                return InkWell(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Token $code disalin ke clipboard!'),
                        backgroundColor: primaryColor,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      // Icon Tiket
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.confirmation_number_rounded,
                            color: primaryColor, size: 22),
                      ),
                      const SizedBox(width: 14),
                      // Detail Pelanggan & Produk
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              code,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              customerName,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11.5,
                                color: subTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dateStr,
                              style: TextStyle(
                                fontSize: 10,
                                color: subTextColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Nominal & Status Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatCurrency((nominal as num).toInt()),
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusBgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: statusTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    ).animate().fadeIn(duration: 450.ms, delay: 200.ms).slideY(begin: 0.1);
  }

  // --- LOGIC HELPER ---

  bool isDarkMode(BuildContext context) {
    return context.read<DashboardKantinProvider>().isDarkMode;
  }

  String _formatCurrency(int val) {
    final format =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    return format.format(val);
  }

  String _formatCompactCurrency(double val) {
    if (val >= 1000000) {
      return 'Rp${(val / 1000000).toStringAsFixed(1)}jt';
    } else if (val >= 1000) {
      return 'Rp${(val / 1000).toStringAsFixed(0)}rb';
    }
    return 'Rp${val.toStringAsFixed(0)}';
  }
}
