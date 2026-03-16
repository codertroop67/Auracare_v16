import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myapp/models/medication.dart';
import 'package:myapp/models/reminder.dart';
import 'package:myapp/providers/reminder_provider.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class AddReminderScreen extends StatefulWidget {
  final ReminderType reminderType;
  const AddReminderScreen({super.key, required this.reminderType});

  @override
  _AddReminderScreenState createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String? _description;
  DateTime _startDate = DateTime.now();
  List<TimeOfDay> _selectedTimes = [TimeOfDay.now()];
  late ReminderType _selectedType;
  Medication? _selectedMedication;
  MedicationFrequency _selectedFrequency = MedicationFrequency.once;
  bool _isRecurring = false;
  int _selectedIndex = -1;
  String? _doctorName;
  DateTime? _appointmentDate;
  TimeOfDay? _appointmentTime;
  String? _clinicOrHospitalName;
  String? _location;
  final List<Map<String, dynamic>> _reminderAlerts = [];
  HealthCheckType? _healthCheckType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.reminderType;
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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectAppointmentDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _appointmentDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _appointmentDate) {
      setState(() {
        _appointmentDate = picked;
      });
    }
  }

  Future<void> _selectAppointmentTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _appointmentTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _appointmentTime) {
      setState(() {
        _appointmentTime = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context, int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTimes[index],
    );
    if (picked != null && picked != _selectedTimes[index]) {
      setState(() {
        _selectedTimes[index] = picked;
      });
    }
  }

  void _updateTimes(MedicationFrequency frequency) {
    setState(() {
      _selectedFrequency = frequency;
      int count = 1;
      if (frequency == MedicationFrequency.twice) {
        count = 2;
      } else if (frequency == MedicationFrequency.thrice) {
        count = 3;
      }
      _selectedTimes = List.generate(count, (index) => TimeOfDay.now());
    });
  }

  String _getFrequencyText(MedicationFrequency frequency) {
    switch (frequency) {
      case MedicationFrequency.once:
        return 'Once a day';
      case MedicationFrequency.twice:
        return 'Twice a day';
      case MedicationFrequency.thrice:
        return 'Thrice a day';
    }
  }

  void _addReminderAlert() {
    setState(() {
      _reminderAlerts.add({'value': null, 'unit': 'days'});
    });
  }

  void _removeReminderAlert(int index) {
    setState(() {
      _reminderAlerts.removeAt(index);
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final reminderAlerts = _reminderAlerts.map((alert) {
        return '${alert['value']} ${alert['unit']} before';
      }).toList();
      final newReminder = Reminder(
        title: _selectedType == ReminderType.medication
            ? _selectedMedication!.name
            : _selectedType == ReminderType.appointment
                ? _doctorName!
                : _selectedType == ReminderType.health_monitoring
                    ? _healthCheckType.toString().split('.').last.replaceAll('_', ' ')
                    : _title,
        description: _description,
        startDate: _startDate,
        times: _selectedTimes,
        type: _selectedType,
        medication: _selectedMedication?.name,
        frequency:
            _selectedType == ReminderType.medication ? _selectedFrequency : null,
        isRecurring: _isRecurring,
        doctorName: _doctorName,
        appointmentDate: _appointmentDate,
        appointmentTime: _appointmentTime,
        clinicOrHospitalName: _clinicOrHospitalName,
        location: _location,
        reminderAlerts: reminderAlerts,
        healthCheckType: _healthCheckType,
      );
      Provider.of<ReminderProvider>(context, listen: false)
          .addReminder(newReminder);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      minimumSize: Size(150.w, 50.h),
      textStyle: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
    );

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
                'Add Reminder',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.all(16.w),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Reminder Type',
                        style: Theme.of(context).textTheme.titleLarge),
                    SizedBox(height: 10.h),
                    DropdownButtonFormField<ReminderType>(
                      value: _selectedType,
                      items: ReminderType.values.map((type) {
                        return DropdownMenuItem<ReminderType>(
                          value: type,
                          child: Text(
                              type.toString().split('.').last.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value!;
                        });
                      },
                      decoration:
                          const InputDecoration(border: OutlineInputBorder()),
                    ),
                    SizedBox(height: 20.h),
                    if (_selectedType == ReminderType.medication)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Medication',
                              style: Theme.of(context).textTheme.titleLarge),
                          SizedBox(height: 10.h),
                          DropdownButtonFormField<Medication>(
                            value: _selectedMedication,
                            hint: const Text('Select Medication'),
                            items: medications.map((med) {
                              return DropdownMenuItem<Medication>(
                                value: med,
                                child: Text(med.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedMedication = value!;
                              });
                            },
                            decoration: const InputDecoration(
                                border: OutlineInputBorder()),
                          ),
                          SizedBox(height: 20.h),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Description (Optional)',
                                border: OutlineInputBorder()),
                            onSaved: (value) {
                              _description = value;
                            },
                          ),
                          SizedBox(height: 20.h),
                          InkWell(
                            onTap: () => _selectDate(context),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                              ),
                              child:
                                  Text('${_startDate.toLocal()}'.split(' ')[0]),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Text('Frequency',
                              style: Theme.of(context).textTheme.titleLarge),
                          SizedBox(height: 10.h),
                          DropdownButtonFormField<MedicationFrequency>(
                            value: _selectedFrequency,
                            items: MedicationFrequency.values.map((frequency) {
                              return DropdownMenuItem<MedicationFrequency>(
                                value: frequency,
                                child: Text(_getFrequencyText(frequency)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) _updateTimes(value);
                            },
                            decoration: const InputDecoration(
                                border: OutlineInputBorder()),
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            children: List.generate(_selectedTimes.length, (index) {
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      left: index == 0 ? 0 : 8.w),
                                  child: InkWell(
                                    onTap: () => _selectTime(context, index),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Time ${index + 1}',
                                        border: const OutlineInputBorder(),
                                      ),
                                      child: Text(_selectedTimes[index]
                                          .format(context)),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    if (_selectedType == ReminderType.appointment)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Doctor Name',
                                border: OutlineInputBorder(),
                                hintText: 'Dr. Ahmad'),
                            onSaved: (value) {
                              _doctorName = value;
                            },
                          ),
                          SizedBox(height: 20.h),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Description (Optional)',
                                border: OutlineInputBorder()),
                            onSaved: (value) {
                              _description = value;
                            },
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: InkWell(
                                  onTap: () => _selectAppointmentDate(context),
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      labelText: 'Appointment Date',
                                      border: OutlineInputBorder(),
                                    ),
                                    child: Text(_appointmentDate != null
                                        ? '${_appointmentDate!.toLocal()}'
                                            .split(' ')[0]
                                        : 'Select Date'),
                                  ),
                                ),
                              ),
                              SizedBox(width: 20.w),
                              Expanded(
                                child: InkWell(
                                  onTap: () => _selectAppointmentTime(context),
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      labelText: 'Appointment Time',
                                      border: OutlineInputBorder(),
                                    ),
                                    child: Text(_appointmentTime != null
                                        ? _appointmentTime!.format(context)
                                        : 'Select Time'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Clinic / Hospital Name',
                                border: OutlineInputBorder(),
                                hintText:
                                    'Where the appointment will take place.'),
                            onSaved: (value) {
                              _clinicOrHospitalName = value;
                            },
                          ),
                          SizedBox(height: 20.h),
                          TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Location / Address',
                                border: OutlineInputBorder(),
                                hintText:
                                    'Helps elderly patients or caregivers know where to go.'),
                            onSaved: (value) {
                              _location = value;
                            },
                          ),
                          SizedBox(height: 20.h),
                          Text('Reminder Alerts',
                              style: Theme.of(context).textTheme.titleLarge),
                          SizedBox(height: 10.h),
                          ..._reminderAlerts.asMap().entries.map((entry) {
                            int index = entry.key;
                            Map<String, dynamic> alert = entry.value;
                            return Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(
                                      labelText: 'Time',
                                      border: OutlineInputBorder(),
                                    ),
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                    onSaved: (value) {
                                      alert['value'] = int.tryParse(value!);
                                    },
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: alert['unit'],
                                    items: ['days', 'hours']
                                        .map<DropdownMenuItem<String>>(
                                            (String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        alert['unit'] = value!;
                                      });
                                    },
                                    decoration: const InputDecoration(
                                        border: OutlineInputBorder()),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle),
                                  onPressed: () =>
                                      _removeReminderAlert(index),
                                ),
                              ],
                            );
                          }),
                          ElevatedButton.icon(
                            onPressed: _addReminderAlert,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Alert'),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    if (_selectedType == ReminderType.health_monitoring)
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Health Check Type',
                                style: Theme.of(context).textTheme.titleLarge),
                            SizedBox(height: 10.h),
                            DropdownButtonFormField<HealthCheckType>(
                              value: _healthCheckType,
                              items: HealthCheckType.values.map((type) {
                                return DropdownMenuItem<HealthCheckType>(
                                  value: type,
                                  child: Text(type.toString()
                                      .split('.')
                                      .last
                                      .replaceAll('_', ' ')
                                      .toUpperCase()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _healthCheckType = value!;
                                });
                              },
                              decoration: const InputDecoration(
                                  border: OutlineInputBorder()),
                            ),
                            SizedBox(height: 20.h),
                            TextFormField(
                              decoration: const InputDecoration(
                                  labelText: 'Description (Optional)',
                                  border: OutlineInputBorder()),
                              onSaved: (value) {
                                _description = value;
                              },
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _selectDate(context),
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Start Date',
                                        border: OutlineInputBorder(),
                                      ),
                                      child: Text(
                                          '${_startDate.toLocal()}'.split(' ')[0]),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 20.w),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _selectTime(context, 0),
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Time',
                                        border: OutlineInputBorder(),
                                      ),
                                      child: Text(_selectedTimes[0].format(context)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ]),
                    if (_selectedType != ReminderType.medication &&
                        _selectedType != ReminderType.appointment &&
                        _selectedType != ReminderType.health_monitoring)
                      TextFormField(
                        decoration: const InputDecoration(
                            labelText: 'Title', border: OutlineInputBorder()),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _title = value!;
                        },
                      ),
                    SizedBox(height: 20.h),
                    SwitchListTile(
                      title: const Text('Recurring Every Day'),
                      value: _isRecurring,
                      onChanged: (value) {
                        setState(() {
                          _isRecurring = value;
                        });
                      },
                    ),
                    SizedBox(height: 30.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: _submitForm,
                          child: const Text('Add Reminder'),
                          style: buttonStyle,
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel',
                              style: TextStyle(color: Colors.white)),
                          style: buttonStyle.copyWith(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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
