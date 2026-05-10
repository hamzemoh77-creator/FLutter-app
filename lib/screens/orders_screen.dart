import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ApiService _apiService = ApiService();

  List<Order> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);

    var orders = await _apiService.getOrders();

    setState(() {
      _orders = orders;
      _isLoading = false;
    });
  }

  Future<void> _showCreateOrderDialog() async {
    final clientController = TextEditingController();
    final blidController = TextEditingController();
    final containerController = TextEditingController();
    final shippingLineController = TextEditingController();
    final orderDateController = TextEditingController(
      text: DateTime.now().toString().split(' ')[0],
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0F1F46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// TITLE
                  const Row(
                    children: [
                      Icon(Icons.description, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        "Create Order",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  /// CLIENT ID
                  _buildInput(
                    controller: clientController,
                    label: "ClientID",
                  ),

                  const SizedBox(height: 15),

                  /// BLID
                  _buildInput(
                    controller: blidController,
                    label: "BLID",
                  ),

                  const SizedBox(height: 15),

                  /// CONTAINER ID
                  _buildInput(
                    controller: containerController,
                    label: "ContainerID",
                  ),

                  const SizedBox(height: 15),

                  /// SHIPPING LINE ID
                  _buildInput(
                    controller: shippingLineController,
                    label: "ShippingLineID",
                  ),

                  const SizedBox(height: 15),

                  /// ORDER DATE
                  TextField(
                    controller: orderDateController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "OrderDate",
                      labelStyle: const TextStyle(color: Colors.white70),
                      suffixIcon: const Icon(
                        Icons.calendar_today,
                        color: Colors.white70,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF1B2E5B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// BUTTONS
                  Row(
                    children: [
                      /// SAVE BUTTON
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final result = await _apiService.createOrder({
                              "ClientID": clientController.text,
                              "BLID": blidController.text,
                              "ContainerID": containerController.text,
                              "ShippingLineID": shippingLineController.text,
                              "OrderDate": orderDateController.text,
                            });

                            Navigator.pop(context);

                            if (result['success']) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Order created successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              _loadOrders();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: ${result['error']}'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.save),
                          label: const Text("Save"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      /// CANCEL BUTTON
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text("Back"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF1B2E5B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08152F),
      appBar: AppBar(
        title: const Text("Orders"),
        backgroundColor: const Color(0xFF0F1F46),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _orders.isEmpty
              ? const Center(
                  child: Text(
                    "No Orders Found",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];

                    return Card(
                      color: const Color(0xFF142850),
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        title: Text(
                          order.orderNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text(
                              "Client: ${order.clientName}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              "Container: ${order.containerNumber}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              order.formattedDate,
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                        trailing: Text(
                          order.getStatusText(),
                          style: TextStyle(
                            color: order.getStatusColor(),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOrderDialog,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.add),
      ),
    );
  }
}
