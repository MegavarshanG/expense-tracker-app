
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
Future<void> main() async {
  
  runApp(MyApp());

  final channel = WebSocketChannel.connect(Uri.parse('ws://192.168.226.85:8080/ws/notifications'));

  channel.stream.listen((message) {
    print("Received Notification: $message");
  });

  channel.sink.add("Client Connected");

}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),  
    );
  }
}

