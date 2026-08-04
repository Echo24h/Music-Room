import 'package:flutter/material.dart';

import '../grpc/music_client.dart';

class MusicRoomApp extends StatelessWidget {
  const MusicRoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Room',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D9488)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final MusicGrpcClient _client;
  String _status = 'Idle';

  @override
  void initState() {
    super.initState();
    _client = MusicGrpcClient();
  }

  @override
  void dispose() {
    _client.dispose();
    super.dispose();
  }

  Future<void> _checkGrpc() async {
    setState(() {
      _status = 'Calling gRPC backend...';
    });

    final result = await _client.pingSong('song-1');
    if (!mounted) {
      return;
    }

    setState(() {
      _status = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Music Room')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Base Flutter + gRPC',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(_status),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _checkGrpc,
              child: const Text('Tester GetSong'),
            ),
          ],
        ),
      ),
    );
  }
}
