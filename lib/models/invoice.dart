import 'package:flutter/material.dart';

class Invoice {
  int invoiceId;
  String invoiceNo;
  DateTime invoiceDate;
  int? quotationId;
  String? quotationRef;
  int? clientId;
  String clientName;
  int? containerId;
  String containerNumber;
  String? description;
  double subTotal;
  double taxAmount;
  double discount;
  double totalAmount;
  String status;
  DateTime dueDate;
  String paymentTerms;
  String? notes;
  List<InvoiceItem> items;
  DateTime createdAt;
  double paidAmount;

  Invoice({
    required this.invoiceId,
    required this.invoiceNo,
    required this.invoiceDate,
    this.quotationId,
    this.quotationRef,
    this.clientId,
    required this.clientName,
    this.containerId,
    required this.containerNumber,
    this.description,
    required this.subTotal,
    required this.taxAmount,
    required this.discount,
    required this.totalAmount,
    required this.status,
    required this.dueDate,
    required this.paymentTerms,
    this.notes,
    this.items = const [],
    required this.createdAt,
    this.paidAmount = 0,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      invoiceId: json['InvoiceID'] ?? 0,
      invoiceNo: json['InvoiceNo'] ?? '',
      invoiceDate: json['InvoiceDate'] != null
          ? DateTime.parse(json['InvoiceDate'])
          : DateTime.now(),
      quotationId: json['QuotationID'],
      quotationRef: json['QuotationRef'],
      clientId: json['ClientID'],
      clientName: json['ClientName'] ?? '',
      containerId: json['ContainerID'],
      containerNumber: json['ContainerNumber'] ?? '',
      description: json['Description'],
      subTotal: (json['SubTotal'] ?? 0).toDouble(),
      taxAmount: (json['TaxAmount'] ?? 0).toDouble(),
      discount: (json['Discount'] ?? 0).toDouble(),
      totalAmount: (json['TotalAmount'] ?? 0).toDouble(),
      status: json['Status'] ?? 'Pending',
      dueDate: json['DueDate'] != null
          ? DateTime.parse(json['DueDate'])
          : DateTime.now().add(const Duration(days: 15)),
      paymentTerms: json['PaymentTerms'] ?? 'Net 15',
      notes: json['Notes'],
      items: (json['Items'] as List?)
              ?.map((i) => InvoiceItem.fromJson(i))
              .toList() ??
          [],
      createdAt: json['CreatedAt'] != null
          ? DateTime.parse(json['CreatedAt'])
          : DateTime.now(),
      paidAmount: (json['PaidAmount'] ?? 0).toDouble(),
    );
  }

  // Formatted getters
  String get formattedTotal => '${totalAmount.toStringAsFixed(2)} SAR';
  String get formattedSubTotal => '${subTotal.toStringAsFixed(2)} SAR';
  String get formattedTax => '${taxAmount.toStringAsFixed(2)} SAR';
  String get formattedDiscount => '${discount.toStringAsFixed(2)} SAR';
  String get formattedPaid => '${paidAmount.toStringAsFixed(2)} SAR';
  String get formattedRemaining =>
      '${getRemainingAmount().toStringAsFixed(2)} SAR';
  String get formattedDate =>
      '${invoiceDate.day}/${invoiceDate.month}/${invoiceDate.year}';
  String get formattedDueDate =>
      '${dueDate.day}/${dueDate.month}/${dueDate.year}';

  double getRemainingAmount() => totalAmount - paidAmount;
  double getPaidPercentage() =>
      totalAmount == 0 ? 0 : (paidAmount / totalAmount) * 100;

  bool get isOverdue =>
      dueDate.isBefore(DateTime.now()) &&
      status.toLowerCase() != 'paid' &&
      getRemainingAmount() > 0;
  bool get isFullyPaid => getRemainingAmount() <= 0;
  bool get isPartiallyPaid => paidAmount > 0 && getRemainingAmount() > 0;

  Color getStatusColor() {
    if (isOverdue) return Colors.red;
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'partial':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    if (isOverdue && status.toLowerCase() != 'paid') return 'Overdue';
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Paid';
      case 'partial':
        return 'Partial';
      case 'pending':
        return 'Pending';
      default:
        return status;
    }
  }
}

class InvoiceItem {
  int itemId;
  String description;
  String? details;
  int quantity;
  String unit;
  double unitPrice;
  double totalPrice;

  InvoiceItem({
    required this.itemId,
    required this.description,
    this.details,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      itemId: json['InvoiceItemID'] ?? 0,
      description: json['Description'] ?? '',
      details: json['Details'],
      quantity: json['Quantity'] ?? 1,
      unit: json['Unit'] ?? 'Each',
      unitPrice: (json['UnitPrice'] ?? 0).toDouble(),
      totalPrice: (json['TotalPrice'] ?? 0).toDouble(),
    );
  }

  String get formattedUnitPrice => '${unitPrice.toStringAsFixed(2)} SAR';
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(2)} SAR';
}
