import 'package:flutter/material.dart';
import 'pages/optimized_catalog_page.dart';
import 'pages/unoptimized_catalog_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Performance & Optimization',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const PerformanceHomePage(),
    );
  }
}

class PerformanceHomePage extends StatefulWidget {
  const PerformanceHomePage({super.key});

  @override
  State<PerformanceHomePage> createState() => _PerformanceHomePageState();
}

class _PerformanceHomePageState extends State<PerformanceHomePage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    UnoptimizedCatalogPage(),
    OptimizedCatalogPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? 'Sebelum Optimasi (Heavy)'
              : 'Sesudah Optimasi (Optimal)',
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.speed_outlined),
            label: 'Sebelum Optimasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.rocket_launch_outlined),
            label: 'Sesudah Optimasi',
          ),
        ],
      ),
    );
  }
}