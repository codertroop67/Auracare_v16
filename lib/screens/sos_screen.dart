import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:location/location.dart';
import 'dart:math';
import 'package:myapp/fall_event.dart';
import 'package:myapp/history_provider.dart';
import 'package:myapp/screens/history_screen.dart';
import 'package:myapp/services/sensor_service.dart';
import 'package:myapp/settings_provider.dart';
import 'package:myapp/widgets/bottom_nav_bar.dart';
import 'package:myapp/screens/faq_screen.dart';
import 'package:myapp/screens/settings_screen.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  bool isDetectionOn = false;
  bool isFallDetected = false;
  final _sensorService = SensorService();
  double _totalAccel = 0.0;
  Timer? _fallTimer;
  int _countdown = 10;
  LocationData? _locationData;
  final Location _location = Location();
  int _selectedIndex = 1;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Telephony telephony = Telephony.instance;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> _checkPermissions() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }
  }

  void _startMonitoring() {
    _sensorService.startListening(() {
      if (mounted) {
        setState(() {
          _totalAccel = sqrt(pow(_sensorService.ax, 2) +
              pow(_sensorService.ay, 2) +
              pow(_sensorService.az, 2));
        });

        if (_totalAccel > 25 && !isFallDetected) {
          _detectFall();
        }
      }
    });
  }

  void _stopMonitoring() {
    _sensorService.stop();
    if (mounted) {
      setState(() {
        _totalAccel = 0.0;
      });
    }
  }

  Future<void> _getLocation() async {
    try {
      final locationData = await _location.getLocation();
      if (mounted) {
        setState(() {
          _locationData = locationData;
        });
      }
    } catch (e, s) {
      developer.log(
        'Could not get location',
        name: 'SOSScreen',
        error: e,
        stackTrace: s,
      );
    }
  }

  void _sendAlert() {
    final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
    historyProvider.addFallEvent(FallEvent(
      date: DateTime.now(),
      status: 'Alert',
      latitude: _locationData?.latitude,
      longitude: _locationData?.longitude,
    ));

    _sendSmsMessage();

    _audioPlayer.stop();
    if (_locationData != null) {
      developer.log(
        'Fall alert sent! Location: lat=${_locationData!.latitude}, long=${_locationData!.longitude}',
        name: 'SOSScreen.Alert',
      );
    } else {
      developer.log(
        'Fall alert sent! But location is not available.',
        name: 'SOSScreen.Alert',
      );
    }
    _resetFallDetection(false);
  }

  Future<void> _sendSmsMessage() async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final contacts = settingsProvider.contacts;

    if (contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No emergency contacts found.")),
      );
      return;
    }

    String messageText = "Please check on me, a fall has been detected.";
    if (_locationData != null) {
      messageText +=
          "\nMy location: https://www.google.com/maps/search/?api=1&query=${_locationData!.latitude},${_locationData!.longitude}";
    }

    List<String> recipients = contacts.map((c) => c.phone).toList();

    try {
      for (final recipient in recipients) {
        await telephony.sendSms(to: recipient, message: messageText);
      }
      developer.log("SMS sent");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Alert SMS sent successfully.")),
      );
    } catch (error) {
      developer.log('Error sending SMS: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to send alert SMS: $error")),
      );
    }
  }

  void _detectFall() async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    await _getLocation();
    _audioPlayer.play(AssetSource('audio/emergency_alarm.mp3'));
    if (mounted) {
      setState(() {
        isFallDetected = true;
        _countdown = settingsProvider.countdownDuration.toInt();
      });

      _fallTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_countdown > 0) {
          setState(() {
            _countdown--;
          });
        } else {
          timer.cancel();
          _sendAlert();
        }
      });
    }
  }

  void _resetFallDetection(bool userCanceled) {
    if (userCanceled) {
      final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
      historyProvider.addFallEvent(FallEvent(
        date: DateTime.now(),
        status: 'Dismissed',
        latitude: _locationData?.latitude,
        longitude: _locationData?.longitude,
      ));
    }
    _audioPlayer.stop();
    _fallTimer?.cancel();
    if (mounted) {
      setState(() {
        isFallDetected = false;
      });
    }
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
  void dispose() {
    _sensorService.stop();
    _fallTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: isFallDetected
          ? null
          : AppBar(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              elevation: 8.0,
              shadowColor: Colors.black.withAlpha(128),
              automaticallyImplyLeading: false,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.0),
                  bottomRight: Radius.circular(20.0),
                ),
              ),
              title: const Center(
                child: Text(
                  'Fall Detection',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isDetectionOn = !isDetectionOn;
                        if (isDetectionOn) {
                          _startMonitoring();
                        } else {
                          _stopMonitoring();
                        }
                      });
                    },
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFF3E5F5),
                        border: Border.all(
                          color: isDetectionOn
                              ? Colors.green
                              : Colors.grey[700]!,
                          width: 4,
                        ),
                        boxShadow: isDetectionOn
                            ? [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.6),
                                  blurRadius: 25,
                                  spreadRadius: 8,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.purple.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.7),
                                  blurRadius: 10,
                                  spreadRadius: -5,
                                  offset: const Offset(-5, -5),
                                ),
                              ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.power_settings_new,
                            size: 70,
                            color: isDetectionOn
                                ? Colors.green
                                : Colors.grey[700],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isDetectionOn ? 'Detection ON' : 'Detection OFF',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isDetectionOn
                                  ? Colors.green
                                  : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Card(
                    elevation: 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 24),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.speed, color: Colors.black54),
                          const SizedBox(width: 8),
                          Text(
                            'Total Accel: ${_totalAccel.toStringAsFixed(2)} m/s²',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const HistoryScreen()),
                      );
                    },
                    icon: const Icon(Icons.history, color: Colors.white),
                    label: const Text(
                      'View Fall History',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8E44AD),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 24),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isFallDetected)
            Container(
              color: Colors.black.withOpacity(0.8),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 80),
                    const SizedBox(height: 20),
                    const Text(
                      'FALL DETECTED',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '$_countdown',
                      style: const TextStyle(
                        fontSize: 90,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'seconds until alert',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: () => _resetFallDetection(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 64),
                      ),
                      child: const Text(
                        "I'M OKAY",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
