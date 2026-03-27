import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/memory_game/memory_game_theme_screen.dart';
import 'package:myapp/screens/reminder_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/screens/sos_screen.dart';
import 'package:myapp/text.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1;
  int? _hoveredIndex;

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FAQScreen()),
        );
        break;
      case 1:
        // Do nothing, already on the home screen
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTexts = AppTexts.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 8.0,
        shadowColor: Colors.black.withAlpha(128),
        automaticallyImplyLeading: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.0.r),
            bottomRight: Radius.circular(20.0.r),
          ),
        ),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'assets/images/Aura_logo_home.png',
              height: 70.h,
            ),
            SizedBox(width: 8.w),
            Text(
              appTexts.auraCare,
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22.sp,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/info');
            },
            icon: Image.asset('assets/images/info_icon.png', height: 30.h),
          ),
        ],
      ),
      body: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
        builder: (context, child) {
          return Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30.0.r),
                        topRight: Radius.circular(30.0.r),
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.0.w,
                          vertical: 0.0,
                        ),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: ScreenUtil().screenWidth > 600 ? 3 : 2,
                          crossAxisSpacing: 15.0.w,
                          mainAxisSpacing: 15.0.h,
                          childAspectRatio: ScreenUtil().screenWidth > 600
                              ? 1
                              : 1.1,
                          children: List.generate(6, (index) {
                            final items = [
                              {
                                'image': 'assets/images/Reminder.png',
                                'label': appTexts.reminder,
                                'route': '/reminders',
                                'color': Colors.purple.shade100,
                              },
                              {
                                'image': 'assets/images/AI_Chat.png',
                                'label': appTexts.aiChat,
                                'route': null,
                                'color': Colors.purple.shade100,
                              },
                              {
                                'image': 'assets/images/Health.png',
                                'label': appTexts.healthCare,
                                'route': null,
                                'color': Colors.purple.shade100,
                              },
                              {
                                'image': 'assets/images/Music.png',
                                'label': appTexts.music,
                                'route': null,
                                'color': Colors.purple.shade100,
                              },
                              {
                                'image': 'assets/images/Game.png',
                                'label': appTexts.game,
                                'route': '/memory_game_theme',
                                'color': Colors.purple.shade100,
                              },
                              {
                                'image': 'assets/images/SOS.png',
                                'label': appTexts.emergency,
                                'route': '/sos',
                                'color': Colors.purple.shade100,
                              },
                            ];
                            return _buildGridItem(
                              context,
                              items[index]['image']! as String,
                              items[index]['label']! as String,
                              index,
                              items[index]['color']! as Color,
                              route: items[index]['route'] as String?,
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context,
    String imagePath,
    String label,
    int index,
    Color color, {
    String? route,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final imageHeight = isTablet ? 120.0.h : 90.0.h;
    final fontSize = isTablet ? 18.0.sp : 15.0.sp;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: AnimatedScale(
        scale: _hoveredIndex == index ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: InkWell(
          onTap: () {
            if (route == '/sos') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SOSScreen()),
              );
            } else if (route == '/memory_game_theme') {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MemoryGameThemeScreen()),
              );
            } else if (route == '/reminders') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReminderScreen()),
              );
            } else if (route != null) {
              Navigator.pushNamed(context, route);
            }
          },
          borderRadius: BorderRadius.circular(20.0.r),
          child: Card(
            elevation: 8.0,
            shadowColor: color.withAlpha(128),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0.r),
            ),
            color: color,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  imagePath,
                  height: imageHeight,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 5.0.h),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
