 import 'package:flutter/material.dart';
 import 'package:intl/intl.dart';
 import 'package:fl_chart/fl_chart.dart';
 import '../utils/database_helper.dart';
 import '../data/categories.dart';
 
 class StatisticsPage extends StatefulWidget {
   final String month;
 
   const StatisticsPage({super.key, required this.month});
 
   @override
   State<StatisticsPage> createState() => _StatisticsPageState();
 }
 
 class _StatisticsPageState extends State<StatisticsPage> {
   Map<String, double> _categoryTotals = {};
   double _monthTotal = 0;
   List<Map<String, dynamic>> _dailySums = [];
   bool _isLoading = true;
 
   @override
   void initState() {
     super.initState();
     _loadStats();
   }
 
   @override
   void didUpdateWidget(StatisticsPage oldWidget) {
     super.didUpdateWidget(oldWidget);
     if (oldWidget.month != widget.month) {
       _loadStats();
     }
   }
 
   Future<void> _loadStats() async {
     setState(() => _isLoading = true);
     final parts = widget.month.split('-');
     final year = int.parse(parts[0]);
     final month = int.parse(parts[1]);
 
     final db = DatabaseHelper.instance;
     _monthTotal = await db.getTotalByMonth(year, month);
     _categoryTotals = await db.getTotalByCategoryMonth(year, month);
     _dailySums = await db.getDailySumInMonth(year, month);
 
     if (mounted) setState(() => _isLoading = false);
   }
 
   @override
   Widget build(BuildContext context) {
     final theme = Theme.of(context);
     final f = NumberFormat('#,##0.00', 'zh_CN');
 
     return Scaffold(
       appBar: AppBar(
         title: const Text('统计'),
         actions: [
           IconButton(
             icon: const Icon(Icons.refresh),
             onPressed: _loadStats,
           ),
         ],
       ),
       body: _isLoading
           ? const Center(child: CircularProgressIndicator())
           : RefreshIndicator(
               onRefresh: _loadStats,
               child: SingleChildScrollView(
                 physics: const AlwaysScrollableScrollPhysics(),
                 padding: const EdgeInsets.all(16),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     // Month Total
                     Card(
                       child: Padding(
                         padding: const EdgeInsets.all(20),
                         child: Column(
                           children: [
                             Text(
                               '${widget.month.replaceAll('-', '年')}月 总支出',
                               style: theme.textTheme.bodyMedium?.copyWith(
                                 color: theme.colorScheme.onSurfaceVariant,
                               ),
                             ),
                             const SizedBox(height: 8),
                             Text(
                               '¥ ${f.format(_monthTotal)}',
                               style: theme.textTheme.headlineLarge?.copyWith(
                                 fontWeight: FontWeight.bold,
                                 color: theme.colorScheme.error,
                               ),
                             ),
                           ],
                         ),
                       ),
                     ),
                     const SizedBox(height: 16),
 
                     // Pie Chart
                     if (_categoryTotals.isNotEmpty) ...[
                       Text('分类占比',
                           style: theme.textTheme.titleMedium?.copyWith(
                               fontWeight: FontWeight.w600)),
                       const SizedBox(height: 8),
                       Card(
                         child: Padding(
                           padding: const EdgeInsets.all(16),
                           child: Column(
                             children: [
                               SizedBox(
                                 height: 220,
                                 child: _buildPieChart(theme),
                               ),
                               const Divider(),
                               ..._buildLegend(theme, f),
                             ],
                           ),
                         ),
                       ),
                     ],
                     const SizedBox(height: 16),
 
                     // Daily Trend
                     if (_dailySums.isNotEmpty) ...[
                       Text('每日趋势',
                           style: theme.textTheme.titleMedium?.copyWith(
                               fontWeight: FontWeight.w600)),
                       const SizedBox(height: 8),
                       Card(
                         child: Padding(
                           padding: const EdgeInsets.all(16),
                           child: SizedBox(
                             height: 200,
                             child: _buildLineChart(theme, f),
                           ),
                         ),
                       ),
                     ],
                   ],
                 ),
               ),
             ),
     );
   }
 
   Widget _buildPieChart(ThemeData theme) {
     final colors = [
       Colors.blue,
       Colors.red,
       Colors.green,
       Colors.orange,
       Colors.purple,
       Colors.teal,
       Colors.pink,
       Colors.amber,
     ];
 
     final entries = _categoryTotals.entries.toList();
     return PieChart(
       PieChartData(
         sections: entries.asMap().entries.map((e) {
           final idx = e.key;
           final entry = e.value;
           final percentage =
               _monthTotal > 0 ? (entry.value / _monthTotal * 100) : 0;
           return PieChartSectionData(
             color: colors[idx % colors.length],
             value: entry.value,
             title: '${percentage.toStringAsFixed(1)}%',
             radius: 50,
             titleStyle: const TextStyle(
               fontSize: 11,
               fontWeight: FontWeight.bold,
               color: Colors.white,
             ),
           );
         }).toList(),
         sectionsSpace: 2,
         centerSpaceRadius: 40,
       ),
     );
   }
 
   Widget _buildLegend(ThemeData theme, NumberFormat f) {
     final colors = [
       Colors.blue,
       Colors.red,
       Colors.green,
       Colors.orange,
       Colors.purple,
       Colors.teal,
       Colors.pink,
       Colors.amber,
     ];
 
     final entries = _categoryTotals.entries.toList();
     return Column(
       children: entries.asMap().entries.map((e) {
         final idx = e.key;
         final entry = e.value;
         final percentage =
             _monthTotal > 0 ? (entry.value / _monthTotal * 100) : 0;
         return Padding(
           padding: const EdgeInsets.symmetric(vertical: 4),
           child: Row(
             children: [
               Container(
                 width: 12,
                 height: 12,
                 decoration: BoxDecoration(
                   color: colors[idx % colors.length],
                   shape: BoxShape.circle,
                 ),
               ),
               const SizedBox(width: 8),
               Text(CategoryManager.getIcon(entry.key)),
               const SizedBox(width: 4),
               Expanded(
                 child: Text(
                   entry.key,
                   style: theme.textTheme.bodyMedium,
                 ),
               ),
               Text(
                 '¥ ${f.format(entry.value)}',
                 style: theme.textTheme.bodyMedium?.copyWith(
                   fontWeight: FontWeight.w600,
                 ),
               ),
               const SizedBox(width: 8),
               Text(
                 '${percentage.toStringAsFixed(1)}%',
                 style: theme.textTheme.bodySmall?.copyWith(
                   color: theme.colorScheme.onSurfaceVariant,
                 ),
               ),
             ],
           ),
         );
       }).toList(),
     );
   }
 
   Widget _buildLineChart(ThemeData theme, NumberFormat f) {
     if (_dailySums.isEmpty) return const SizedBox();
 
     final maxY = _dailySums
         .map((e) => (e['total'] as num).toDouble())
         .reduce((a, b) => a > b ? a : b);
 
     final spots = _dailySums.asMap().entries.map((e) {
       return FlSpot(e.key.toDouble(), (e.value['total'] as num).toDouble());
     }).toList();
 
     return LineChart(
       LineChartData(
         minX: 0,
         maxX: (_dailySums.length - 1).toDouble(),
         minY: 0,
         maxY: maxY * 1.2,
         gridData: FlGridData(
           show: true,
           drawVerticalLine: false,
           horizontalInterval: maxY > 0 ? maxY / 4 : 1,
         ),
         titlesData: FlTitlesData(
           leftTitles: AxisTitles(
             sideTitles: SideTitles(
               showTitles: true,
               reservedSize: 40,
               getTitlesWidget: (value, meta) {
                 if (value == 0) return const SizedBox();
                 return Text(
                   '¥${value.toInt()}',
                   style: const TextStyle(fontSize: 10),
                 );
               },
             ),
           ),
           bottomTitles: AxisTitles(
             sideTitles: SideTitles(
               showTitles: true,
               reservedSize: 22,
               interval: _dailySums.length > 15
                   ? (_dailySums.length / 5).ceilToDouble()
                   : 1,
               getTitlesWidget: (value, meta) {
                 final idx = value.toInt();
                 if (idx < 0 || idx >= _dailySums.length) {
                   return const SizedBox();
                 }
                 final day = DateTime.parse(
                         _dailySums[idx]['date'] as String)
                     .day;
                 return Text(
                   '$d日',
                   style: const TextStyle(fontSize: 10),
                 );
               },
             ),
           ),
           topTitles: AxisTitles(
               sideTitles: SideTitles(showTitles: false)),
           rightTitles: AxisTitles(
               sideTitles: SideTitles(showTitles: false)),
         ),
         borderData: FlBorderData(show: false),
         lineBarsData: [
           LineChartBarData(
             spots: spots,
             isCurved: true,
             color: theme.colorScheme.primary,
             barWidth: 2,
             dotData: FlDotData(
               show: _dailySums.length <= 31,
             ),
             belowBarData: BarAreaData(
               show: true,
               color: theme.colorScheme.primary.withOpacity(0.1),
             ),
           ),
         ],
       ),
     );
   }
 }
