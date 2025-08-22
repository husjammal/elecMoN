import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/meter_reading.dart';
import '../utils/constants.dart';

class ConsumptionChart extends StatefulWidget {
  final List<MeterReading> readings;

  const ConsumptionChart({super.key, required this.readings});

  @override
  State<ConsumptionChart> createState() => _ConsumptionChartState();
}

class _ConsumptionChartState extends State<ConsumptionChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppConstants.animationDurationSlow,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.readings.isEmpty) {
      return _buildEmptyState();
    }

    final chartData = _prepareChartData();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Consumption Trend',
                      style: AppConstants.subheadingStyle,
                    ),
                    _buildLegend(),
                  ],
                ),
                const SizedBox(height: AppConstants.paddingLarge),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        horizontalInterval: 1,
                        verticalInterval: 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.3),
                            strokeWidth: 1,
                          );
                        },
                        getDrawingVerticalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.3),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 &&
                                  value.toInt() < chartData.length) {
                                return SideTitleWidget(
                                  axisSide: meta.axisSide,
                                  child: Text(
                                    DateFormat(
                                      'dd/MM',
                                    ).format(chartData[value.toInt()].date),
                                    style: AppConstants.captionStyle.copyWith(
                                      fontSize: 10,
                                    ),
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: AppConstants.captionStyle.copyWith(
                                  fontSize: 10,
                                ),
                              );
                            },
                            reservedSize: 42,
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      minX: 0,
                      maxX: (chartData.length - 1).toDouble(),
                      minY: 0,
                      maxY: _getMaxY(chartData),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _getSpots(chartData),
                          isCurved: true,
                          gradient: LinearGradient(
                            colors: [
                              AppConstants.primaryColor.withOpacity(0.8),
                              AppConstants.secondaryColor.withOpacity(0.8),
                            ],
                          ),
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: AppConstants.primaryColor,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                AppConstants.primaryColor.withOpacity(0.3),
                                AppConstants.primaryColor.withOpacity(0.1),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          //tooltipBgColor: AppConstants.surfaceColor,
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((LineBarSpot touchedSpot) {
                              final reading = chartData[touchedSpot.x.toInt()];
                              return LineTooltipItem(
                                '${reading.reading.toStringAsFixed(2)} kW\n${DateFormat('dd/MM/yyyy').format(reading.date)}',
                                AppConstants.bodyStyle,
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart,
                size: 48,
                color: Colors.grey.withOpacity(0.5),
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              Text(
                'No data available',
                style: AppConstants.captionStyle.copyWith(
                  color: Colors.grey.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add some readings to see the chart',
                style: AppConstants.captionStyle.copyWith(
                  fontSize: 12,
                  color: Colors.grey.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: AppConstants.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'Consumption',
          style: AppConstants.captionStyle.copyWith(fontSize: 12),
        ),
      ],
    );
  }

  List<MeterReading> _prepareChartData() {
    final sortedReadings = List<MeterReading>.from(widget.readings);
    sortedReadings.sort((a, b) => a.date.compareTo(b.date));
    return sortedReadings;
  }

  List<FlSpot> _getSpots(List<MeterReading> data) {
    return data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.reading);
    }).toList();
  }

  double _getMaxY(List<MeterReading> data) {
    if (data.isEmpty) return 100;
    final maxReading = data
        .map((r) => r.reading)
        .reduce((a, b) => a > b ? a : b);
    return maxReading * 1.1; // Add 10% padding
  }
}
