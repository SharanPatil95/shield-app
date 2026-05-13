import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/call_blocker_service.dart';
import '../models/blocked_call.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = CallBlockerService.instance;
    final stats = service.getStats();
    final calls = service.blockedCalls;

    final total = stats['total']!;
    final scam = stats['scam']!;
    final promo = stats['promo']!;
    final robo = stats['robo']!;
    final unknown = stats['unknown']!;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      backgroundColor: const Color(0xFFF5F5F0),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total blocked', style: TextStyle(fontSize: 13, color: Colors.grey)),
                Text('$total calls', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF042C53))),
                const SizedBox(height: 4),
                const Text('All time protection summary', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (total > 0) ...[
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('By category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(PieChartData(
                            sections: [
                              if (scam > 0) PieChartSectionData(value: scam.toDouble(), color: const Color(0xFFE24B4A), title: '', radius: 60),
                              if (promo > 0) PieChartSectionData(value: promo.toDouble(), color: const Color(0xFFEF9F27), title: '', radius: 60),
                              if (robo > 0) PieChartSectionData(value: robo.toDouble(), color: const Color(0xFF7F77DD), title: '', radius: 60),
                              if (unknown > 0) PieChartSectionData(value: unknown.toDouble(), color: const Color(0xFF888780), title: '', radius: 60),
                            ],
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                          )),
                        ),
                        const SizedBox(width: 20),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _legend('Scam', scam, const Color(0xFFE24B4A)),
                            const SizedBox(height: 12),
                            _legend('Promo', promo, const Color(0xFFEF9F27)),
                            const SizedBox(height: 12),
                            _legend('Robocall', robo, const Color(0xFF7F77DD)),
                            const SizedBox(height: 12),
                            _legend('Unknown', unknown, const Color(0xFF888780)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Weekly activity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  SizedBox(height: 160, child: _buildWeeklyChart(calls)),
                ],
              ),
            ),
          ] else ...[
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(48),
              child: const Column(
                children: [
                  Icon(Icons.bar_chart, size: 56, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No data yet', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  SizedBox(height: 4),
                  Text('Reports will appear once Shield blocks some calls', style: TextStyle(fontSize: 13, color: Colors.grey), textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _legend(String label, int count, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('$label ($count)', style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildWeeklyChart(List<BlockedCall> calls) {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final count = calls.where((c) {
        final d = c.timestamp;
        return d.year == day.year && d.month == day.month && d.day == day.day;
      }).length;
      return FlSpot(i.toDouble(), count.toDouble());
    });

    final labels = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return names[day.weekday - 1];
    });

    return LineChart(LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1,
        getDrawingHorizontalLine: (_) => FlLine(color: const Color(0xFFF0F0F0), strokeWidth: 1)),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
          getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: Colors.grey)))),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 20,
          getTitlesWidget: (v, _) => Text(labels[v.toInt()], style: const TextStyle(fontSize: 10, color: Colors.grey)))),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: days,
          isCurved: true,
          color: const Color(0xFF185FA5),
          barWidth: 2.5,
          dotData: FlDotData(show: true,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 4, color: const Color(0xFF185FA5), strokeColor: Colors.white, strokeWidth: 2)),
          belowBarData: BarAreaData(show: true, color: const Color(0xFF185FA5).withOpacity(0.08)),
        ),
      ],
    ));
  }
}
