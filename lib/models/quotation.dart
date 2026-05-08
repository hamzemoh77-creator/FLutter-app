import 'package:flutter/material.dart';

class Quotation {
  int quotationId;
  String referenceNo;
  DateTime quotationDate;
  int? clientId;
  String clientName;
  int? containerId;
  String containerNumber;
  String? description;
  double totalAmount;
  String status;
  DateTime validUntil;
  List<QuotationItem> items;
  DateTime createdAt;

  Quotation({
    required this.quotationId,
    required this.referenceNo,
    required this.quotationDate,
    this.clientId,
    required this.clientName,
    this.containerId,
    required this.containerNumber,
    this.description,
    required this.totalAmount,
    required this.status,
    required this.validUntil,
    this.items = const [],
    required this.createdAt,
  });

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      quotationId: json['QuotationID'] ?? 0,
      referenceNo: json['ReferenceNo'] ?? '',
      quotationDate: json['QuotationDate'] != null
          ? DateTime.parse(json['QuotationDate'])
          : DateTime.now(),
      clientId: json['ClientID'],
      clientName: json['ClientName'] ?? '',
      containerId: json['ContainerID'],
      containerNumber: json['ContainerNumber'] ?? '',
      description: json['Description'],
      totalAmount: (json['TotalAmount'] ?? 0).toDouble(),
      status: json['Status'] ?? 'Draft',
      validUntil: json['ValidUntil'] != null
          ? DateTime.parse(json['ValidUntil'])
          : DateTime.now().add(const Duration(days: 30)),
      items: (json['Items'] as List?)
              ?.map((i) => QuotationItem.fromJson(i))
              .toList() ??
          [],
      createdAt: json['CreatedAt'] != null
          ? DateTime.parse(json['CreatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'QuotationID': quotationId,
      'ReferenceNo': referenceNo,
      'QuotationDate': quotationDate.toIso8601String(),
      'ClientID': clientId,
      'ContainerID': containerId,
      'Description': description,
      'TotalAmount': totalAmount,
      'Status': status,
      'ValidUntil': validUntil.toIso8601String(),
      'CreatedAt': createdAt.toIso8601String(),
      'Items': items.map((i) => i.toJson()).toList(),
    };
  }

  // Get formatted total amount
  String get formattedTotal {
    return '${totalAmount.toStringAsFixed(2)} SAR';
  }

  // Get formatted date
  String get formattedDate {
    return '${quotationDate.day}/${quotationDate.month}/${quotationDate.year}';
  }

  // Get formatted valid until date
  String get formattedValidUntil {
    return '${validUntil.day}/${validUntil.month}/${validUntil.year}';
  }

  // Get formatted created date
  String get formattedCreatedAt {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  // Get status color
  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'draft':
        return Colors.grey;
      case 'sent':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon
  IconData getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'draft':
        return Icons.drafts;
      case 'sent':
        return Icons.send;
      case 'approved':
        return Icons.thumb_up;
      case 'rejected':
        return Icons.thumb_down;
      default:
        return Icons.info;
    }
  }

  // Get formatted status text
  String getStatusText() {
    switch (status.toLowerCase()) {
      case 'draft':
        return 'Draft';
      case 'sent':
        return 'Sent';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  // Check if quotation is expired
  bool get isExpired {
    return validUntil.isBefore(DateTime.now());
  }

  // Check if quotation is approved
  bool get isApproved {
    return status.toLowerCase() == 'approved';
  }

  // Get days until expiration
  int get daysUntilExpiration {
    return validUntil.difference(DateTime.now()).inDays;
  }
}

class QuotationItem {
  int itemId;
  String description;
  String? characteristics;
  int quantity;
  String unit;
  double unitPrice;
  double totalAmount;

  QuotationItem({
    required this.itemId,
    required this.description,
    this.characteristics,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalAmount,
  });

  factory QuotationItem.fromJson(Map<String, dynamic> json) {
    return QuotationItem(
      itemId: json['QuotationItemID'] ?? 0,
      description: json['Description'] ?? '',
      characteristics: json['Characteristics'],
      quantity: json['Quantity'] ?? 1,
      unit: json['Unit'] ?? 'Each',
      unitPrice: (json['UnitPrice'] ?? 0).toDouble(),
      totalAmount: (json['TotalAmount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'QuotationItemID': itemId,
      'Description': description,
      'Characteristics': characteristics,
      'Quantity': quantity,
      'Unit': unit,
      'UnitPrice': unitPrice,
      'TotalAmount': totalAmount,
    };
  }

  // Get formatted unit price
  String get formattedUnitPrice {
    return '${unitPrice.toStringAsFixed(2)} SAR';
  }

  // Get formatted total amount
  String get formattedTotalAmount {
    return '${totalAmount.toStringAsFixed(2)} SAR';
  }
}
