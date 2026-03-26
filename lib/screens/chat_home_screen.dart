import 'package:flutter/material.dart';
import '../services/websocket_service.dart';

class ChatHomeScreen extends StatefulWidget {
  final String deviceToken;

  const ChatHomeScreen({super.key, required this.deviceToken});

  @override
  State<ChatHomeScreen> createState() => _ChatHomeScreenState();
}

class _ChatHomeScreenState extends State<ChatHomeScreen> {
  final WebSocketService wsService = WebSocketService();

  /// 🔥 STATE: holds login request
  Map<String, dynamic>? loginRequest;

  List<Map<String, dynamic>> chats = [
    {
      "name": "HDFC Bank",
      "message": "Welcome to WhatsApp Banking",
      "time": "09:20",
    },
    {
      "name": "Customer Support",
      "message": "How can we help you today?",
      "time": "10:12",
    },
    {
      "name": "Payments",
      "message": "Your last transaction was successful",
      "time": "11:45",
    },
  ];

  @override
  void initState() {
    super.initState();

    /// ✅ CONNECT WEBSOCKET
    wsService.connect(widget.deviceToken, (data) {
      print("🔥 WS EVENT RECEIVED: $data");

      if (data["type"] == "LOGIN_REQUEST") {
        /// 🔥 Update state → triggers UI
        setState(() {
          loginRequest = data;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    /// 🔥 SHOW DIALOG WHEN REQUEST COMES
    if (loginRequest != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xff1f2c34),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// 🔐 ICON
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xff00a884).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      color: Color(0xff00a884),
                      size: 28,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// TITLE
                  const Text(
                    "Login Request",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// SUBTEXT
                  const Text(
                    "A new device is trying to login",
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),

                  const SizedBox(height: 20),

                  /// DEVICE INFO CARD
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xff2a3942),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.devices,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loginRequest!["device"],
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              loginRequest!["location"],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// ACTION BUTTONS
                  Row(
                    children: [
                      /// REJECT
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);

                            setState(() {
                              loginRequest = null;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Reject",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      /// APPROVE
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff00a884),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text("Approve"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xff0b141a),

      appBar: AppBar(
        backgroundColor: const Color(0xff202c33),
        title: const Text(
          "WhatsApp",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: const [
          Icon(Icons.camera_alt),
          SizedBox(width: 16),
          Icon(Icons.search),
          SizedBox(width: 16),
          Icon(Icons.more_vert),
          SizedBox(width: 10),
        ],
      ),

      body: ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];

          return ListTile(
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: Colors.green,
              child: Text(
                chat["name"][0],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            title: Text(
              chat["name"],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),

            subtitle: Text(
              chat["message"],
              style: const TextStyle(color: Colors.white70),
            ),

            trailing: Text(
              chat["time"],
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            onTap: () {},
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff00a884),
        onPressed: () {},
        child: const Icon(Icons.chat),
      ),
    );
  }
}
