import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'admin_dashboard.dart';
//import 'user_dashboard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAdmin(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final isAdmin = snapshot.data ?? false;

        if (isAdmin) {
          return const AdminDashboard();
        } else {
          return const AdminDashboard();
        }
      },
    );
  }

  Future<bool> _isAdmin() async {
    final apiService = ApiService();
    final email = await apiService.getUserEmail();
    final role = await apiService.getUserRole();
    return email == 'admin@clearance.com' || role == 'Admin';
  }
}
