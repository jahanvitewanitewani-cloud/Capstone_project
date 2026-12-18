import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import '../api_config.dart';

class AdvancedDashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AdvancedDashboardScreen({super.key, this.userData});

  @override
  State<AdvancedDashboardScreen> createState() =>
      _AdvancedDashboardScreenState();
}

class _AdvancedDashboardScreenState extends State<AdvancedDashboardScreen>
    with SingleTickerProviderStateMixin {

  List earnings = [];
  double totalEarnings = 0;
  int totalBookings = 0;
  double avgEarning = 0;
  double highestDay = 0;
  bool isLoading = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    fetchData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> fetchData() async {
    final shelterId = widget.userData?["shelter_id"];
    if (shelterId == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final url = "${ApiConfig.baseUrl}/api/shelter-earnings-dashboard/$shelterId/";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List earningsList = data["earnings_chart"] ?? [];

        final total = (data["total_earnings"] ?? 0).toDouble();
        final highest = earningsList.isEmpty
            ? 0.0
            : earningsList
            .map((e) => double.parse(e["total"].toString()))
            .reduce((a, b) => a > b ? a : b);

        setState(() {
          earnings = earningsList;
          totalEarnings = total;
          totalBookings = earningsList.length;
          avgEarning = earningsList.isEmpty ? 0 : total / earningsList.length;
          highestDay = highest.toDouble();
          isLoading = false;
        });

        _animController.forward();
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Dashboard error: $e");
      setState(() => isLoading = false);
    }
  }

  List<FlSpot> getSpots() {
    if (earnings.isEmpty) {
      // Show flat line when no data
      return [const FlSpot(0, 0), const FlSpot(1, 0)];
    }
    return List.generate(earnings.length, (i) {
      return FlSpot(
        i.toDouble(),
        double.parse(earnings[i]["total"].toString()),
      );
    });
  }

  String getLastDate() {
    if (earnings.isEmpty) return "No data yet";
    return earnings.last["date"] ?? "";
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAF6F2),
        body: Center(
          child: CircularProgressIndicator(color: Colors.brown),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ── HEADER ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userData?["shelter_name"] ?? "My Shelter",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3E2723),
                        ),
                      ),
                      const Text(
                        "Earnings Overview",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.brown,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.store, color: Colors.brown, size: 26),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              /// ── TOTAL EARNINGS BIG CARD ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.brown.shade700,
                      Colors.brown.shade400,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Total Earnings",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "₹${totalEarnings.toStringAsFixed(0)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      earnings.isEmpty
                          ? "No payments yet"
                          : "Last payment: ${getLastDate()}",
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ── STATS ROW ──
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.calendar_today,
                      label: "Active Days",
                      value: "$totalBookings",
                      color: Colors.orange.shade700,
                      bg: Colors.orange.shade50,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      icon: Icons.trending_up,
                      label: "Avg/Day",
                      value: "₹${avgEarning.toStringAsFixed(0)}",
                      color: Colors.green.shade700,
                      bg: Colors.green.shade50,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      icon: Icons.star,
                      label: "Best Day",
                      value: "₹${highestDay.toStringAsFixed(0)}",
                      color: Colors.purple.shade700,
                      bg: Colors.purple.shade50,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              /// ── CHART CARD ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Earnings Chart",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      earnings.isEmpty
                          ? "Payments will appear here once received"
                          : "${earnings.length} day(s) of data",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 180,
                      child: earnings.isEmpty
                          ? _emptyChartPlaceholder()
                          : LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.grey.shade100,
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (val, meta) => Text(
                                  "₹${val.toInt()}",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, meta) {
                                  final idx = val.toInt();
                                  if (idx < 0 || idx >= earnings.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final date = earnings[idx]["date"] ?? "";
                                  final parts = date.split("-");
                                  final label = parts.length >= 3
                                      ? "${parts[2]}/${parts[1]}"
                                      : date;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: getSpots(),
                              isCurved: true,
                              barWidth: 3,
                              color: Colors.brown.shade600,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, bar, index) =>
                                    FlDotCirclePainter(
                                      radius: 4,
                                      color: Colors.brown.shade700,
                                      strokeColor: Colors.white,
                                      strokeWidth: 2,
                                    ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.brown.shade200.withOpacity(0.5),
                                    Colors.brown.shade50.withOpacity(0.05),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ── RECENT EARNINGS LIST ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recent Payments",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                    const SizedBox(height: 14),
                    earnings.isEmpty
                        ? _emptyState()
                        : Column(
                      children: earnings.reversed
                          .take(5)
                          .map((e) => _paymentRow(e))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _paymentRow(Map e) {
    final date = e["date"] ?? "";
    final amount = double.parse(e["total"].toString());
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.brown.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.payments_outlined,
                color: Colors.brown, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              date,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
          Text(
            "₹${amount.toStringAsFixed(0)}",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF3E2723),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyChartPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart_rounded,
              size: 52, color: Colors.brown.shade100),
          const SizedBox(height: 10),
          Text(
            "Chart will appear after first payment",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_rounded, size: 48, color: Colors.brown.shade100),
            const SizedBox(height: 10),
            Text(
              "No payments received yet",
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              "Approve bookings to start earning",
              style: TextStyle(color: Colors.grey.shade300, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}