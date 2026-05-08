import 'package:flutter/material.dart';

class Receipt {
  int receiptId;
  int invoiceId;
  String invoiceNo;
  double amount;
  DateTime receiptDate;
  String referenceNo;
  String paymentMode;
  String status;
  String? notes;
  DateTime createdAt;

  Receipt({
    required this.receiptId,
    required this.invoiceId,
    required this.invoiceNo,
    required this.amount,
    required this.receiptDate,
    required this.referenceNo,
    required this.paymentMode,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      receiptId: json['ReceiptID'] ?? 0,
      invoiceId: json['InvoiceID'] ?? 0,
      invoiceNo: json['InvoiceNo'] ?? '',
      amount: (json['Amount'] ?? 0).toDouble(),
      receiptDate: json['ReceiptDate'] != null
          ? DateTime.parse(json['ReceiptDate'])
          : DateTime.now(),
      referenceNo: json['ReferenceNo'] ?? '',
      paymentMode: json['PaymentMode'] ?? 'Cash',
      status: json['Status'] ?? 'Completed',
      notes: json['Notes'],
      createdAt: json['CreatedAt'] != null
          ? DateTime.parse(json['CreatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ReceiptID': receiptId,
      'InvoiceID': invoiceId,
      'Amount': amount,
      'ReceiptDate': receiptDate.toIso8601String(),
      'ReferenceNo': referenceNo,
      'PaymentMode': paymentMode,
      'Status': status,
      'Notes': notes,
    };
  }

  String get formattedAmount => '${amount.toStringAsFixed(2)} SAR';

  String get formattedDate =>
      '${receiptDate.day}/${receiptDate.month}/${receiptDate.year}';

  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Completed';
      case 'pending':
        return 'Pending';
      case 'failed':
        return 'Failed';
      default:
        return status;
    }
  }
}
