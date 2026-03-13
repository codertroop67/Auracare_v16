
import 'package:flutter/material.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:myapp/widgets/memory_game_dialog.dart';

class MemoryGameThemeScreen extends StatefulWidget {
  const MemoryGameThemeScreen({super.key});

  @override
  _MemoryGameThemeScreenState createState() => _MemoryGameThemeScreenState();
}

class _MemoryGameThemeScreenState extends State<MemoryGameThemeScreen> {
  int _selectedThemeIndex = 0;
  int _bottomNavIndex = 1; // Home is selected

  final List<Map<String, dynamic>> _themes = [
    {'name': 'Animals', 'icon': Icons.pets, 'cards': ['🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼']},
    {'name': 'Fruits', 'icon': Icons.apple, 'cards': ['🍎', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓', '🍒']},
    {'name': 'Vehicles', 'icon': Icons.directions_car, 'cards': ['🚗', '🚕', '🚙', '🚌', '🚎', '🏎️', '🚓', '🚑']},
    {'name': 'Numbers', 'icon': Icons.format_list_numbered, 'cards': ['1', '2', '3', '4', '5', '6', '7', '8']},
    {'name': 'Shapes', 'icon': Icons.category, 'cards': ['🔴', '🔵', '🟢', '🟡', '🟣', '🟠', '🔺', '⭐']},
    {'name': 'Colors', 'icon': Icons.color_lens, 'cards': ['🟥', '🟦', '🟩', '🟨', '🟪', '🟧', '⚫', '⚪']},
    {'name': 'Food', 'icon': Icons.fastfood, 'cards': ['🍔', '🍕', '🍟', '🌭', '🍿', '🥓', '🥚', '🥐']},
    {'name': 'Sports', 'icon': Icons.sports_soccer, 'cards': ['⚽', '🏀', '🏈', '⚾', '🥎', '🎾', '🏐', '🏉']},
    {'name': 'Weather', 'icon': Icons.wb_sunny, 'cards': ['☀️', '☁️', '🌧️', '⛈️', '❄️', '🌬️', '🌈', '🌪️']},
  ];

  void _onThemeSelected(int index) {
    setState(() {
      _selectedThemeIndex = index;
    });
  }

  void _onItemTapped(int index) {
    if (_bottomNavIndex == index) return;

    setState(() {
      _bottomNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FAQScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
    }
  }

  void _startGame() {
    final selectedTheme = _themes[_selectedThemeIndex];
    showDialog(
      context: context,
      builder: (context) => MemoryGameDialog(theme: selectedTheme),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        title: const Text(
          'Memory Game',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Colors.white,
        elevation: 8.0,
        shadowColor: Colors.black.withAlpha(128),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.0),
            bottomRight: Radius.circular(20.0),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Text(
                'Choose a Theme',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GridView.builder(
                  itemCount: _themes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final theme = _themes[index];
                    final isSelected = index == _selectedThemeIndex;

                    return GestureDetector(
                      onTap: () => _onThemeSelected(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFE1BEE7)
                              : Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(
                                  color: const Color.fromARGB(255, 74, 20, 140), width: 2)
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              theme['icon'],
                              size: 40,
                              color: isSelected
                                  ? const Color.fromARGB(255, 74, 20, 140)
                                  : const Color.fromARGB(255, 0, 0, 0),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              theme['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? const Color.fromARGB(255, 74, 20, 140)
                                    : const Color.fromARGB(255, 0, 0, 0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            _buildStartButton(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _bottomNavIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildStartButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: GestureDetector(
        onTap: _startGame,
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [Color(0xFF8E24AA), Color(0xFF42A5F5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'START',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
