 import 'package:flutter/material.dart';
 import 'package:intl/intl.dart';
 import 'package:flutter/services.dart';
 import '../models/expense.dart';
 import '../utils/database_helper.dart';
 import '../data/categories.dart';
 
 class AddExpensePage extends StatefulWidget {
   const AddExpensePage({super.key});
 
   @override
   State<AddExpensePage> createState() => _AddExpensePageState();
 }
 
 class _AddExpensePageState extends State<AddExpensePage> {
   String _selectedLevel1 = '餐饮美食';
   String _selectedLevel2 = '午餐';
   final _amountController = TextEditingController();
   final _noteController = TextEditingController();
   DateTime _selectedDate = DateTime.now();
   bool _isSaving = false;
 
   @override
   void dispose() {
     _amountController.dispose();
     _noteController.dispose();
     super.dispose();
   }
 
   void _onLevel1Changed(String? value) {
     if (value == null) return;
     setState(() {
       _selectedLevel1 = value;
       _selectedLevel2 = CategoryManager.getLevel2(value).first;
     });
   }
 
   Future<void> _selectDate() async {
     final picked = await showDatePicker(
       context: context,
       initialDate: _selectedDate,
       firstDate: DateTime(2020),
       lastDate: DateTime.now(),
       locale: const Locale('zh', 'CN'),
     );
     if (picked != null) {
       setState(() => _selectedDate = picked);
     }
   }
 
   Future<void> _saveExpense() async {
     final amountText = _amountController.text.trim();
     if (amountText.isEmpty) {
       _showSnackBar('请输入金额');
       return;
     }
 
     final amount = double.tryParse(amountText);
     if (amount == null || amount <= 0) {
       _showSnackBar('请输入有效的金额');
       return;
     }
 
     setState(() => _isSaving = true);
 
     final expense = Expense(
       categoryLevel1: _selectedLevel1,
       categoryLevel2: _selectedLevel2,
       amount: amount,
       date: _selectedDate,
       note: _noteController.text.trim(),
     );
 
     await DatabaseHelper.instance.insert(expense);
 
     if (mounted) {
       setState(() {
         _isSaving = false;
         _amountController.clear();
         _noteController.clear();
         _selectedDate = DateTime.now();
       });
       _showSnackBar('保存成功！');
     }
   }
 
   void _showSnackBar(String message) {
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
         content: Text(message),
         duration: const Duration(seconds: 2),
         behavior: SnackBarBehavior.floating,
       ),
     );
   }
 
   @override
   Widget build(BuildContext context) {
     final theme = Theme.of(context);
     return Scaffold(
       appBar: AppBar(
         title: const Text('记一笔'),
       ),
       body: SingleChildScrollView(
         padding: const EdgeInsets.all(16),
         child: Column(
           crossAxisAlignment: CrossAxisAlignment.stretch,
           children: [
             // Category Selection
             Card(
               child: Padding(
                 padding: const EdgeInsets.all(16),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('选择分类',
                         style: theme.textTheme.titleSmall?.copyWith(
                             color: theme.colorScheme.onSurfaceVariant)),
                     const SizedBox(height: 12),
                     // Level 1 categories
                     SingleChildScrollView(
                       scrollDirection: Axis.horizontal,
                       child: Row(
                         children: CategoryManager.level1List.map((cat) {
                           final isSelected = _selectedLevel1 == cat;
                           return Padding(
                             padding:
                                 const EdgeInsets.only(right: 8),
                             child: FilterChip(
                               label: Text(
                                   '${CategoryManager.getIcon(cat)} $cat'),
                               selected: isSelected,
                               onSelected: (_) =>
                                   _onLevel1Changed(cat),
                             ),
                           );
                         }).toList(),
                       ),
                     ),
                     const SizedBox(height: 12),
                     // Level 2 subcategories
                     Wrap(
                       spacing: 8,
                       runSpacing: 8,
                       children: CategoryManager.getLevel2(_selectedLevel1)
                           .map((sub) {
                         final isSelected = _selectedLevel2 == sub;
                         return ChoiceChip(
                           label: Text(sub),
                           selected: isSelected,
                           onSelected: (_) {
                             setState(() => _selectedLevel2 = sub);
                           },
                         );
                       }).toList(),
                     ),
                   ],
                 ),
               ),
             ),
             const SizedBox(height: 12),
 
             // Amount Input
             Card(
               child: Padding(
                 padding: const EdgeInsets.all(16),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('金额',
                         style: theme.textTheme.titleSmall?.copyWith(
                             color: theme.colorScheme.onSurfaceVariant)),
                     const SizedBox(height: 8),
                     TextField(
                       controller: _amountController,
                       keyboardType:
                           const TextInputType.numberWithOptions(decimal: true),
                       inputFormatters: [
                         FilteringTextInputFormatter.allow(
                             RegExp(r'^\d+\.?\d{0,2}')),
                       ],
                       decoration: InputDecoration(
                         prefixText: '¥ ',
                         hintText: '0.00',
                         border: const UnderlineInputBorder(),
                         fillColor: theme.colorScheme.surfaceContainerHighest,
                         filled: true,
                       ),
                       style: theme.textTheme.headlineMedium?.copyWith(
                         fontWeight: FontWeight.bold,
                       ),
                       autofocus: true,
                     ),
                   ],
                 ),
               ),
             ),
             const SizedBox(height: 12),
 
             // Date Picker
             Card(
               child: ListTile(
                 title: const Text('日期'),
                 trailing: Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     Text(
                       DateFormat('yyyy年M月d日', 'zh_CN')
                           .format(_selectedDate),
                       style: theme.textTheme.bodyLarge,
                     ),
                     const SizedBox(width: 8),
                     const Icon(Icons.calendar_today, size: 18),
                   ],
                 ),
                 onTap: _selectDate,
               ),
             ),
             const SizedBox(height: 12),
 
             // Note Input
             Card(
               child: Padding(
                 padding: const EdgeInsets.all(16),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('备注',
                         style: theme.textTheme.titleSmall?.copyWith(
                             color: theme.colorScheme.onSurfaceVariant)),
                     const SizedBox(height: 8),
                     TextField(
                       controller: _noteController,
                       decoration: InputDecoration(
                         hintText: '可选，记录更多信息...',
                         border: const UnderlineInputBorder(),
                         fillColor: theme.colorScheme.surfaceContainerHighest,
                         filled: true,
                       ),
                       maxLines: 2,
                     ),
                   ],
                 ),
               ),
             ),
             const SizedBox(height: 24),
 
             // Save Button
             FilledButton.icon(
               onPressed: _isSaving ? null : _saveExpense,
               icon: _isSaving
                   ? const SizedBox(
                       width: 20,
                       height: 20,
                       child: CircularProgressIndicator(
                           strokeWidth: 2, color: Colors.white),
                     )
                   : const Icon(Icons.save),
               label: Text(_isSaving ? '保存中...' : '保存记录'),
               style: FilledButton.styleFrom(
                 padding: const EdgeInsets.symmetric(vertical: 16),
                 textStyle: theme.textTheme.titleMedium,
               ),
             ),
           ],
         ),
       ),
     );
   }
 }
