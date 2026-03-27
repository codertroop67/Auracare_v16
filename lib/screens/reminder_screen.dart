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

class _TimedReminder {
  final Reminder reminder;
  final TimeOfDay time;

  _TimedReminder(this.reminder, this.time);
}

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
                  'To Come Again',
                  Icons.update,
                  () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddReminderScreen(
                          reminderType: ReminderType.toComeAgain,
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

  bool _isReminderScheduledForDate(Reminder reminder, DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);

    if (reminder.type == ReminderType.appointment) {
      if (reminder.appointmentDate == null) return false;
      final appointmentDate = DateTime(reminder.appointmentDate!.year, reminder.appointmentDate!.month, reminder.appointmentDate!.day);
      return checkDate.isAtSameMomentAs(appointmentDate);
    }

    final startDate = DateTime(reminder.startDate.year, reminder.startDate.month, reminder.startDate.day);

    if (checkDate.isBefore(startDate)) {
      return false;
    }

    return checkDate.isAtSameMomentAs(startDate);
  }

  void _showReminderDetailsDialog(Reminder reminder, TimeOfDay time) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(reminder.title),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                if (reminder.medication != null)
                  Text('Medication: ${reminder.medication}'),
                if (reminder.description != null)
                  Text('Description: ${reminder.description}'),
                Text('Time: ${time.format(context)}'),
                if(reminder.frequency != null)
                  Text('Frequency: ${reminder.frequency.toString().split('.').last}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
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
                    final reminders = provider.reminders
                        .where((r) => _isReminderScheduledForDate(r, _selectedDate))
                        .toList();

                    final timedReminders = <_TimedReminder>[];
                    for (final reminder in reminders) {
                      for (final time in reminder.times) {
                        timedReminders.add(_TimedReminder(reminder, time));
                      }
                    }

                    timedReminders.sort((a, b) {
                      final aTime = a.time.hour * 60 + a.time.minute;
                      final bTime = b.time.hour * 60 + b.time.minute;
                      return aTime.compareTo(bTime);
                    });

                    if (timedReminders.isEmpty) {
                      return const Center(
                          child: Text('No reminders for this date.'));
                    }
                    return ListView.builder(
                      itemCount: timedReminders.length,
                      itemBuilder: (context, index) {
                        final timedReminder = timedReminders[index];
                        final reminder = timedReminder.reminder;
                        final time = timedReminder.time;
                        return Card(
                          margin: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 16.w),
                          elevation: 4,
                          child: ListTile(
                            onTap: () => _showReminderDetailsDialog(reminder, time),
                            leading: Icon(
                              reminder.type == ReminderType.medication
                                  ? Icons.medical_services
                                  : reminder.type == ReminderType.appointment
                                      ? Icons.event
                                      : Icons.update,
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
                                Text(
                                  'Time: ${time.format(context)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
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
