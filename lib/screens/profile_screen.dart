import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _userData = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Load from shared preferences or secure storage
    setState(() {
      _userData = {
        'fullName': 'John Doe',
        'email': 'john@example.com',
        'username': 'johndoe',
        'phone': '+966 5X XXX XXXX',
        'role': 'User',
      };
    });
  }

  Future<void> _logout() async {
    await _apiService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue.shade100,
              child: Icon(Icons.person, size: 50, color: Colors.blue.shade700),
            ),
            SizedBox(height: 16),
            Text(
              _userData['fullName'] ?? '',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(_userData['role'] ?? '',
                style: TextStyle(color: Colors.grey[600])),
            SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  _buildProfileItem(
                      Icons.email, 'Email', _userData['email'] ?? ''),
                  Divider(),
                  _buildProfileItem(Icons.account_circle, 'Username',
                      _userData['username'] ?? ''),
                  Divider(),
                  _buildProfileItem(
                      Icons.phone, 'Phone', _userData['phone'] ?? ''),
                ],
              ),
            ),
            SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.history),
                    title: Text('Transaction History'),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      // Navigate to transaction history
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.notifications),
                    title: Text('Notifications'),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      // Navigate to notifications
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.security),
                    title: Text('Privacy & Security'),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      // Navigate to security settings
                    },
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.info),
                    title: Text('About'),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      _showAboutDialog();
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _logout,
              icon: Icon(Icons.logout),
              label: Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade700),
      title: Text(label, style: TextStyle(color: Colors.grey[600])),
      subtitle: Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      trailing: IconButton(
        icon: Icon(Icons.edit, size: 20),
        onPressed: () {
          // Edit profile
        },
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AboutDialog(
          applicationName: 'Clearance Management System',
          applicationVersion: 'Version 1.0.0',
          applicationIcon: Icon(Icons.local_shipping, size: 50),
          children: [
            Text(
                'Efficient logistics management solution for clearance operations.'),
            SizedBox(height: 8),
            Text('© 2024 Clearance Management System'),
          ],
        );
      },
    );
  }
}
