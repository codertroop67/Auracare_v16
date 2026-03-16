import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/models/reminder.dart';
import 'package:myapp/providers/reminder_provider.dart';
import 'package:myapp/screens/add_reminder_screen.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:myapp/widgets/date_picker.dart';
import 'package:provider/provider.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  int _selectedIndex = -1;
  DateTime _selectedDate = DateTime.now();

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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
    }
  }

  void _showAddReminderDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0.r),
          ),
          child: Container(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogButton(
                  context,
                  'Medication',
                  Icons.medical_services,
                  () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddReminderScreen(
                          reminderType: ReminderType.medication,
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 16.h),
                _buildDialogButton(
                  context,
                  'Doctor Appointment',
                  Icons.event,
                  () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddReminderScreen(
                          reminderType: ReminderType.appointment,
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 16.h),
                _buildDialogButton(
                  context,
                  'Health Monitoring',
                  Icons.monitor_heart,
                  () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddReminderScreen(
                          reminderType: ReminderType.health_monitoring,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogButton(
      BuildContext context, String title, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 24.sp),
      label: Text(title, style: TextStyle(fontSize: 18.sp)),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, 60.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return Scaffold(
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
                'Reminders',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              DatePicker(onDateSelected: (date) {
                setState(() {
                  _selectedDate = date;
                });
              }),
              Expanded(
                child: Consumer<ReminderProvider>(
                  builder: (context, provider, child) {
                    final reminders = provider.reminders.where((reminder) {
                      if (reminder.isRecurring) {
                        return reminder.startDate.isBefore(_selectedDate) ||
                            reminder.startDate.isAtSameMomentAs(_selectedDate);
                      } else {
                        return reminder.startDate.year == _selectedDate.year &&
                            reminder.startDate.month == _selectedDate.month &&
                            reminder.startDate.day == _selectedDate.day;
                      }
                    }).toList();

                    if (reminders.isEmpty) {
                      return const Center(
                          child: Text('No reminders for this date.'));
                    }
                    return ListView.builder(
                      itemCount: reminders.length,
                      itemBuilder: (context, index) {
                        final reminder = reminders[index];
                        return Card(
                          margin: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 16.w),
                          elevation: 4,
                          child: ListTile(
                            leading: Icon(
                              reminder.type == ReminderType.medication
                                  ? Icons.medical_services
                                  : reminder.type == ReminderType.appointment
                                      ? Icons.event
                                      : Icons.monitor_heart,
                              color: Theme.of(context).primaryColor,
                              size: 32.sp,
                            ),
                            title: Text(
                              reminder.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (reminder.medication != null)
                                  Text(
                                    'Medication: ${reminder.medication}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                if (reminder.description != null)
                                  Text(
                                    'Description: ${reminder.description}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ...reminder.times.map((time) => Text(
                                      'Time: ${time.format(context)}',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    )),
                                if (reminder.type == ReminderType.medication) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Frequency: ${reminder.frequency.toString().split('.').last}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                                if (reminder.isRecurring) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Recurring: Yes',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                Provider.of<ReminderProvider>(context,
                                        listen: false)
                                    .removeReminder(reminder);
                              },
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddReminderDialog,
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: BottomNavBar(
            selectedIndex: _selectedIndex,
            onItemTapped: _onItemTapped,
          ),
        );
      },
    );
  }
}
