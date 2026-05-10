import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'orders_screen.dart';
import 'quotations_screen.dart';
import 'invoices_screen.dart';
import 'receipts_screen.dart';
import 'expenses_screen.dart';
import 'admin_panel_screen.dart';
import 'profile_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _apiService = ApiService();
  int _selectedIndex = 0;
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  final List<Widget> _screens = [
    const AdminHomeScreen(),
    const OrdersScreen(),
    // const QuotationsScreen(),
    const InvoicesScreen(),
    const ReceiptsScreen(),
    const ExpensesScreen(),
    const AdminPanelScreen(),
    ProfileScreen(),
  ];

  final List<BottomNavigationBarItem> _navItems = const [
    BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Orders'),
    BottomNavigationBarItem(
        icon: Icon(Icons.request_quote), label: 'Quotations'),
    BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Invoices'),
    BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Receipts'),
    BottomNavigationBarItem(icon: Icon(Icons.money_off), label: 'Expenses'),
    BottomNavigationBarItem(
        icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    var stats = await _apiService.getDashboardStats();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        items: _navItems,
      ),
    );
  }
}

// Admin Home Screen (Dashboard)
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    var stats = await _apiService.getDashboardStats();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  void _showCreateOrderDialog() {
    final clientNameController = TextEditingController();
    final containerNumberController = TextEditingController();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedStatus = 'Pending';

    final List<String> statuses = [
      'Pending',
      'In Progress',
      'Completed',
      'Cancelled'
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create New Order'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: clientNameController,
                  decoration: const InputDecoration(
                    labelText: 'Client Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: containerNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Container Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Amount',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                    prefixText: 'SAR ',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  items: statuses.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) => selectedStatus = value!,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (clientNameController.text.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please fill all fields'),
                        backgroundColor: Colors.red),
                  );
                  return;
                }
                final result = await _apiService.createOrder({
                  'ClientName': clientNameController.text,
                  'ContainerNumber': containerNumberController.text,
                  'TotalAmount': amount,
                  'Description': descriptionController.text,
                  'Status': selectedStatus,
                });
                Navigator.pop(context);
                if (result['success']) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Order created successfully!'),
                        backgroundColor: Colors.green),
                  );
                  _loadStats();
                }
              },
              child: const Text('Create Order'),
            ),
          ],
        );
      },
    );
  }

  void _showCreateQuotationDialog() {
    final clientNameController = TextEditingController();
    final containerNumberController = TextEditingController();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedStatus = 'Draft';

    final List<String> statuses = ['Draft', 'Sent', 'Approved', 'Rejected'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create New Quotation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: clientNameController,
                  decoration: const InputDecoration(
                    labelText: 'Client Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: containerNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Container Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Amount',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                    prefixText: 'SAR ',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  items: statuses.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) => selectedStatus = value!,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (clientNameController.text.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please fill all fields'),
                        backgroundColor: Colors.red),
                  );
                  return;
                }
                final result = await _apiService.createQuotation({
                  'ClientName': clientNameController.text,
                  'ContainerNumber': containerNumberController.text,
                  'TotalAmount': amount,
                  'Description': descriptionController.text,
                  'Status': selectedStatus,
                });
                Navigator.pop(context);
                if (result['success']) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Quotation created successfully!'),
                        backgroundColor: Colors.green),
                  );
                  _loadStats();
                }
              },
              child: const Text('Create Quotation'),
            ),
          ],
        );
      },
    );
  }

  void _showCreateInvoiceDialog() {
    final clientNameController = TextEditingController();
    final containerNumberController = TextEditingController();
    final subTotalController = TextEditingController();
    final descriptionController = TextEditingController();
    final discountController = TextEditingController();
    double taxAmount = 0, totalAmount = 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Create New Invoice'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: clientNameController,
                      decoration: const InputDecoration(
                          labelText: 'Client Name',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: containerNumberController,
                      decoration: const InputDecoration(
                          labelText: 'Container Number',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subTotalController,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final subTotal = double.tryParse(value) ?? 0;
                        taxAmount = subTotal * 0.10;
                        totalAmount = subTotal +
                            taxAmount -
                            (double.tryParse(discountController.text) ?? 0);
                        setStateDialog(() {});
                      },
                      decoration: const InputDecoration(
                          labelText: 'Sub Total',
                          border: OutlineInputBorder(),
                          prefixText: 'SAR '),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: discountController,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final subTotal =
                            double.tryParse(subTotalController.text) ?? 0;
                        final discount = double.tryParse(value) ?? 0;
                        taxAmount = subTotal * 0.10;
                        totalAmount = subTotal + taxAmount - discount;
                        setStateDialog(() {});
                      },
                      decoration: const InputDecoration(
                          labelText: 'Discount',
                          border: OutlineInputBorder(),
                          prefixText: 'SAR '),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Tax (10%):'),
                                Text('${taxAmount.toStringAsFixed(2)} SAR')
                              ]),
                          const SizedBox(height: 8),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total:',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                Text('${totalAmount.toStringAsFixed(2)} SAR',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green))
                              ]),
                        ],
                      ),
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder()),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final subTotal =
                        double.tryParse(subTotalController.text) ?? 0;
                    if (clientNameController.text.isEmpty || subTotal <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill all fields'),
                            backgroundColor: Colors.red),
                      );
                      return;
                    }
                    final result = await _apiService.createInvoice({
                      'ClientName': clientNameController.text,
                      'ContainerNumber': containerNumberController.text,
                      'SubTotal': subTotal,
                      'TaxAmount': taxAmount,
                      'Discount': double.tryParse(discountController.text) ?? 0,
                      'TotalAmount': totalAmount,
                      'Description': descriptionController.text,
                    });
                    Navigator.pop(context);
                    if (result['success']) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Invoice created successfully!'),
                            backgroundColor: Colors.green),
                      );
                      _loadStats();
                    }
                  },
                  child: const Text('Create Invoice'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, dynamic value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 10),
            Text(title,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center),
            const SizedBox(height: 5),
            Text(value.toString(),
                style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue.shade700,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadStats),
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Admin Welcome Card
                    Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const Icon(Icons.admin_panel_settings,
                                size: 50, color: Colors.blue),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Admin Control Panel',
                                      style: GoogleFonts.poppins(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text('You have full control over the system',
                                      style: TextStyle(
                                          color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Statistics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: [
                        _buildStatCard(
                            'Total Orders',
                            _stats['totalOrders'] ?? 0,
                            Icons.inventory,
                            Colors.blue),
                        _buildStatCard(
                            'Pending Orders',
                            _stats['pendingOrders'] ?? 0,
                            Icons.pending_actions,
                            Colors.orange),
                        _buildStatCard(
                            'Total Quotations',
                            _stats['totalQuotations'] ?? 0,
                            Icons.request_quote,
                            Colors.purple),
                        _buildStatCard(
                            'Total Invoices',
                            _stats['totalInvoices'] ?? 0,
                            Icons.receipt,
                            Colors.green),
                        _buildStatCard(
                            'Total Revenue',
                            '${(_stats['totalRevenue'] ?? 0).toStringAsFixed(2)} SAR',
                            Icons.attach_money,
                            Colors.teal),
                        _buildStatCard(
                            'Overdue Invoices',
                            _stats['overdueInvoices'] ?? 0,
                            Icons.warning,
                            Colors.red),
                        _buildStatCard(
                            'Registered Users',
                            _stats['totalUsers'] ?? 6,
                            Icons.people,
                            Colors.indigo),
                        _buildStatCard(
                            'Pending Approvals',
                            _stats['pendingUsers'] ?? 0,
                            Icons.pending,
                            Colors.orange),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Admin Actions Card
                    Card(
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Quick Actions',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.add,
                                    color: Colors.blue.shade700)),
                            title: const Text('Create New Order'),
                            subtitle: const Text('Add a new shipment order'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showCreateOrderDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.request_quote,
                                    color: Colors.green.shade700)),
                            title: const Text('Create New Quotation'),
                            subtitle:
                                const Text('Generate a quotation for client'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showCreateQuotationDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.receipt,
                                    color: Colors.orange.shade700)),
                            title: const Text('Create New Invoice'),
                            subtitle:
                                const Text('Generate invoice for services'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showCreateInvoiceDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.purple.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.people,
                                    color: Colors.purple.shade700)),
                            title: const Text('Manage Users'),
                            subtitle: const Text(
                                'Approve or reject user registrations'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () {
                              // Navigate to admin panel
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
