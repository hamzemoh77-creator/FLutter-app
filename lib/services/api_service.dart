import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/order.dart';
import '../models/quotation.dart';
import '../models/invoice.dart';
import '../models/receipt.dart';

class ApiService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Hardcoded users for testing
  final List<Map<String, dynamic>> _hardcodedUsers = [
    {
      'UserID': 1,
      'Email': 'admin@clearance.com',
      'Username': 'admin',
      'FullName': 'Admin User',
      'Phone': '0512345678',
      'Password': 'admin123',
      'Role': 'Admin',
      'Status': 'approved',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
      'ApprovedAt':
          DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
    },
    {
      'UserID': 2,
      'Email': 'user@clearance.com',
      'Username': 'client',
      'FullName': 'Client User',
      'Phone': '0587654321',
      'Password': 'user123',
      'Role': 'User',
      'Status': 'approved',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(days: 20)).toIso8601String(),
      'ApprovedAt':
          DateTime.now().subtract(const Duration(days: 20)).toIso8601String(),
    },
    {
      'UserID': 3,
      'Email': 'john@example.com',
      'Username': 'john_doe',
      'FullName': 'John Doe',
      'Phone': '0512345679',
      'Password': 'password123',
      'Role': 'User',
      'Status': 'approved',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
      'ApprovedAt':
          DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
    },
    {
      'UserID': 4,
      'Email': 'newuser1@example.com',
      'Username': 'newuser1',
      'FullName': 'New User One',
      'Phone': '0512345680',
      'Password': 'pass123',
      'Role': 'User',
      'Status': 'pending',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    },
    {
      'UserID': 5,
      'Email': 'newuser2@example.com',
      'Username': 'newuser2',
      'FullName': 'New User Two',
      'Phone': '0512345681',
      'Password': 'pass123',
      'Role': 'User',
      'Status': 'pending',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'UserID': 6,
      'Email': 'merchant@example.com',
      'Username': 'merchant',
      'FullName': 'Merchant User',
      'Phone': '0512345682',
      'Password': 'merchant123',
      'Role': 'Merchant',
      'Status': 'pending',
      'IsActive': true,
      'RegisteredAt':
          DateTime.now().subtract(const Duration(hours: 12)).toIso8601String(),
    },
  ];

  // Hardcoded orders
  final List<Order> _hardcodedOrders = [
    Order(
      orderId: 1,
      orderNumber: 'ORD-2024-001',
      clientId: 1,
      clientName: 'ABC Trading',
      containerId: 1,
      containerNumber: 'CONT-001',
      blId: 1,
      blNumber: 'BL-2024-001',
      shippingLineId: 1,
      shippingLine: 'Maersk Line',
      status: 'Pending',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      expectedDate: DateTime.now().add(const Duration(days: 5)),
      totalAmount: 12500.00,
      description: '20ft Container with electronics',
    ),
    Order(
      orderId: 2,
      orderNumber: 'ORD-2024-002',
      clientId: 2,
      clientName: 'XYZ Logistics',
      containerId: 2,
      containerNumber: 'CONT-002',
      blId: 2,
      blNumber: 'BL-2024-002',
      shippingLineId: 2,
      shippingLine: 'MSC',
      status: 'In Progress',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      expectedDate: DateTime.now().add(const Duration(days: 3)),
      totalAmount: 8750.00,
      description: '40ft Container with furniture',
    ),
    Order(
      orderId: 3,
      orderNumber: 'ORD-2024-003',
      clientId: 1,
      clientName: 'ABC Trading',
      containerId: 3,
      containerNumber: 'CONT-003',
      blId: 3,
      blNumber: 'BL-2024-003',
      shippingLineId: 3,
      shippingLine: 'CMA CGM',
      status: 'Completed',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      totalAmount: 22300.00,
      description: '20ft Container with machinery',
    ),
  ];

  // Hardcoded quotations
  final List<Quotation> _hardcodedQuotations = [
    Quotation(
      quotationId: 1,
      referenceNo: 'Q-2024-001',
      quotationDate: DateTime.now().subtract(const Duration(days: 10)),
      clientId: 1,
      clientName: 'ABC Trading',
      containerId: 1,
      containerNumber: 'CONT-001',
      description: 'Clearance services for electronics shipment',
      totalAmount: 15000.00,
      status: 'Approved',
      validUntil: DateTime.now().add(const Duration(days: 20)),
      items: [],
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Quotation(
      quotationId: 2,
      referenceNo: 'Q-2024-002',
      quotationDate: DateTime.now().subtract(const Duration(days: 5)),
      clientId: 2,
      clientName: 'XYZ Logistics',
      containerId: 2,
      containerNumber: 'CONT-002',
      description: 'Customs clearance for furniture',
      totalAmount: 8750.00,
      status: 'Sent',
      validUntil: DateTime.now().add(const Duration(days: 25)),
      items: [],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  // Hardcoded invoices
  final List<Invoice> _hardcodedInvoices = [
    Invoice(
      invoiceId: 1,
      invoiceNo: 'INV-2024-001',
      invoiceDate: DateTime.now().subtract(const Duration(days: 15)),
      quotationId: 1,
      quotationRef: 'Q-2024-001',
      clientId: 1,
      clientName: 'ABC Trading',
      containerId: 1,
      containerNumber: 'CONT-001',
      description: 'Clearance services invoice',
      subTotal: 15000.00,
      taxAmount: 1500.00,
      discount: 500.00,
      totalAmount: 16000.00,
      status: 'Paid',
      dueDate: DateTime.now().subtract(const Duration(days: 5)),
      paymentTerms: 'Net 30',
      notes: 'Payment received in full',
      items: [],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      paidAmount: 16000.00,
    ),
    Invoice(
      invoiceId: 2,
      invoiceNo: 'INV-2024-002',
      invoiceDate: DateTime.now().subtract(const Duration(days: 8)),
      quotationId: 2,
      quotationRef: 'Q-2024-002',
      clientId: 2,
      clientName: 'XYZ Logistics',
      containerId: 2,
      containerNumber: 'CONT-002',
      description: 'Customs clearance invoice',
      subTotal: 8750.00,
      taxAmount: 875.00,
      discount: 0.00,
      totalAmount: 9625.00,
      status: 'Partial',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      paymentTerms: 'Net 15',
      notes: 'Partial payment received',
      items: [],
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
      paidAmount: 5000.00,
    ),
    Invoice(
      invoiceId: 3,
      invoiceNo: 'INV-2024-003',
      invoiceDate: DateTime.now().subtract(const Duration(days: 20)),
      clientId: 1,
      clientName: 'ABC Trading',
      containerId: 3,
      containerNumber: 'CONT-003',
      description: 'Machinery clearance',
      subTotal: 22300.00,
      taxAmount: 2230.00,
      discount: 1000.00,
      totalAmount: 23530.00,
      status: 'Pending',
      dueDate: DateTime.now().add(const Duration(days: 10)),
      paymentTerms: 'Net 30',
      notes: 'Awaiting payment',
      items: [],
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      paidAmount: 0.00,
    ),
  ];

  // Hardcoded receipts
  final List<Receipt> _hardcodedReceipts = [
    Receipt(
      receiptId: 1,
      invoiceId: 1,
      invoiceNo: 'INV-2024-001',
      amount: 16000.00,
      receiptDate: DateTime.now().subtract(const Duration(days: 10)),
      referenceNo: 'REF-001',
      paymentMode: 'Bank Transfer',
      status: 'Completed',
      notes: 'Full payment',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Receipt(
      receiptId: 2,
      invoiceId: 2,
      invoiceNo: 'INV-2024-002',
      amount: 5000.00,
      receiptDate: DateTime.now().subtract(const Duration(days: 3)),
      referenceNo: 'REF-002',
      paymentMode: 'Cash',
      status: 'Completed',
      notes: 'Partial payment',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  // Hardcoded expenses
  final List<Map<String, dynamic>> _hardcodedExpenses = [
    {
      'id': 1,
      'description': 'Office Rent',
      'amount': 5000.00,
      'category': 'Operational',
      'date': DateTime.now().subtract(const Duration(days: 5))
    },
    {
      'id': 2,
      'description': 'Electricity Bill',
      'amount': 850.00,
      'category': 'Utilities',
      'date': DateTime.now().subtract(const Duration(days: 10))
    },
    {
      'id': 3,
      'description': 'Internet Service',
      'amount': 300.00,
      'category': 'Utilities',
      'date': DateTime.now().subtract(const Duration(days: 15))
    },
  ];

  String? _currentUserEmail;

  // ========== AUTH METHODS ==========

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final existingUser = _hardcodedUsers.firstWhere(
        (user) => user['Email'] == userData['Email'],
        orElse: () => {},
      );

      if (existingUser.isNotEmpty) {
        return {'success': false, 'error': 'Email already registered'};
      }

      final newUser = {
        'UserID': _hardcodedUsers.length + 1,
        'Email': userData['Email'],
        'Username': userData['Username'],
        'FullName': userData['FullName'],
        'Phone': userData['Phone'],
        'Password': userData['Password'],
        'Role': 'User',
        'Status': 'pending',
        'IsActive': true,
        'RegisteredAt': DateTime.now().toIso8601String(),
      };

      _hardcodedUsers.add(newUser);
      await _storage.write(
          key: 'auth_token', value: 'hardcoded_token_${newUser['UserID']}');
      _currentUserEmail = newUser['Email'];

      final user = User.fromJson(newUser);
      return {
        'success': true,
        'data': user,
        'token': 'hardcoded_token_${newUser['UserID']}'
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final user = _hardcodedUsers.firstWhere(
        (user) => user['Email'] == email && user['Password'] == password,
        orElse: () => {},
      );

      if (user.isEmpty) {
        return {'success': false, 'error': 'Invalid email or password'};
      }

      if (user['Status'] == 'pending') {
        return {
          'success': false,
          'error':
              'Your account is pending approval. Please wait for admin approval.'
        };
      }

      if (user['Status'] == 'rejected') {
        return {
          'success': false,
          'error': 'Your account has been rejected. Please contact support.'
        };
      }

      if (user['IsActive'] != true) {
        return {'success': false, 'error': 'Account is deactivated'};
      }

      await _storage.write(
          key: 'auth_token', value: 'hardcoded_token_${user['UserID']}');
      _currentUserEmail = email;

      final loggedInUser = User.fromJson(user);
      return {
        'success': true,
        'data': loggedInUser,
        'token': 'hardcoded_token_${user['UserID']}'
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    _currentUserEmail = null;
  }

  Future<bool> isLoggedIn() async {
    String? token = await _storage.read(key: 'auth_token');
    return token != null && token.startsWith('hardcoded_token_');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<String?> getUserEmail() async {
    return _currentUserEmail;
  }

  Future<String?> getUserRole() async {
    if (_currentUserEmail == null) return null;
    final user = _hardcodedUsers.firstWhere(
      (u) => u['Email'] == _currentUserEmail,
      orElse: () => {},
    );
    return user['Role'];
  }

  // ========== USER MANAGEMENT METHODS ==========

  Future<List<User>> getPendingUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return _hardcodedUsers
        .where((u) => u['Status'] == 'pending')
        .map((u) => User.fromJson(u))
        .toList();
  }

  Future<List<User>> getAllUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return _hardcodedUsers.map((u) => User.fromJson(u)).toList();
  }

  Future<Map<String, dynamic>> approveUser(int userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _hardcodedUsers.indexWhere((u) => u['UserID'] == userId);
    if (index != -1) {
      _hardcodedUsers[index]['Status'] = 'approved';
      _hardcodedUsers[index]['ApprovedAt'] = DateTime.now().toIso8601String();
      return {'success': true, 'message': 'User approved successfully'};
    }
    return {'success': false, 'message': 'User not found'};
  }

  Future<Map<String, dynamic>> rejectUser(int userId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _hardcodedUsers.indexWhere((u) => u['UserID'] == userId);
    if (index != -1) {
      _hardcodedUsers[index]['Status'] = 'rejected';
      _hardcodedUsers[index]['RejectionReason'] = reason;
      return {'success': true, 'message': 'User rejected successfully'};
    }
    return {'success': false, 'message': 'User not found'};
  }

  // ========== DASHBOARD METHODS ==========

  Future<Map<String, dynamic>> getDashboardStats() async {
    await Future.delayed(const Duration(milliseconds: 500));

    return {
      'totalOrders': _hardcodedOrders.length,
      'pendingOrders':
          _hardcodedOrders.where((o) => o.status == 'Pending').length,
      'totalQuotations': _hardcodedQuotations.length,
      'totalInvoices': _hardcodedInvoices.length,
      'totalRevenue':
          _hardcodedInvoices.fold(0.0, (sum, inv) => sum + inv.paidAmount),
      'overdueInvoices':
          _hardcodedInvoices.where((inv) => inv.isOverdue).length,
      'pendingUsers':
          _hardcodedUsers.where((u) => u['Status'] == 'pending').length,
    };
  }

  // ========== ORDERS METHODS ==========

  Future<List<Order>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_hardcodedOrders);
  }

  Future<Order?> getOrder(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _hardcodedOrders.firstWhere((order) => order.orderId == id);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> orderData) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final newOrder = Order(
      orderId: _hardcodedOrders.length + 1,
      orderNumber:
          'ORD-2024-${(_hardcodedOrders.length + 1).toString().padLeft(3, '0')}',
      clientId: _hardcodedOrders.length + 1,
      clientName: orderData['ClientName'] ?? 'New Client',
      containerId: _hardcodedOrders.length + 1,
      containerNumber: orderData['ContainerNumber'] ??
          'CONT-00${_hardcodedOrders.length + 1}',
      blId: _hardcodedOrders.length + 1,
      blNumber: 'BL-2024-00${_hardcodedOrders.length + 1}',
      shippingLineId: 1,
      shippingLine: 'Standard Line',
      status: orderData['Status'] ?? 'Pending',
      createdAt: DateTime.now(),
      expectedDate: DateTime.now().add(const Duration(days: 7)),
      totalAmount: (orderData['TotalAmount'] ?? 0).toDouble(),
      description: orderData['Description'],
    );

    _hardcodedOrders.add(newOrder);
    return {'success': true, 'data': newOrder};
  }

  Future<Map<String, dynamic>> updateOrderStatus(
      int orderId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index =
        _hardcodedOrders.indexWhere((order) => order.orderId == orderId);
    if (index != -1) {
      final updatedOrder = Order(
        orderId: _hardcodedOrders[index].orderId,
        orderNumber: _hardcodedOrders[index].orderNumber,
        clientId: _hardcodedOrders[index].clientId,
        clientName: _hardcodedOrders[index].clientName,
        containerId: _hardcodedOrders[index].containerId,
        containerNumber: _hardcodedOrders[index].containerNumber,
        blId: _hardcodedOrders[index].blId,
        blNumber: _hardcodedOrders[index].blNumber,
        shippingLineId: _hardcodedOrders[index].shippingLineId,
        shippingLine: _hardcodedOrders[index].shippingLine,
        status: status,
        createdAt: _hardcodedOrders[index].createdAt,
        expectedDate: _hardcodedOrders[index].expectedDate,
        totalAmount: _hardcodedOrders[index].totalAmount,
        description: _hardcodedOrders[index].description,
      );
      _hardcodedOrders[index] = updatedOrder;
    }
    return {'success': true};
  }

  // ========== QUOTATIONS METHODS ==========

  Future<List<Quotation>> getQuotations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_hardcodedQuotations);
  }

  Future<Quotation?> getQuotation(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _hardcodedQuotations.firstWhere((q) => q.quotationId == id);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createQuotation(
      Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final newQuotation = Quotation(
      quotationId: _hardcodedQuotations.length + 1,
      referenceNo:
          'Q-2024-${(_hardcodedQuotations.length + 1).toString().padLeft(3, '0')}',
      quotationDate: DateTime.now(),
      clientId: _hardcodedQuotations.length + 1,
      clientName: data['ClientName'] ?? 'New Client',
      containerId: _hardcodedQuotations.length + 1,
      containerNumber: data['ContainerNumber'] ??
          'CONT-00${_hardcodedQuotations.length + 1}',
      description: data['Description'],
      totalAmount: (data['TotalAmount'] ?? 0).toDouble(),
      status: data['Status'] ?? 'Draft',
      validUntil: DateTime.now().add(const Duration(days: 30)),
      items: [],
      createdAt: DateTime.now(),
    );

    _hardcodedQuotations.add(newQuotation);
    return {'success': true, 'data': newQuotation};
  }

  Future<Map<String, dynamic>> updateQuotationStatus(
      int quotationId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index =
        _hardcodedQuotations.indexWhere((q) => q.quotationId == quotationId);
    if (index != -1) {
      final updatedQuotation = Quotation(
        quotationId: _hardcodedQuotations[index].quotationId,
        referenceNo: _hardcodedQuotations[index].referenceNo,
        quotationDate: _hardcodedQuotations[index].quotationDate,
        clientId: _hardcodedQuotations[index].clientId,
        clientName: _hardcodedQuotations[index].clientName,
        containerId: _hardcodedQuotations[index].containerId,
        containerNumber: _hardcodedQuotations[index].containerNumber,
        description: _hardcodedQuotations[index].description,
        totalAmount: _hardcodedQuotations[index].totalAmount,
        status: status,
        validUntil: _hardcodedQuotations[index].validUntil,
        items: _hardcodedQuotations[index].items,
        createdAt: _hardcodedQuotations[index].createdAt,
      );
      _hardcodedQuotations[index] = updatedQuotation;
    }
    return {'success': true};
  }

  // ========== INVOICES METHODS ==========

  Future<List<Invoice>> getInvoices() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_hardcodedInvoices);
  }

  Future<Invoice?> getInvoice(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _hardcodedInvoices.firstWhere((inv) => inv.invoiceId == id);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final newInvoice = Invoice(
      invoiceId: _hardcodedInvoices.length + 1,
      invoiceNo:
          'INV-2024-${(_hardcodedInvoices.length + 1).toString().padLeft(3, '0')}',
      invoiceDate: DateTime.now(),
      quotationId: null,
      quotationRef: null,
      clientId: _hardcodedInvoices.length + 1,
      clientName: data['ClientName'] ?? 'New Client',
      containerId: _hardcodedInvoices.length + 1,
      containerNumber:
          data['ContainerNumber'] ?? 'CONT-00${_hardcodedInvoices.length + 1}',
      description: data['Description'],
      subTotal: (data['SubTotal'] ?? 0).toDouble(),
      taxAmount: (data['TaxAmount'] ?? 0).toDouble(),
      discount: (data['Discount'] ?? 0).toDouble(),
      totalAmount: (data['TotalAmount'] ?? 0).toDouble(),
      status: 'Pending',
      dueDate: DateTime.now().add(const Duration(days: 15)),
      paymentTerms: data['PaymentTerms'] ?? 'Net 30',
      notes: null,
      items: [],
      createdAt: DateTime.now(),
      paidAmount: 0.00,
    );

    _hardcodedInvoices.add(newInvoice);
    return {'success': true, 'data': newInvoice};
  }

  Future<Map<String, dynamic>> updateInvoiceStatus(
      int invoiceId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index =
        _hardcodedInvoices.indexWhere((inv) => inv.invoiceId == invoiceId);
    if (index != -1) {
      final updatedInvoice = Invoice(
        invoiceId: _hardcodedInvoices[index].invoiceId,
        invoiceNo: _hardcodedInvoices[index].invoiceNo,
        invoiceDate: _hardcodedInvoices[index].invoiceDate,
        quotationId: _hardcodedInvoices[index].quotationId,
        quotationRef: _hardcodedInvoices[index].quotationRef,
        clientId: _hardcodedInvoices[index].clientId,
        clientName: _hardcodedInvoices[index].clientName,
        containerId: _hardcodedInvoices[index].containerId,
        containerNumber: _hardcodedInvoices[index].containerNumber,
        description: _hardcodedInvoices[index].description,
        subTotal: _hardcodedInvoices[index].subTotal,
        taxAmount: _hardcodedInvoices[index].taxAmount,
        discount: _hardcodedInvoices[index].discount,
        totalAmount: _hardcodedInvoices[index].totalAmount,
        status: status,
        dueDate: _hardcodedInvoices[index].dueDate,
        paymentTerms: _hardcodedInvoices[index].paymentTerms,
        notes: _hardcodedInvoices[index].notes,
        items: _hardcodedInvoices[index].items,
        createdAt: _hardcodedInvoices[index].createdAt,
        paidAmount: _hardcodedInvoices[index].paidAmount,
      );
      _hardcodedInvoices[index] = updatedInvoice;
    }
    return {'success': true};
  }

  // ========== RECEIPTS METHODS ==========

  Future<List<Receipt>> getReceipts([int? invoiceId]) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (invoiceId != null) {
      return _hardcodedReceipts.where((r) => r.invoiceId == invoiceId).toList();
    }
    return List.from(_hardcodedReceipts);
  }

  Future<Map<String, dynamic>> createReceipt(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final invoiceId = data['InvoiceID'] as int;
    final amount = (data['Amount'] as num).toDouble();

    final invoiceIndex =
        _hardcodedInvoices.indexWhere((inv) => inv.invoiceId == invoiceId);
    if (invoiceIndex != -1) {
      final invoice = _hardcodedInvoices[invoiceIndex];
      final newPaidAmount = invoice.paidAmount + amount;
      final newStatus =
          newPaidAmount >= invoice.totalAmount ? 'Paid' : 'Partial';

      final updatedInvoice = Invoice(
        invoiceId: invoice.invoiceId,
        invoiceNo: invoice.invoiceNo,
        invoiceDate: invoice.invoiceDate,
        quotationId: invoice.quotationId,
        quotationRef: invoice.quotationRef,
        clientId: invoice.clientId,
        clientName: invoice.clientName,
        containerId: invoice.containerId,
        containerNumber: invoice.containerNumber,
        description: invoice.description,
        subTotal: invoice.subTotal,
        taxAmount: invoice.taxAmount,
        discount: invoice.discount,
        totalAmount: invoice.totalAmount,
        status: newStatus,
        dueDate: invoice.dueDate,
        paymentTerms: invoice.paymentTerms,
        notes: invoice.notes,
        items: invoice.items,
        createdAt: invoice.createdAt,
        paidAmount: newPaidAmount,
      );
      _hardcodedInvoices[invoiceIndex] = updatedInvoice;
    }

    final newReceipt = Receipt(
      receiptId: _hardcodedReceipts.length + 1,
      invoiceId: invoiceId,
      invoiceNo: data['InvoiceNo'] ?? 'INV-00$invoiceId',
      amount: amount,
      receiptDate: DateTime.now(),
      referenceNo:
          data['ReferenceNo'] ?? 'REF-${_hardcodedReceipts.length + 1}',
      paymentMode: data['PaymentMode'] ?? 'Cash',
      status: 'Completed',
      notes: data['Notes'],
      createdAt: DateTime.now(),
    );

    _hardcodedReceipts.add(newReceipt);
    return {'success': true, 'data': newReceipt};
  }

  // ========== EXPENSES METHODS ==========

  Future<List<Map<String, dynamic>>> getExpenses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_hardcodedExpenses);
  }

  Future<Map<String, dynamic>> addExpense(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final newExpense = {
      'id': _hardcodedExpenses.length + 1,
      'description': data['Description'],
      'amount': data['Amount'],
      'category': data['Category'],
      'date': DateTime.now(),
    };

    _hardcodedExpenses.add(newExpense);
    return {'success': true, 'data': newExpense};
  }
}
