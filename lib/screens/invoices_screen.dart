import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/invoice.dart';
import '../models/receipt.dart';
import 'receipts_screen.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final ApiService _apiService = ApiService();
  List<Invoice> _invoices = [];
  bool _isLoading = true;
  String _filterStatus = 'All';
  final List<String> _statusFilters = [
    'All',
    'Pending',
    'Partial',
    'Paid',
    'Overdue'
  ];

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() => _isLoading = true);
    var invoices = await _apiService.getInvoices();
    setState(() {
      _invoices = invoices;
      _isLoading = false;
    });
  }

  List<Invoice> get _filteredInvoices {
    if (_filterStatus == 'All') return _invoices;
    if (_filterStatus == 'Overdue') {
      return _invoices.where((inv) => inv.isOverdue).toList();
    }
    return _invoices.where((inv) => inv.status == _filterStatus).toList();
  }

  Future<void> _showCreateInvoiceDialog() async {
    final clientNameController = TextEditingController();
    final containerNumberController = TextEditingController();
    final subTotalController = TextEditingController();
    final descriptionController = TextEditingController();
    final discountController = TextEditingController();

    double taxAmount = 0;
    double totalAmount = 0;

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
                        prefixIcon: Icon(Icons.attach_money),
                        prefixText: 'SAR ',
                      ),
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
                        prefixIcon: Icon(Icons.local_offer),
                        prefixText: 'SAR ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          _buildCalcRow('Tax (10%)', taxAmount),
                          const SizedBox(height: 8),
                          _buildCalcRow('Total Amount', totalAmount,
                              isBold: true),
                        ],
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
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final subTotal =
                        double.tryParse(subTotalController.text) ?? 0;

                    if (clientNameController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please enter client name'),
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
                      'PaymentTerms': 'Net 30',
                    });

                    Navigator.pop(context);

                    if (result['success']) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Invoice created successfully!'),
                            backgroundColor: Colors.green),
                      );
                      _loadInvoices();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Failed: ${result['error']}'),
                            backgroundColor: Colors.red),
                      );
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

  Widget _buildCalcRow(String label, double amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(
          '${amount.toStringAsFixed(2)} SAR',
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 16 : 14,
            color: isBold ? Colors.green : null,
          ),
        ),
      ],
    );
  }

  void _showPaymentDialog(Invoice invoice) {
    final amountController = TextEditingController();
    final referenceController = TextEditingController();
    String selectedPaymentMode = 'Cash';
    final List<String> paymentModes = [
      'Cash',
      'Bank Transfer',
      'Zaad',
      'Cheque',
      'Credit Card'
    ];

    double remainingAmount = invoice.getRemainingAmount();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Make Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Invoice Total:'),
                      Text(invoice.formattedTotal,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Remaining:'),
                      Text(
                        invoice.formattedRemaining,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedPaymentMode,
                  items: paymentModes.map((mode) {
                    return DropdownMenuItem(value: mode, child: Text(mode));
                  }).toList(),
                  onChanged: (value) => selectedPaymentMode = value!,
                  decoration: const InputDecoration(
                    labelText: 'Payment Mode',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'SAR ',
                    border: const OutlineInputBorder(),
                    helperText:
                        'Max: ${remainingAmount.toStringAsFixed(2)} SAR',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: referenceController,
                  decoration: const InputDecoration(
                    labelText: 'Reference Number (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter a valid amount'),
                        backgroundColor: Colors.red),
                  );
                  return;
                }
                if (amount > remainingAmount) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Amount cannot exceed ${remainingAmount.toStringAsFixed(2)} SAR'),
                        backgroundColor: Colors.red),
                  );
                  return;
                }

                Navigator.pop(context);

                final result = await _apiService.createReceipt({
                  'InvoiceID': invoice.invoiceId,
                  'InvoiceNo': invoice.invoiceNo,
                  'Amount': amount,
                  'ReferenceNo': referenceController.text,
                  'PaymentMode': selectedPaymentMode,
                });

                if (result['success']) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Payment successful!'),
                        backgroundColor: Colors.green),
                  );
                  _loadInvoices();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Payment failed: ${result['error']}'),
                        backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Pay Now'),
            ),
          ],
        );
      },
    );
  }

  void _showInvoiceDetails(Invoice invoice) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Icon(Icons.receipt,
                        size: 50, color: Colors.blue.shade700),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      invoice.invoiceNo,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        _buildDetailRow(
                            'Invoice Date', _formatDate(invoice.invoiceDate)),
                        _buildDetailRow(
                            'Due Date', _formatDate(invoice.dueDate)),
                        if (invoice.isOverdue)
                          _buildDetailRow('Status', 'OVERDUE', isWarning: true),
                        const Divider(),
                        _buildDetailRow('Client', invoice.clientName),
                        _buildDetailRow('Container', invoice.containerNumber),
                        if (invoice.quotationRef != null)
                          _buildDetailRow('Quotation', invoice.quotationRef!),
                        _buildDetailRow('Payment Terms', invoice.paymentTerms),
                        const Divider(),
                        _buildDetailRow('Sub Total', invoice.formattedSubTotal),
                        _buildDetailRow('Tax (10%)', invoice.formattedTax),
                        _buildDetailRow('Discount', invoice.formattedDiscount),
                        const Divider(),
                        _buildDetailRow('Total', invoice.formattedTotal,
                            isBold: true),
                        if (invoice.paidAmount > 0) ...[
                          _buildDetailRow('Paid Amount', invoice.formattedPaid),
                          _buildDetailRow(
                              'Remaining', invoice.formattedRemaining,
                              isWarning: invoice.getRemainingAmount() > 0),
                        ],
                        if (invoice.notes != null) ...[
                          const SizedBox(height: 16),
                          const Text('Notes',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(invoice.notes!),
                        ],
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: invoice.getRemainingAmount() <= 0
                                    ? null
                                    : () {
                                        Navigator.pop(context);
                                        _showPaymentDialog(invoice);
                                      },
                                icon: const Icon(Icons.payment),
                                label: Text(invoice.getRemainingAmount() <= 0
                                    ? 'Fully Paid'
                                    : 'Make Payment'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      invoice.getRemainingAmount() <= 0
                                          ? Colors.green
                                          : Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => ReceiptsScreen(
                                            invoiceId: invoice.invoiceId)),
                                  );
                                },
                                icon: const Icon(Icons.history),
                                label: const Text('History'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, bool isWarning = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 16 : 14,
                color: isWarning ? Colors.red : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadInvoices),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _statusFilters.length,
              itemBuilder: (context, index) {
                String filter = _statusFilters[index];
                bool isSelected = _filterStatus == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) =>
                        setState(() => _filterStatus = filter),
                    backgroundColor: Colors.white,
                    selectedColor: Colors.blue.shade100,
                    checkmarkColor: Colors.blue.shade700,
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredInvoices.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt,
                          size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('No invoices found',
                          style: TextStyle(
                              fontSize: 18, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Text('Tap + to create your first invoice',
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey.shade500)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredInvoices.length,
                  itemBuilder: (context, index) {
                    final invoice = _filteredInvoices[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () => _showInvoiceDetails(invoice),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      child: Text(invoice.invoiceNo,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: invoice
                                          .getStatusColor()
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(invoice.getStatusText(),
                                        style: TextStyle(
                                            color: invoice.getStatusColor(),
                                            fontSize: 12)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(invoice.clientName,
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                              Text('Container: ${invoice.containerNumber}'),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(invoice.formattedTotal,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  if (invoice.isOverdue)
                                    const Text('OVERDUE',
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold)),
                                ],
                              ),
                              if (invoice.getPaidPercentage() > 0) ...[
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: invoice.getPaidPercentage() / 100,
                                  backgroundColor: Colors.grey.shade200,
                                  color: invoice.getPaidPercentage() >= 100
                                      ? Colors.green
                                      : Colors.orange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                        '${invoice.getPaidPercentage().toStringAsFixed(1)}% Paid'),
                                    Text(
                                        'Remaining: ${invoice.formattedRemaining}'),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateInvoiceDialog,
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }
}
