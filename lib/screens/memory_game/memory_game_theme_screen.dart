import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:myapp/widgets/memory_game_dialog.dart';
import 'package:myapp/widgets/tutorial_button.dart';
import 'package:showcaseview/showcaseview.dart';

class MemoryGameThemeScreen extends StatefulWidget {
  const MemoryGameThemeScreen({super.key});

  @override
  _MemoryGameThemeScreenState createState() => _MemoryGameThemeScreenState();
}

class _MemoryGameThemeScreenState extends State<MemoryGameThemeScreen> {
  int _selectedThemeIndex = 0;
  int _bottomNavIndex = 1; // Home is selected

  final GlobalKey _themeGridKey = GlobalKey();
  final GlobalKey _startButtonKey = GlobalKey();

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowCaseWidget.of(context).startShowCase([
        _themeGridKey,
        _startButtonKey,
      ]);
    });
  }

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
      builder: (context) => MemoryGameDialog(theme: selectedTheme, showcaseKeys: const [],),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (context) => Scaffold(
        backgroundColor: const Color(0xFFF3E5F5),
        appBar: AppBar(
          title: Text(
            'Memory Game',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22.sp,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          foregroundColor: Colors.white,
          elevation: 8.0,
          shadowColor: Colors.black.withAlpha(128),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20.0.r),
              bottomRight: Radius.circular(20.0.r),
            ),
          ),
          actions: [
            TutorialButton(
              context: context,
              showcaseKeys: [
                _themeGridKey,
                _startButtonKey,
              ],
            ),
          ],
        ),
        body: ScreenUtilInit(
            designSize: const Size(360, 690),
            minTextAdapt: true,
            splitScreenMode: true,
          builder: (context, child) {
            return SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0.h),
                    child: Text(
                      'Choose a Theme',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Showcase(
                      key: _themeGridKey,
                      description: 'Select a theme for the memory game from this grid.',
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                        child: GridView.builder(
                          itemCount: _themes.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 16.w,
                            mainAxisSpacing: 16.h,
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
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: isSelected
                                      ? Border.all(
                                          color: const Color.fromARGB(255, 74, 20, 140), width: 2.w)
                                      : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10.r,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      theme['icon'],
                                      size: 40.sp,
                                      color: isSelected
                                          ? const Color.fromARGB(255, 74, 20, 140)
                                          : const Color.fromARGB(255, 0, 0, 0),
                                    ),
                                    SizedBox(height: 8.h),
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
                  ),
                  Showcase(
                    key: _startButtonKey,
                    description: 'Once you have selected a theme, tap here to start the game.',
                    child: _buildStartButton(),
                  ),
                ],
              ),
            );
          }
        ),
        bottomNavigationBar: BottomNavBar(
          selectedIndex: _bottomNavIndex,
          onItemTapped: _onItemTapped,
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
      child: GestureDetector(
        onTap: _startGame,
        child: Container(
          width: double.infinity,
          height: 60.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
            gradient: const LinearGradient(
              colors: [Color(0xFF8E24AA), Color(0xFF42A5F5)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'START',
              style: TextStyle(
                fontSize: 20.sp,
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
