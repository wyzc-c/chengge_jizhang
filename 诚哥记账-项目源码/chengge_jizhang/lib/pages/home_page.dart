 import 'package:flutter/material.dart';
 import 'package:intl/intl.dart';
 import '../models/expense.dart';
 import '../utils/database_helper.dart';
 import '../data/categories.dart';
 
 class HomePage extends StatefulWidget {
   final void Function(String month)? onMonthChanged;
 
   const HomePage({super.key, this.onMonthChanged});
 
   @override
   State<HomePage> createState() => _HomePageState();
 }
 
 class _HomePageState extends State<HomePage> {
   List<Expense> _expenses = [];
   double _monthTotal = 0;
   DateTime _currentDate = DateTime.now();
   bool _isLoading = true;
 
   @override
   void initState() {
     super.initState();
     _loadExpenses();
   }
 
   String get _monthStr => DateFormat('yyyy-MM').format(_currentDate);
 
   Future<void> _loadExpenses() async {
     setState(() => _isLoading = true);
     final db = DatabaseHelper.instance;
     final start = DateTime(_currentDate.year, _currentDate.month, 1);
     final end = DateTime(_currentDate.year, _currentDate.month + 1, 0);
     _expenses = await db.getByDateRange(start, end);
     _monthTotal = await db.getTotalByMonth(
         _currentDate.year, _currentDate.month);
     if (mounted) setState(() => _isLoading = false);
   }
 
   void _previousMonth() {
     setState(() {
       _currentDate = DateTime(_currentDate.year, _currentDate.month - 1, 1);
     });
     _loadExpenses();
     widget.onMonthChanged?.call(_monthStr);
   }
 
   void _nextMonth() {
     final next = DateTime(_currentDate.year, _currentDate.month + 1, 1);
     if (next.isAfter(DateTime.now())) return;
     setState(() {
       _currentDate = next;
     });
     _loadExpenses();
     widget.onMonthChanged?.call(_monthStr);
   }
 
   Future<void> _deleteExpense(int id) async {
     final confirmed = await showDialog<bool>(
       context: context,
       builder: (ctx) => AlertDialog(
         title: const Text('删除记录'),
         content: const Text('确定要删除这条记录吗？'),
         actions: [
           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除', style: TextStyle(color: Colors.red))),
         ],
       ),
     );
     if (confirmed == true) {
       await DatabaseHelper.instance.delete(id);
       _loadExpenses();
     }
   }
 
   @override
   Widget build(BuildContext context) {
     final theme = Theme.of(context);
     return Scaffold(
       appBar: AppBar(
         title: const Text('诚哥记账'),
         actions: [
           IconButton(
             icon: const Icon(Icons.refresh),
             onPressed: _loadExpenses,
             tooltip: '刷新',
           ),
         ],
       ),
       body: _isLoading
           ? const Center(child: CircularProgressIndicator())
           : RefreshIndicator(
               onRefresh: _loadExpenses,
               child: Column(
                 children: [
                   _buildMonthHeader(theme),
                   _buildTotalCard(theme),
                   Expanded(child: _buildExpenseList(theme)),
                 ],
               ),
             ),
     );
   }
 
   Widget _buildMonthHeader(ThemeData theme) {
     final monthNames = [
       '', '1月', '2月', '3月', '4月', '5月', '6月',
       '7月', '8月', '9月', '10月', '11月', '12月'
     ];
     final isCurrentOrFuture =
         _currentDate.year == DateTime.now().year &&
             _currentDate.month >= DateTime.now().month;
     final isCurrentMonth =
         _currentDate.year == DateTime.now().year &&
             _currentDate.month == DateTime.now().month;
     return Container(
       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
       child: Row(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           IconButton(
             icon: const Icon(Icons.chevron_left),
             onPressed: _previousMonth,
           ),
           Text(
             '${_currentDate.year}年 ${monthNames[_currentDate.month]}',
             style: theme.textTheme.titleMedium?.copyWith(
               fontWeight: FontWeight.w600,
             ),
           ),
           IconButton(
             icon: const Icon(Icons.chevron_right),
             onPressed: isCurrentMonth ? null : _nextMonth,
           ),
         ],
       ),
     );
   }
 
   Widget _buildTotalCard(ThemeData theme) {
     final f = NumberFormat('#,##0.00', 'zh_CN');
     return Card(
       child: Padding(
         padding: const EdgeInsets.all(20),
         child: Column(
           children: [
             Text(
               '本月支出',
               style: theme.textTheme.bodyMedium?.copyWith(
                 color: theme.colorScheme.onSurfaceVariant,
               ),
             ),
             const SizedBox(height: 8),
             Text(
               '¥ ${f.format(_monthTotal)}',
               style: theme.textTheme.headlineLarge?.copyWith(
                 fontWeight: FontWeight.bold,
                 color: theme.colorScheme.primary,
               ),
             ),
             const SizedBox(height: 8),
             Text(
               '共 ${_expenses.length} 笔记录',
               style: theme.textTheme.bodySmall?.copyWith(
                 color: theme.colorScheme.onSurfaceVariant,
               ),
             ),
           ],
         ),
       ),
     );
   }
 
   Widget _buildExpenseList(ThemeData theme) {
     if (_expenses.isEmpty) {
       return Center(
         child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           children: [
             Icon(Icons.receipt_long_outlined,
                 size: 64, color: theme.colorScheme.outline),
             const SizedBox(height: 16),
             Text(
               '本月还没有记账哦',
               style: theme.textTheme.bodyLarge?.copyWith(
                 color: theme.colorScheme.onSurfaceVariant,
               ),
             ),
             const SizedBox(height: 8),
             Text(
               '点击下方"记一笔"开始记账吧',
               style: theme.textTheme.bodySmall?.copyWith(
                 color: theme.colorScheme.outline,
               ),
             ),
           ],
         ),
       );
     }
 
     // Group expenses by date
     final grouped = <String, List<Expense>>{};
     for (final e in _expenses) {
       final key = DateFormat('yyyy-MM-dd').format(e.date);
       grouped.putIfAbsent(key, () => []).add(e);
     }
 
     final f = NumberFormat('#,##0.00', 'zh_CN');
     return ListView.builder(
       padding: const EdgeInsets.only(bottom: 16),
       itemCount: grouped.length,
       itemBuilder: (context, index) {
         final dateKey = grouped.keys.elementAt(index);
         final items = grouped[dateKey]!;
         final date = DateTime.parse(dateKey);
         final dayTotal = items.fold<double>(0, (sum, e) => sum + e.amount);
 
         return Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Padding(
               padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Text(
                     DateFormat('M月d日 EEEE', 'zh_CN').format(date),
                     style: theme.textTheme.bodySmall?.copyWith(
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                   Text(
                     '¥ ${f.format(dayTotal)}',
                     style: theme.textTheme.bodySmall?.copyWith(
                       color: theme.colorScheme.onSurfaceVariant,
                     ),
                   ),
                 ],
               ),
             ),
             ...items.map((expense) => Card(
                   margin: const EdgeInsets.symmetric(
                       horizontal: 16, vertical: 3),
                   child: ListTile(
                     leading: CircleAvatar(
                       backgroundColor:
                           theme.colorScheme.primaryContainer,
                       child: Text(
                         CategoryManager.getIcon(expense.categoryLevel1),
                         style: const TextStyle(fontSize: 20),
                       ),
                     ),
                     title: Text(expense.categoryLevel2),
                     subtitle: expense.note.isNotEmpty
                         ? Text(expense.note,
                             maxLines: 1,
                             overflow: TextOverflow.ellipsis)
                         : null,
                     trailing: Text(
                       '¥ ${f.format(expense.amount)}',
                       style: theme.textTheme.titleMedium?.copyWith(
                         fontWeight: FontWeight.w600,
                       ),
                     ),
                     onLongPress: () => _deleteExpense(expense.id!),
                   ),
                 )),
           ],
         );
       },
     );
   }
 }
