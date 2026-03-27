import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/classes.dart';
import 'package:myapp/history_provider.dart';
import 'package:myapp/locale_provider.dart';
import 'package:myapp/providers/reminder_provider.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/info_screen.dart';
import 'package:myapp/screens/memory_game/memory_game_theme_screen.dart';
import 'package:myapp/screens/reminder_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/screens/splash_screen.dart';
import 'package:myapp/settings_provider.dart';
import 'package:myapp/text.dart';
import 'package:myapp/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => SettingsProvider()),
        ChangeNotifierProvider(create: (context) => HistoryProvider()),
        ChangeNotifierProvider(create: (context) => ReminderProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (BuildContext context, Widget? child) {
            return MaterialApp(
              locale: localeProvider.locale,
              supportedLocales: Language.allLocales,
              localizationsDelegates: const [
                AppTexts.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              localeResolutionCallback: (locale, supportedLocales) {
                for (var supportedLocale in supportedLocales) {
                  if (supportedLocale.languageCode == locale?.languageCode &&
                      supportedLocale.countryCode == locale?.countryCode) {
                    return supportedLocale;
                  }
                }
                return supportedLocales.first;
              },
              navigatorKey: navigatorKey,
              title: 'AuraCare',
              themeMode: themeProvider.themeMode,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color.fromARGB(255, 121, 26, 139),
                  brightness: Brightness.light,
                ),
                visualDensity: VisualDensity.adaptivePlatformDensity,
                scaffoldBackgroundColor: const Color(0xFFF3E5F5),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Color.fromARGB(255, 121, 26, 139),
                ),
                bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                  backgroundColor: Color.fromARGB(255, 121, 26, 139),
                ),
                fontFamily: 'Roboto',
                textTheme: const TextTheme(
                  bodyLarge: TextStyle(color: Colors.black),
                  bodyMedium: TextStyle(color: Colors.black),
                  titleMedium: TextStyle(color: Colors.black),
                ),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color.fromARGB(255, 121, 26, 139),
                  brightness: Brightness.dark,
                ),
                visualDensity: VisualDensity.adaptivePlatformDensity,
                scaffoldBackgroundColor: Colors.grey[900],
                appBarTheme: AppBarTheme(backgroundColor: Colors.grey[800]),
                bottomNavigationBarTheme: BottomNavigationBarThemeData(
                  backgroundColor: Colors.grey[800],
                ),
                fontFamily: 'Roboto',
                textTheme: const TextTheme(
                  bodyLarge: TextStyle(color: Colors.white),
                  bodyMedium: TextStyle(color: Colors.white),
                  titleMedium: TextStyle(color: Colors.white),
                ),
              ),
              builder: (BuildContext context, Widget? widget) {
                return ShowCaseWidget(
                  builder: Builder(builder: (context) => widget!),
                );
              },
              initialRoute: '/',
              routes: {
                '/': (context) => const SplashScreen(),
                '/home': (context) => const HomeScreen(),
                '/faq': (context) => const FAQScreen(),
                '/settings': (context) => const SettingsScreen(),
                '/reminders': (context) => const ReminderScreen(),
                '/memory_game_theme': (context) =>
                    const MemoryGameThemeScreen(),
                '/info': (context) => const InfoScreen(),
              },
            );
          },
        );
      },
    );
  }
}
