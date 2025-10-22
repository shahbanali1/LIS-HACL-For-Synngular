import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';

class MyWebSocketClient extends StatefulWidget {
  const MyWebSocketClient({super.key});

  @override
  _MyWebSocketClientState createState() => _MyWebSocketClientState();
}

class _MyWebSocketClientState extends State<MyWebSocketClient> {
  final channel = IOWebSocketChannel.connect('ws://localhost:8080/websocket');

  @override
  void dispose() {
    channel.sink.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Client'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'WebSocket Connection',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            StreamBuilder(
              stream: channel.stream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  // Handle the received message from the server

                  return Text('Received message: ${snapshot.data}');
                } else {
                  return const Text('No data received');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
