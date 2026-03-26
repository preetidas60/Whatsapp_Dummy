import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:whatsapp_dummy/screens/approval_screen.dart';
import 'package:whatsapp_dummy/screens/chat_home_screen.dart';
import 'package:whatsapp_dummy/services/api_service.dart';
import 'package:whatsapp_dummy/services/websocket_service.dart';

class WhatsappRegisterPage extends StatefulWidget {
  const WhatsappRegisterPage({super.key});

  @override
  State<WhatsappRegisterPage> createState() => _WhatsappRegisterPageState();
}

class _WhatsappRegisterPageState extends State<WhatsappRegisterPage> {

  final TextEditingController mobileController = TextEditingController();

  final wsService = WebSocketService();

  Future<void> register() async {
    
    await ApiService.initAuth();

    String deviceId = const Uuid().v4();

    String deviceToken = await ApiService.registerDevice(
      mobileController.text,
      deviceId,
      "Flutter Chrome App",
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("deviceToken", deviceToken);

    /// STEP 4 → CONNECT WEBSOCKET
    connectSocket(deviceToken);
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatHomeScreen(deviceToken: deviceToken),
      ),
    );
  }

  void connectSocket(String deviceToken) {
    wsService.connect(deviceToken, (data) {
      if (data["type"] == "LOGIN_REQUEST") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ApprovalScreen(
              sessionId: data["sessionId"],
              device: data["device"],
              location: data["location"],
              deviceToken: deviceToken,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        title: const Text(
          "WhatsApp Device",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Container(
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [

                /// Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chat,
                    color: Colors.green,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 20),

                /// Title
                const Text(
                  "Register WhatsApp Device",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Enter your WhatsApp number to connect the device",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 30),

                /// Mobile Input
                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,

                  decoration: InputDecoration(
                    hintText: "Enter Mobile Number",

                    prefixIcon: const Icon(Icons.phone),

                    filled: true,
                    fillColor: const Color(0xFFF6F7FB),

                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 20,
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// Register Button
                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(
                    onPressed: register,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: const Text(
                      "Register Device",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white
                      ),
                    ),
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