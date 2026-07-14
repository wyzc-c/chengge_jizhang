 import 'package:flutter/material.dart';
 import 'package:intl/intl.dart';
 import 'package:share_plus/share_plus.dart';
 import 'package:path_provider/path_provider.dart';
 import 'dart:io';
 import '../utils/database_helper.dart';
 
 class SettingsPage extends StatefulWidget {
   const SettingsPage({super.key});
 
   @override
   State<SettingsPage> createState() => _SettingsPageState();
 }
 
 class _SettingsPageState extends State<SettingsPage> {
   int _totalRecords = 0;
 
   @override
   void initState() {
     super.initState();
     _loadStats();
   }
 
   Future<void> _loadStats() async {
     final expenses = await DatabaseHelper.instance.getAll();
     if (mounted) setState(() => _totalRecords = expenses.length);
   }
 
   Future<void> _exportData() async {
     final expenses = await DatabaseHelper.instance.getAll();
     if (expenses.isEmpty) {
       _showSnackBar('暂无数据可导出');
       return;
     }
 
     final buffer = StringBuffer();
     buffer.writeln('日期,分类,子分类,金额,备注');
     final f = NumberFormat('#,##0.00', 'zh_CN');
     for (final e in expenses) {
       buffer.writeln(
           '${DateFormat('yyyy-MM-dd').format(e.date)},'
           '${e.categoryLevel1},${e.categoryLevel2},'
           '${f.format(e.amount)},${e.note}');
     }
 
     final dir = await getApplicationDocumentsDirectory();
     final file = File('${dir.path}/诚哥记账_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv');
     await file.writeAsString(buffer.toString());
 
     await SharePlus.instance.share(
       ShareParams(
         files: [XFile(file.path)],
         subject: '诚哥记账 - 数据导出',
       ),
     );
 
     _showSnackBar('导出成功！');
   }
 
   Future<void> _clearAllData() async {
     final confirmed = await showDialog<bool>(
       context: context,
       builder: (ctx) => AlertDialog(
         title: const Text('清除所有数据'),
         content: const Text('确定要删除所有记账记录吗？此操作不可恢复！'),
         actions: [
           TextButton(
               onPressed: () => Navigator.pop(ctx, false),
               child: const Text('取消')),
           TextButton(
               onPressed: () => Navigator.pop(ctx, true),
               child: const Text('确定清除',
                   style: TextStyle(color: Colors.red))),
         ],
       ),
     );
     if (confirmed == true) {
       await DatabaseHelper.instance.deleteAll();
       _loadStats();
       _showSnackBar('所有数据已清除');
     }
   }
 
   void _showSnackBar(String message) {
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
         content: Text(message),
         behavior: SnackBarBehavior.floating,
       ),
     );
   }
 
   @override
   Widget build(BuildContext context) {
     final theme = Theme.of(context);
     return Scaffold(
       appBar: AppBar(
         title: const Text('我的'),
       ),
       body: ListView(
         padding: const EdgeInsets.all(16),
         children: [
           // User info card
           Card(
             child: Padding(
               padding: const EdgeInsets.all(20),
               child: Row(
                 children: [
                   CircleAvatar(
                     radius: 30,
                     backgroundColor: theme.colorScheme.primaryContainer,
                     child: Icon(Icons.person,
                         size: 30,
                         color: theme.colorScheme.onPrimaryContainer),
                   ),
                   const SizedBox(width: 16),
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text('诚哥记账',
                           style: theme.textTheme.titleLarge),
                       const SizedBox(height: 4),
                       Text('已记录 $_totalRecords 笔支出',
                           style: theme.textTheme.bodySmall?.copyWith(
                               color: theme.colorScheme.onSurfaceVariant)),
                     ],
                   ),
                 ],
               ),
             ),
           ),
           const SizedBox(height: 16),
 
           // Data Management
           Text('数据管理',
               style: theme.textTheme.titleSmall?.copyWith(
                   color: theme.colorScheme.onSurfaceVariant)),
           const SizedBox(height: 8),
           Card(
             child: Column(
               children: [
                 ListTile(
                   leading: const Icon(Icons.file_download_outlined),
                   title: const Text('导出数据 (CSV)'),
                   subtitle: const Text('导出为Excel可打开的文件'),
                   trailing: const Icon(Icons.chevron_right),
                   onTap: _exportData,
                 ),
                 const Divider(height: 1, indent: 16, endIndent: 16),
                 ListTile(
                   leading: Icon(Icons.delete_outline,
                       color: theme.colorScheme.error),
                   title: Text('清除所有数据',
                       style:
                           TextStyle(color: theme.colorScheme.error)),
                   subtitle: const Text('删除所有记账记录'),
                   trailing: const Icon(Icons.chevron_right),
                   onTap: _clearAllData,
                 ),
               ],
             ),
           ),
           const SizedBox(height: 16),
 
           // App Info
           Text('关于',
               style: theme.textTheme.titleSmall?.copyWith(
                   color: theme.colorScheme.onSurfaceVariant)),
           const SizedBox(height: 8),
           Card(
             child: Column(
               children: [
                 const ListTile(
                   leading: Icon(Icons.info_outline),
                   title: Text('版本'),
                   trailing: Text('v1.0.0'),
                 ),
                 const Divider(height: 1, indent: 16, endIndent: 16),
                 ListTile(
                   leading: const Icon(Icons.code),
                   title: const Text('技术栈'),
                   subtitle: const Text('Flutter 3.24.3 + Dart 3.5.3'),
                   onTap: () {},
                 ),
               ],
            ),
           ),
         ],
       ),
     );
   }
 }
