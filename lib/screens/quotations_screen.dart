// import 'package:flutter/material.dart';
// import '../services/api_service.dart';
// import '../models/quotation.dart';

// class QuotationsScreen extends StatefulWidget {
//   const QuotationsScreen({super.key});

//   @override
//   State<QuotationsScreen> createState() => _QuotationsScreenState();
// }

// class _QuotationsScreenState extends State<QuotationsScreen> {
//   final ApiService _apiService = ApiService();
//   List<Quotation> _quotations = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadQuotations();
//   }

//   Future<void> _loadQuotations() async {
//     setState(() => _isLoading = true);
//     var quotations = await _apiService.getQuotations();
//     setState(() {
//       _quotations = quotations;
//       _isLoading = false;
//     });
//   }

//   Future<void> _showCreateQuotationDialog() async {
//     final clientNameController = TextEditingController();
//     final containerNumberController = TextEditingController();
//     final amountController = TextEditingController();
//     final descriptionController = TextEditingController();
//     String selectedStatus = 'Draft';

//     final List<String> statuses = ['Draft', 'Sent', 'Approved', 'Rejected'];

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('Create New Quotation'),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: clientNameController,
//                   decoration: const InputDecoration(
//                     labelText: 'Client Name',
//                     border: OutlineInputBorder(),
//                     prefixIcon: Icon(Icons.business),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: containerNumberController,
//                   decoration: const InputDecoration(
//                     labelText: 'Container Number',
//                     border: OutlineInputBorder(),
//                     prefixIcon: Icon(Icons.inventory),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: amountController,
//                   keyboardType: TextInputType.number,
//                   decoration: const InputDecoration(
//                     labelText: 'Total Amount',
//                     border: OutlineInputBorder(),
//                     prefixIcon: Icon(Icons.attach_money),
//                     prefixText: 'SAR ',
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 DropdownButtonFormField<String>(
//                   value: selectedStatus,
//                   items: statuses.map((status) {
//                     return DropdownMenuItem(value: status, child: Text(status));
//                   }).toList(),
//                   onChanged: (value) => selectedStatus = value!,
//                   decoration: const InputDecoration(
//                     labelText: 'Status',
//                     border: OutlineInputBorder(),
//                     prefixIcon: Icon(Icons.label),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: descriptionController,
//                   decoration: const InputDecoration(
//                     labelText: 'Description',
//                     border: OutlineInputBorder(),
//                     prefixIcon: Icon(Icons.description),
//                   ),
//                   maxLines: 2,
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 final amount = double.tryParse(amountController.text) ?? 0;

//                 if (clientNameController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                         content: Text('Please enter client name'),
//                         backgroundColor: Colors.red),
//                   );
//                   return;
//                 }

//                 final result = await _apiService.createQuotation({
//                   'ClientName': clientNameController.text,
//                   'ContainerNumber': containerNumberController.text,
//                   'TotalAmount': amount,
//                   'Description': descriptionController.text,
//                   'Status': selectedStatus,
//                 });

//                 Navigator.pop(context);

//                 if (result['success']) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                         content: Text('Quotation created successfully!'),
//                         backgroundColor: Colors.green),
//                   );
//                   _loadQuotations();
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                         content: Text('Failed: ${result['error']}'),
//                         backgroundColor: Colors.red),
//                   );
//                 }
//               },
//               child: const Text('Create Quotation'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _updateQuotationStatus(Quotation quotation) async {
//     List<String> statuses = ['Draft', 'Sent', 'Approved', 'Rejected'];

//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: statuses.map((status) {
//               return ListTile(
//                 leading: Icon(_getStatusIcon(status),
//                     color: _getStatusColor(status)),
//                 title: Text(status),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   var result = await _apiService.updateQuotationStatus(
//                       quotation.quotationId, status);
//                   if (result['success']) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                           content: Text('Status updated to $status'),
//                           backgroundColor: Colors.green),
//                     );
//                     _loadQuotations();
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                           content: Text('Failed to update status'),
//                           backgroundColor: Colors.red),
//                     );
//                   }
//                 },
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }

//   void _showQuotationDetails(Quotation quotation) {
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(quotation.referenceNo),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildDetailRow('Client', quotation.clientName),
//               const SizedBox(height: 8),
//               _buildDetailRow('Container', quotation.containerNumber),
//               const SizedBox(height: 8),
//               _buildDetailRow('Status', quotation.getStatusText(),
//                   color: quotation.getStatusColor()),
//               const SizedBox(height: 8),
//               _buildDetailRow('Total', quotation.formattedTotal),
//               const SizedBox(height: 8),
//               _buildDetailRow('Valid Until', _formatDate(quotation.validUntil)),
//               const SizedBox(height: 8),
//               _buildDetailRow('Created', _formatDate(quotation.createdAt)),
//               if (quotation.description != null) ...[
//                 const SizedBox(height: 8),
//                 _buildDetailRow('Description', quotation.description!),
//               ],
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Close'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _updateQuotationStatus(quotation);
//               },
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//               child: const Text('Update Status'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, String value, {Color? color}) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 90,
//           child:
//               Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//         ),
//         Expanded(
//           child: Text(value,
//               style: color != null ? TextStyle(color: color) : null),
//         ),
//       ],
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'draft':
//         return Colors.grey;
//       case 'sent':
//         return Colors.blue;
//       case 'approved':
//         return Colors.green;
//       case 'rejected':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   IconData _getStatusIcon(String status) {
//     switch (status.toLowerCase()) {
//       case 'draft':
//         return Icons.drafts;
//       case 'sent':
//         return Icons.send;
//       case 'approved':
//         return Icons.thumb_up;
//       case 'rejected':
//         return Icons.thumb_down;
//       default:
//         return Icons.info;
//     }
//   }

//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Quotations'),
//         backgroundColor: Colors.blue.shade700,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadQuotations,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _quotations.isEmpty
//               ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.request_quote,
//                           size: 80, color: Colors.grey.shade400),
//                       const SizedBox(height: 16),
//                       Text(
//                         'No quotations found',
//                         style: TextStyle(
//                             fontSize: 18, color: Colors.grey.shade600),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Tap + to create your first quotation',
//                         style: TextStyle(
//                             fontSize: 14, color: Colors.grey.shade500),
//                       ),
//                     ],
//                   ),
//                 )
//               : ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: _quotations.length,
//                   itemBuilder: (context, index) {
//                     final quotation = _quotations[index];
//                     return Card(
//                       margin: const EdgeInsets.only(bottom: 16),
//                       elevation: 3,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                       child: InkWell(
//                         onTap: () => _showQuotationDetails(quotation),
//                         borderRadius: BorderRadius.circular(12),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       quotation.referenceNo,
//                                       style: const TextStyle(
//                                           fontSize: 16,
//                                           fontWeight: FontWeight.bold),
//                                     ),
//                                   ),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 8, vertical: 4),
//                                     decoration: BoxDecoration(
//                                       color: quotation
//                                           .getStatusColor()
//                                           .withOpacity(0.1),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Text(
//                                       quotation.getStatusText(),
//                                       style: TextStyle(
//                                           color: quotation.getStatusColor(),
//                                           fontSize: 12),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 8),
//                               Text(quotation.clientName,
//                                   style:
//                                       TextStyle(color: Colors.grey.shade600)),
//                               Text('Container: ${quotation.containerNumber}'),
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(quotation.formattedTotal,
//                                       style: const TextStyle(
//                                           fontWeight: FontWeight.bold)),
//                                   Text(_formatDate(quotation.quotationDate),
//                                       style: TextStyle(
//                                           color: Colors.grey.shade500)),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _showCreateQuotationDialog,
//         child: const Icon(Icons.add),
//         backgroundColor: Colors.blue.shade700,
//       ),
//     );
//   }
// }
