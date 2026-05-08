import 'package:flutter/material.dart';

class Order {
  int orderId;
  String orderNumber;
  int clientId;
  String clientName;
  int containerId;
  String containerNumber;
  int blId;
  String blNumber;
  int shippingLineId;
  String shippingLine;
  String status;
  DateTime createdAt;
  DateTime? expectedDate;
  double totalAmount;
  String? description;

  Order({
    required this.orderId,
    required this.orderNumber,
    required this.clientId,
    required this.clientName,
    required this.containerId,
    required this.containerNumber,
    required this.blId,
    required this.blNumber,
    required this.shippingLineId,
    required this.shippingLine,
    required this.status,
    required this.createdAt,
    this.expectedDate,
    required this.totalAmount,
    this.description,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['OrderID'] ?? 0,
      orderNumber: json['OrderNumber'] ?? '',
      clientId: json['ClientID'] ?? 0,
      clientName: json['ClientName'] ?? '',
      containerId: json['ContainerID'] ?? 0,
      containerNumber: json['ContainerNumber'] ?? '',
      blId: json['BLID'] ?? 0,
      blNumber: json['BLNumber'] ?? '',
      shippingLineId: json['ShippingLineID'] ?? 0,
      shippingLine: json['ShippingLine'] ?? '',
      status: json['Status'] ?? 'Pending',
      createdAt: json['CreatedAt'] != null
          ? DateTime.parse(json['CreatedAt'])
          : DateTime.now(),
      expectedDate: json['ExpectedDate'] != null
          ? DateTime.parse(json['ExpectedDate'])
          : null,
      totalAmount: (json['TotalAmount'] ?? 0).toDouble(),
      description: json['Description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'OrderID': orderId,
      'OrderNumber': orderNumber,
      'ClientID': clientId,
      'ContainerID': containerId,
      'BLID': blId,
      'ShippingLineID': shippingLineId,
      'Status': status,
      'CreatedAt': createdAt.toIso8601String(),
      'ExpectedDate': expectedDate?.toIso8601String(),
      'TotalAmount': totalAmount,
      'Description': description,
    };
  }

  // Get formatted total amount
  String get formattedAmount {
    return '${totalAmount.toStringAsFixed(2)} SAR';
  }

  // Get formatted date
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  // Get formatted expected date
  String get formattedExpectedDate {
    if (expectedDate == null) return 'Not set';
    return '${expectedDate!.day}/${expectedDate!.month}/${expectedDate!.year}';
  }

  // Get status color
  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon
  IconData getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_actions;
      case 'in progress':
        return Icons.incomplete_circle;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  // Get formatted status text
  String getStatusText() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'in progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  // Check if order is active
  bool get isActive {
    return status.toLowerCase() != 'cancelled' &&
        status.toLowerCase() != 'completed';
  }

  // Get days since created
  int get daysSinceCreated {
    return DateTime.now().difference(createdAt).inDays;
  }
}
