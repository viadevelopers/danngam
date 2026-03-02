import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('단감'),
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () => context.push('/profile')),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          Center(child: Text('홈\n(매칭 기능 준비중)', textAlign: TextAlign.center)),
          Center(child: Text('내 농지', textAlign: TextAlign.center)),
          Center(child: Text('내 장비', textAlign: TextAlign.center)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          setState(() => _currentIndex = i);
          if (i == 1) context.push('/farmlands');
          if (i == 2) context.push('/equipment-list');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: '홈'),
          NavigationDestination(icon: Icon(Icons.grass), label: '농지'),
          NavigationDestination(icon: Icon(Icons.agriculture), label: '장비'),
        ],
      ),
    );
  }
}
