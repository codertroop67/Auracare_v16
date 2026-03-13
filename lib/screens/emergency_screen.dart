import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:myapp/database_helper.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _sendWhatsAppMessage(BuildContext context) async {
    try {
      final dbHelper = DatabaseHelper();
      // Assuming you have a way to get the current user's ID, e.g., from a provider.
      // For now, I'll hardcode a user ID for demonstration.
      final user = await dbHelper.getUserById(1); 
      if (user != null) {
        final emergencyContact = user['emergency_contact'];
        final message = Uri.encodeComponent("I'm in an emergency, please help!");
        final whatsappUrl = "https://wa.me/$emergencyContact?text=$message";

        if (await canLaunch(whatsappUrl)) {
          await launch(whatsappUrl);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not launch WhatsApp")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Emergency contact not found")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle,
        iconTheme: Theme.of(context).iconTheme,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final imageSize = constraints.maxWidth * 0.5;
          final headerFontSize = constraints.maxWidth > 600 ? 34.0 : 28.0;
          final bodyFontSize = constraints.maxWidth > 600 ? 22.0 : 18.0;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/SOS.png',
                    width: imageSize,
                    height: imageSize,
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Emergency!',
                    style: TextStyle(
                      fontSize: headerFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Tap the button below to call for immediate assistance or send a WhatsApp message.',
                    style: TextStyle(
                      fontSize: bodyFontSize,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: () {
                      // In a real app, this would trigger a phone call.
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Emergency Call'),
                          content: const Text(
                            'This would normally initiate a call to emergency services.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.call, size: 30),
                    label: const Text('CALL FOR HELP'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _sendWhatsAppMessage(context),
                    icon: const Icon(Icons.message, size: 30),
                    label: const Text('SEND WHATSAPP'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 20,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
