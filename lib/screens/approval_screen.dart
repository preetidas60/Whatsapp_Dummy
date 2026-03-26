import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ApprovalScreen extends StatelessWidget {

  final String sessionId;
  final String device;
  final String location;
  final String deviceToken;

  const ApprovalScreen({
    super.key,
    required this.sessionId,
    required this.device,
    required this.location,
    required this.deviceToken
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(title: const Text("Login Request")),

      body: Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text("Device: $device"),
            Text("Location: $location"),

            const SizedBox(height: 30),

            ElevatedButton(

              onPressed: () async {

                await ApiService.approveLogin(
                    sessionId,
                    deviceToken,
                    true
                );

                Navigator.pop(context);

              },

              child: const Text("Approve Login"),

            ),

            const SizedBox(height: 10),

            ElevatedButton(

              onPressed: () async {

                await ApiService.approveLogin(
                    sessionId,
                    deviceToken,
                    false
                );

                Navigator.pop(context);

              },

              child: const Text("Reject"),

            )

          ],

        ),

      ),

    );
  }
}