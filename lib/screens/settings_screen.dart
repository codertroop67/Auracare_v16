import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:myapp/classes.dart';
import 'package:myapp/locale_provider.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/settings_provider.dart';
import 'package:myapp/text.dart';
import 'package:myapp/theme_provider.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedIndex = 2;
  Locale? _selectedLocale;
  final _nameController = TextEditingController();
  String _phoneNumber = '';

  @override
  void initState() {
    super.initState();
    _selectedLocale = Provider.of<LocaleProvider>(context, listen: false).locale;
  }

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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 2:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appTexts = AppTexts.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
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
        title: Center(
          child: Text(
            appTexts.settings,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return ListView(
            padding: EdgeInsets.all(16.0.w),
            children: [
              _buildSectionHeader(context, appTexts.selectMode),
              _buildDarkModeTile(context, themeProvider, appTexts),
              Divider(height: 30.h),
              _buildSectionHeader(context, appTexts.language),
              _buildLanguageSelection(context),
              Divider(height: 30.h),
              _buildSectionHeader(context, appTexts.emergencyCountdown),
              _buildCountdownSlider(context),
              Divider(height: 30.h),
              _buildSectionHeader(context, appTexts.emergencyContacts),
              _buildEmergencyContacts(context),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.0.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF4A148C),
        ),
      ),
    );
  }

  Widget _buildDarkModeTile(
      BuildContext context, ThemeProvider themeProvider, AppTexts appTexts) {
    bool isDarkMode = themeProvider.themeMode == ThemeMode.dark;

    return SwitchListTile(
      title: Text(
        appTexts.darkMode,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
      ),
      secondary: Icon(Icons.dark_mode, color: Colors.grey[600]),
      value: isDarkMode,
      onChanged: (value) {
        themeProvider.toggleTheme(value);
      },
      activeThumbColor: const Color(0xFF6A007A),
    );
  }

  Widget _buildLanguageSelection(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    return Column(
      children: Language.languageList().map((language) {
        return RadioListTile<Locale>(
          title: Row(
            children: [
              Image.asset(language.flag, width: 30.w, height: 30.h),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  language.name,
                  style: TextStyle(
                      fontSize: 16.sp, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          value: language.locale,
          groupValue: _selectedLocale,
          onChanged: (Locale? value) {
            if (value != null && value != _selectedLocale) {
              setState(() {
                _selectedLocale = value;
              });
              localeProvider.setLocale(value);
            }
          },
          activeColor: const Color(0xFF6A007A),
        );
      }).toList(),
    );
  }

  Widget _buildCountdownSlider(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final appTexts = AppTexts.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Text(
            '${appTexts.countdown}: ${settingsProvider.countdownDuration.toInt()} ${appTexts.seconds}',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
          ),
        ),
        Slider(
          value: settingsProvider.countdownDuration,
          min: 5,
          max: 30,
          divisions: 5,
          label: settingsProvider.countdownDuration.toInt().toString(),
          onChanged: (double value) {
            settingsProvider.updateCountdownDuration(value);
          },
          activeColor: const Color(0xFF6A007A),
          inactiveColor: Colors.purple[100],
        ),
      ],
    );
  }

  Widget _buildEmergencyContacts(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final appTexts = AppTexts.of(context);

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: settingsProvider.contacts.length,
          itemBuilder: (context, index) {
            final contact = settingsProvider.contacts[index];
            return ListTile(
              title: Text(contact.name),
              subtitle: Text(contact.phone),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  settingsProvider.removeContact(contact);
                },
              ),
            );
          },
        ),
        ListTile(
          title: Text(appTexts.addNewContact),
          trailing: ElevatedButton.icon(
            onPressed: () => _showAddContactDialog(context, settingsProvider),
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(appTexts.add, style: const TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8E44AD),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddContactDialog(
      BuildContext context, SettingsProvider settingsProvider) {
    _nameController.clear();
    _phoneNumber = '';
    final appTexts = AppTexts.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          title: Text(appTexts.addContact),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: appTexts.name,
                      hintText: appTexts.enterName,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.0.r)),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  IntlPhoneField(
                    decoration: InputDecoration(
                      labelText: appTexts.phoneNumber,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.0.r)),
                      ),
                    ),
                    initialCountryCode: 'US',
                    onChanged: (phone) {
                      setState(() {
                        _phoneNumber = phone.completeNumber;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              child: Text(appTexts.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              onPressed: () {
                final name = _nameController.text;
                if (name.isNotEmpty && _phoneNumber.isNotEmpty) {
                  final newContact = EmergencyContact(name: name, phone: _phoneNumber);
                  settingsProvider.addContact(newContact);
                  Navigator.of(context).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A007A),
                foregroundColor: Colors.white,
              ),
              child: Text(appTexts.save),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
