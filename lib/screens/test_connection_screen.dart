import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TestConnectionScreen extends StatefulWidget {
  const TestConnectionScreen({super.key});

  @override
  State<TestConnectionScreen> createState() => _TestConnectionScreenState();
}

class _TestConnectionScreenState extends State<TestConnectionScreen> {
  final ApiService _apiService = ApiService();
  String _status = "Not tested yet";
  String _response = "";
  bool _isLoading = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _status = "Testing connection...";
    });

    final result = await _apiService.testConnection();

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _status = "✅ CONNECTED!";
        _response = result['data'].toString();
      } else {
        _status = "❌ NOT CONNECTED";
        _response = result['error'];
      }
    });
  }

  Future<void> _sendOrder() async {
    setState(() {
      _isLoading = true;
      _status = "Sending order...";
    });

    final result =
        await _apiService.createTestOrder("Test Order from Mobile", 1000.0);

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _status = "✅ ORDER SENT!";
        _response = result['data'].toString();
      } else {
        _status = "❌ FAILED";
        _response = result['error'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Connection'),
        backgroundColor: Colors.blue.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sync,
              size: 80,
              color: _status.contains("✅") ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              _status,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _status.contains("✅")
                    ? Colors.green
                    : _status.contains("❌")
                        ? Colors.red
                        : Colors.orange,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _response.isEmpty ? "No response yet" : _response,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testConnection,
              icon: const Icon(Icons.wifi_find),
              label: const Text('Test Connection'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _sendOrder,
              icon: const Icon(Icons.send),
              label: const Text('Send Test Order'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.green,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Make sure your web app is running at:',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              ApiService.baseUrl,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
