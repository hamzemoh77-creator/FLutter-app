import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/receipt.dart';

class ReceiptsScreen extends StatefulWidget {
  final int? invoiceId;

  const ReceiptsScreen({super.key, this.invoiceId});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  final ApiService _apiService = ApiService();
  List<Receipt> _receipts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    setState(() => _isLoading = true);

    if (widget.invoiceId != null) {
      var receipts = await _apiService.getReceipts(widget.invoiceId!);
      setState(() {
        _receipts = receipts;
        _isLoading = false;
      });
    } else {
      var receipts = await _apiService.getReceipts();
      setState(() {
        _receipts = receipts;
        _isLoading = false;
      });
    }
  }

  void _showReceiptDetails(Receipt receipt) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Receipt Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Receipt #', receipt.receiptId.toString()),
              const SizedBox(height: 8),
              _buildDetailRow('Invoice', receipt.invoiceNo),
              const SizedBox(height: 8),
              _buildDetailRow('Amount', receipt.formattedAmount),
              const SizedBox(height: 8),
              _buildDetailRow('Payment Mode', receipt.paymentMode),
              const SizedBox(height: 8),
              _buildDetailRow('Date', receipt.formattedDate),
              const SizedBox(height: 8),
              _buildDetailRow('Reference',
                  receipt.referenceNo.isNotEmpty ? receipt.referenceNo : 'N/A'),
              if (receipt.notes != null) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Notes', receipt.notes!),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.invoiceId != null ? 'Payment History' : 'All Receipts'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReceipts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _receipts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt,
                          size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No receipts found',
                        style: TextStyle(
                            fontSize: 18, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.invoiceId != null
                            ? 'No payments recorded for this invoice'
                            : 'No payment records available',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _receipts.length,
                  itemBuilder: (context, index) {
                    final receipt = _receipts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () => _showReceiptDetails(receipt),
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
                                    child: Text(
                                      receipt.referenceNo.isNotEmpty
                                          ? receipt.referenceNo
                                          : 'Receipt #${receipt.receiptId}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: receipt
                                          .getStatusColor()
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      receipt.getStatusText(),
                                      style: TextStyle(
                                          color: receipt.getStatusColor(),
                                          fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Invoice: ${receipt.invoiceNo}',
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.payment,
                                          size: 16,
                                          color: Colors.green.shade600),
                                      const SizedBox(width: 4),
                                      Text(receipt.paymentMode),
                                    ],
                                  ),
                                  Text(
                                    receipt.formattedAmount,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.green),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(receipt.formattedDate,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
