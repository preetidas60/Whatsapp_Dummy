import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whatsapp_dummy/screens/approval_screen.dart';
import 'package:whatsapp_dummy/screens/chat_home_screen.dart';
import 'package:whatsapp_dummy/screens/register_screen.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final mobileController = TextEditingController();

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
    return const WhatsappRegisterPage();
  }
}
