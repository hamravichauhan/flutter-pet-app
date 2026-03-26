import 'package:flutter/material.dart';
import '../features/pets/feed_page.dart';

class RootNav extends StatefulWidget {
  const RootNav({super.key});

  @override
  State<RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<RootNav> {
  // Since you are removing Add, My Posts, and Profile from the bottom bar,
  // we transition to a single-page focus or a 2-tab system (e.g., Feed & Favorites).
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    FeedPage(),
    // You could add a 'FavoritesPage()' here later!
  ];

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF121212); // Matching your dark theme

    return Scaffold(
      backgroundColor: bgColor,
      // Using a simple body since we are focusing on the Feed
      body: _pages[_currentIndex],

      // If you truly want NO bottom bar because those features moved to the AppBar:
      // You can simply return the FeedPage() directly.
      // But if you want a sleek "Home" indicator, use this:
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.pets, "Explore", 0),
                _buildNavItem(Icons.favorite_border, "Saved", 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF6C63FF) : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF6C63FF) : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
