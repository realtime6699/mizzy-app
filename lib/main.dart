import 'package:flutter/material.dart';

void main() {
  runApp(const MizzyApp());
}

class MizzyApp extends StatelessWidget {
  const MizzyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mizzy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MizzyHomeScreen(),
    );
  }
}

class MizzyHomeScreen extends StatefulWidget {
  const MizzyHomeScreen({super.key});

  @override
  State<MizzyHomeScreen> createState() => _MizzyHomeScreenState();
}

class _MizzyHomeScreenState extends State<MizzyHomeScreen> {
  final TextEditingController _linkController = TextEditingController();
  bool _isUnlocked = false;
  String? _statusMessage;

  void _unlockLink() {
    final input = _linkController.text.trim();
    setState(() {
      if (input.isEmpty) {
        _isUnlocked = false;
        _statusMessage = 'ਕਿਰਪਾ ਕਰਕੇ ਪਹਿਲਾਂ ਕੋਈ ਲਿੰਕ ਪਾਓ।';
      } else {
        _isUnlocked = true;
        _statusMessage = 'ਲਿੰਕ ਅਨਲੌਕ ਹੋ ਗਿਆ ਹੈ: $input';
      }
    });
  }

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mizzy'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _linkController,
              decoration: const InputDecoration(
                labelText: 'ਲਿੰਕ ਇੱਥੇ ਪਾਓ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _unlockLink,
              child: const Text('ਲਿੰਕ ਅਨਲੌਕ ਕਰੋ'),
            ),
            const SizedBox(height: 16),
            if (_statusMessage != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      color: _isUnlocked ? Colors.green.shade800 : Colors.red.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
