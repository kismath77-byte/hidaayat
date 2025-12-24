// lib/userdashboard/user_dashboard_screen.dart

// ... (Inside _UserDashboardScreenState or as a separate widget/function) ...

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionHistoryList extends StatelessWidget {
  final String userId;
  const TransactionHistoryList({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // 🎯 Firestore Query: Filter transactions where 'userId' equals the current user's ID.
    final transactionsStream =
        FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: userId)
            .orderBy('creationTime', descending: true) // Show newest first
            .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: transactionsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final transactions = snapshot.data!.docs;

        if (transactions.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: Text('No transactions found.')),
          );
        }

        // 🎯 Display the list of transactions
        return ListView.builder(
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(), // Important for nested ListViews
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final data = transactions[index].data() as Map<String, dynamic>;
            final amount = data['amount'] ?? '0.00';
            final status = data['paymentStatus'] ?? 'UNKNOWN';
            final orderId = data['orderId'] ?? 'N/A';
            final timestamp = data['creationTime'] as Timestamp?;
            final date =
                timestamp != null
                    ? DateFormat(
                      'MMM d, yyyy h:mm a',
                    ).format(timestamp.toDate())
                    : 'Date N/A';

            return ListTile(
              leading: Icon(_getStatusIcon(status)),
              title: Text('Order: $orderId'),
              subtitle: Text(date),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${data['currency'] ?? 'USD'} ${amount}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    status,
                    style: TextStyle(color: _getStatusColor(status)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Helper function to determine status icon
  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'SUCCESS':
        return Icons.check_circle;
      case 'PENDING':
        return Icons.watch_later;
      case 'FAILED':
      case 'CANCELLED':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  // Helper function to determine status color
  Color _getStatusColor(String status) {
    switch (status) {
      case 'SUCCESS':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'FAILED':
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
