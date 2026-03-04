import 'package:cat_tinder/presentation/breed/breed_list_page.dart';
import 'package:cat_tinder/presentation/favorites/favorites_page.dart';
import 'package:cat_tinder/presentation/swipe/swipe_page.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 1;
  final List<Widget> _screens = [
    const BreedListPage(),
    const SwipePage(),
    const FavoritesPage(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        backgroundColor: Colors.white,
        indicatorColor: Colors.deepOrange.shade100,
        elevation: 3,
        height: 65,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search, color: Colors.deepOrange),
            label: 'Breeds',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_fire_department_outlined),
            selectedIcon: Icon(
              Icons.local_fire_department,
              color: Colors.deepOrange,
            ),
            label: 'Swipe',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite, color: Colors.red),
            label: 'Liked',
          ),
        ],
      ),
    );
  }
}
