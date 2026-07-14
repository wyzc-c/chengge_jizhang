 import 'package:flutter/material.dart';
 import 'package:intl/intl.dart';
 import 'pages/home_page.dart';
 import 'pages/add_expense_page.dart';
 import 'pages/statistics_page.dart';
 import 'pages/settings_page.dart';
 
 void main() {
   WidgetsFlutterBinding.ensureInitialized();
   runApp(const ChenggeApp());
 }
 
 class ChenggeApp extends StatelessWidget {
   const ChenggeApp({super.key});
 
   @override
   Widget build(BuildContext context) {
     return MaterialApp(
       title: '诚哥记账',
       debugShowCheckedModeBanner: false,
       theme: ThemeData(
         colorSchemeSeed: const Color(0xFF4CAF50),
         useMaterial3: true,
         brightness: Brightness.light,
         appBarTheme: const AppBarTheme(
           centerTitle: true,
           elevation: 0,
         ),
         cardTheme: const CardThemeData(
           elevation: 1,
           margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
         ),
       ),
       home: const MainScreen(),
     );
   }
 }
 
 class MainScreen extends StatefulWidget {
   const MainScreen({super.key});
 
   @override
   State<MainScreen> createState() => _MainScreenState();
 }
 
 class _MainScreenState extends State<MainScreen> {
   int _currentIndex = 0;
   String _currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
 
   final List<Widget> _pages = [];
 
   @override
   void initState() {
     super.initState();
     _pages.addAll([
       HomePage(
         key: const ValueKey('home'),
         onMonthChanged: _onMonthChanged,
       ),
       const AddExpensePage(),
       StatisticsPage(
         key: ValueKey(_currentMonth),
         month: _currentMonth,
       ),
       const SettingsPage(),
     ]);
   }
 
   void _onMonthChanged(String month) {
     setState(() {
       _currentMonth = month;
       _pages[2] = StatisticsPage(
         key: ValueKey(month),
         month: month,
       );
     });
   }
 
   @override
   Widget build(BuildContext context) {
     return Scaffold(
       body: IndexedStack(
         index: _currentIndex,
         children: _pages,
       ),
       bottomNavigationBar: NavigationBar(
         selectedIndex: _currentIndex,
         onDestinationSelected: (index) {
           setState(() {
             _currentIndex = index;
           });
         },
         destinations: const [
           NavigationDestination(
             icon: Icon(Icons.receipt_long_outlined),
             selectedIcon: Icon(Icons.receipt_long),
             label: '账单',
           ),
           NavigationDestination(
             icon: Icon(Icons.add_circle_outline),
             selectedIcon: Icon(Icons.add_circle),
             label: '记一笔',
           ),
           NavigationDestination(
             icon: Icon(Icons.bar_chart_outlined),
             selectedIcon: Icon(Icons.bar_chart),
             label: '统计',
           ),
           NavigationDestination(
             icon: Icon(Icons.settings_outlined),
             selectedIcon: Icon(Icons.settings),
             label: '我的',
           ),
         ],
       ),
     );
   }
 }
