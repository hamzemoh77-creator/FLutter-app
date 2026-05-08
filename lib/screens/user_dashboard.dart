import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'orders_screen.dart';
import 'quotations_screen.dart';
import 'invoices_screen.dart';
import 'receipts_screen.dart';
import 'expenses_screen.dart';
import 'profile_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final ApiService _apiService = ApiService();
  int _selectedIndex = 0;
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  final List<Widget> _screens = [
    const UserHomeScreen(),
    const OrdersScreen(),
    const QuotationsScreen(),
    const InvoicesScreen(),
    const ReceiptsScreen(),
    const ExpensesScreen(),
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
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    var stats = await _apiService.getUserStats();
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

// User Home Screen (Dashboard)
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    var stats = await _apiService.getUserStats();
    var email = await _apiService.getUserEmail();
    setState(() {
      _stats = stats;
      _userName = email?.split('@').first ?? 'User';
      _isLoading = false;
    });
  }

  void _showRequestQuotationDialog() {
    final descriptionController = TextEditingController();
    final containerTypeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Request Quotation'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: containerTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Container Type/Size',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Shipment Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Quotation request sent! Our team will contact you soon.'),
                      backgroundColor: Colors.green),
                );
              },
              child: const Text('Submit Request'),
            ),
          ],
        );
      },
    );
  }

  void _showMakePaymentDialog() {
    final amountController = TextEditingController();
    String selectedInvoice = 'INV-2024-001';
    final List<String> invoices = [
      'INV-2024-001 - 16,000 SAR',
      'INV-2024-002 - 9,625 SAR',
      'INV-2024-003 - 23,530 SAR'
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Make Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedInvoice,
                  items: invoices.map((inv) {
                    return DropdownMenuItem(value: inv, child: Text(inv));
                  }).toList(),
                  onChanged: (value) => selectedInvoice = value!,
                  decoration: const InputDecoration(
                    labelText: 'Select Invoice',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                    prefixText: 'SAR ',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Payment initiated! You will be redirected to payment gateway.'),
                      backgroundColor: Colors.green),
                );
              },
              child: const Text('Pay Now'),
            ),
          ],
        );
      },
    );
  }

  void _showTrackShipmentDialog() {
    final trackingNumberController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Track Shipment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: trackingNumberController,
                decoration: const InputDecoration(
                  labelText: 'Order / BL Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.local_shipping),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          'Enter your order number or BL number to track your shipment status',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (trackingNumberController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter tracking number'),
                        backgroundColor: Colors.red),
                  );
                  return;
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'Tracking: ${trackingNumberController.text} - In Transit'),
                      backgroundColor: Colors.blue),
                );
              },
              child: const Text('Track'),
            ),
          ],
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
        title: Text('My Dashboard',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue.shade700,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Welcome Card
                    Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const Icon(Icons.person,
                                size: 50, color: Colors.blue),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Welcome, $_userName!',
                                      style: GoogleFonts.poppins(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(
                                      'Track your shipments and manage your clearances',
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

                    // User Statistics
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: [
                        _buildStatCard('My Orders', _stats['userOrders'] ?? 0,
                            Icons.inventory, Colors.blue),
                        _buildStatCard(
                            'My Quotations',
                            _stats['userQuotations'] ?? 0,
                            Icons.request_quote,
                            Colors.purple),
                        _buildStatCard(
                            'My Invoices',
                            _stats['userInvoices'] ?? 0,
                            Icons.receipt,
                            Colors.green),
                        _buildStatCard(
                            'Pending Payments',
                            _stats['userPending'] ?? 0,
                            Icons.warning,
                            Colors.orange),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // User Actions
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
                                child: Icon(Icons.request_quote,
                                    color: Colors.blue.shade700)),
                            title: const Text('Request New Quotation'),
                            subtitle:
                                const Text('Get a quote for your shipment'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showRequestQuotationDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.payment,
                                    color: Colors.green.shade700)),
                            title: const Text('Make a Payment'),
                            subtitle:
                                const Text('Pay your outstanding invoices'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showMakePaymentDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.track_changes,
                                    color: Colors.orange.shade700)),
                            title: const Text('Track Shipment'),
                            subtitle: const Text('Track your container status'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: _showTrackShipmentDialog,
                          ),
                          const Divider(),
                          ListTile(
                            leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.purple.shade100,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.support_agent,
                                    color: Colors.purple.shade700)),
                            title: const Text('Contact Support'),
                            subtitle:
                                const Text('Get help from our support team'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Contact support at: support@clearance.com'),
                                    backgroundColor: Colors.purple),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Recent Activity
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recent Activity',
                                style: GoogleFonts.poppins(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            _buildActivityItem(Icons.receipt,
                                'Invoice INV-2024-001', 'Paid', Colors.green),
                            _buildActivityItem(
                                Icons.request_quote,
                                'Quotation Q-2024-001',
                                'Approved',
                                Colors.blue),
                            _buildActivityItem(
                                Icons.inventory,
                                'Order ORD-2024-002',
                                'In Progress',
                                Colors.orange),
                            _buildActivityItem(Icons.payment,
                                'Payment #REC-002', 'Completed', Colors.green),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildActivityItem(
      IconData icon, String title, String status, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 20, color: statusColor)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Text(status,
                  style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
