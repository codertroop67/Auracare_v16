import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/text.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:myapp/widgets/memory_game_dialog.dart';
import 'package:showcaseview/showcaseview.dart';

class MemoryGameThemeScreen extends StatefulWidget {
  const MemoryGameThemeScreen({super.key});

  @override
  _MemoryGameThemeScreenState createState() => _MemoryGameThemeScreenState();
}

class _MemoryGameThemeScreenState extends State<MemoryGameThemeScreen> {
  int _selectedThemeIndex = 0;
  int _bottomNavIndex = -1; // No item is selected

  final GlobalKey _themeGridKey = GlobalKey();
  final GlobalKey _startButtonKey = GlobalKey();

  bool _isTutorialRunning = false;

  List<Map<String, dynamic>> _getThemes(BuildContext context) {
    final appTexts = AppTexts.of(context);
    return [
      {'name': appTexts.animals, 'icon': Icons.pets, 'cards': ['🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼']},
      {'name': appTexts.fruits, 'icon': Icons.apple, 'cards': ['🍎', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓', '🍒']},
      {'name': appTexts.vehicles, 'icon': Icons.directions_car, 'cards': ['🚗', '🚕', '🚙', '🚌', '🚎', '🏎️', '🚓', '🚑']},
      {'name': appTexts.numbers, 'icon': Icons.format_list_numbered, 'cards': ['1', '2', '3', '4', '5', '6', '7', '8']},
      {'name': appTexts.shapes, 'icon': Icons.category, 'cards': ['🔴', '🔵', '🟢', '🟡', '🟣', '🟠', '🔺', '⭐']},
      {'name': appTexts.colors, 'icon': Icons.color_lens, 'cards': ['🟥', '🟦', '🟩', '🟨', '🟪', '🟧', '⚫', '⚪']},
      {'name': appTexts.food, 'icon': Icons.fastfood, 'cards': ['🍔', '🍕', '🍟', '🌭', '🍿', '🥓', '🥚', '🥐']},
      {'name': appTexts.sports, 'icon': Icons.sports_soccer, 'cards': ['⚽', '🏀', '🏈', '⚾', '🥎', '🎾', '🏐', '🏉']},
      {'name': appTexts.weather, 'icon': Icons.wb_sunny, 'cards': ['☀️', '☁️', '🌧️', '⛈️', '❄️', '🌬️', '🌈', '🌪️']},
    ];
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

  void _startGame({bool showTutorial = false}) {
    final themes = _getThemes(context);
    final selectedTheme = themes[_selectedThemeIndex];
    showDialog(
      context: context,
      builder: (context) => MemoryGameDialog(
        theme: selectedTheme,
        showTutorialOnLoad: showTutorial,
      ),
    ).then((_) {
      // When dialog is closed, reset tutorial state
      if (_isTutorialRunning) {
        setState(() {
          _isTutorialRunning = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      onFinish: () {
        if (_isTutorialRunning) {
          _startGame(showTutorial: true);
        }
      },
      builder: Builder(builder: (context) {
        final appTexts = AppTexts.of(context);
        final themes = _getThemes(context);
        return Scaffold(
          backgroundColor: const Color(0xFFF3E5F5),
          appBar: AppBar(
            title: Text(
              appTexts.memoryGame,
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
              Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.help_outline, color: Colors.white, size: 30),
                  tooltip: appTexts.showTutorial,
                  onPressed: () {
                    setState(() {
                      _isTutorialRunning = true;
                    });
                    ShowCaseWidget.of(ctx).startShowCase([
                      _themeGridKey,
                      _startButtonKey,
                    ]);
                  },
                ),
              ),
            ],
          ),
          body: ScreenUtilInit(
              designSize: const Size(360, 690),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (BuildContext context, Widget? child) {
                return SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.0.h),
                        child: Text(
                          appTexts.chooseTheme,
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
                          description: appTexts.selectThemeDescription,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                            child: GridView.builder(
                              itemCount: themes.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 16.w,
                                mainAxisSpacing: 16.h,
                                childAspectRatio: 1.0,
                              ),
                              itemBuilder: (context, index) {
                                final theme = themes[index];
                                final isSelected = index == _selectedThemeIndex;

                                return GestureDetector(
                                  onTap: () => _onThemeSelected(index),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFFE1BEE7)
                                          : Colors.white.withAlpha(70),
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: isSelected
                                          ? Border.all(
                                              color: const Color.fromARGB(
                                                  255, 74, 20, 140),
                                              width: 2.w)
                                          : null,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(50),
                                          blurRadius: 10.r,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          theme['icon'],
                                          size: 40.sp,
                                          color: isSelected
                                              ? const Color.fromARGB(
                                                  255, 74, 20, 140)
                                              : const Color.fromARGB(
                                                  255, 0, 0, 0),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          theme['name'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? const Color.fromARGB(
                                                    255, 74, 20, 140)
                                                : const Color.fromARGB(
                                                    255, 0, 0, 0),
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
                        description: appTexts.startGameDescription,
                        child: _buildStartButton(),
                      ),
                    ],
                  ),
                );
              }),
          bottomNavigationBar: BottomNavBar(
            selectedIndex: _bottomNavIndex,
            onItemTapped: _onItemTapped,
          ),
        );
      }),
    );
  }

  Widget _buildStartButton() {
    final appTexts = AppTexts.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
      child: GestureDetector(
        onTap: () => _startGame(),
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
                color: Colors.black.withAlpha(20),
                blurRadius: 10.r,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              appTexts.start.toUpperCase(),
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
