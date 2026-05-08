import 'package:flutter/material.dart';

class User {
  int userId;
  String email;
  String username;
  String fullName;
  String phone;
  String role;
  String status; // 'pending', 'approved', 'rejected'
  DateTime registeredAt;
  DateTime? approvedAt;
  String? rejectionReason;

  User({
    required this.userId,
    required this.email,
    required this.username,
    required this.fullName,
    required this.phone,
    this.role = 'User',
    this.status = 'pending',
    required this.registeredAt,
    this.approvedAt,
    this.rejectionReason,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['UserID'] ?? 0,
      email: json['Email'] ?? '',
      username: json['Username'] ?? '',
      fullName: json['FullName'] ?? '',
      phone: json['Phone'] ?? '',
      role: json['Role'] ?? 'User',
      status: json['Status'] ?? 'pending',
      registeredAt: json['RegisteredAt'] != null
          ? DateTime.parse(json['RegisteredAt'])
          : DateTime.now(),
      approvedAt: json['ApprovedAt'] != null
          ? DateTime.parse(json['ApprovedAt'])
          : null,
      rejectionReason: json['RejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'UserID': userId,
      'Email': email,
      'Username': username,
      'FullName': fullName,
      'Phone': phone,
      'Role': role,
      'Status': status,
      'RegisteredAt': registeredAt.toIso8601String(),
      'ApprovedAt': approvedAt?.toIso8601String(),
      'RejectionReason': rejectionReason,
    };
  }

  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending_actions;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String getStatusText() {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending Approval';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  String get formattedDate {
    return '${registeredAt.day}/${registeredAt.month}/${registeredAt.year}';
  }
}
