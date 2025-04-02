import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({Key? key}) : super(key: key);

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  List transactions = [];
  bool isLoading = true;
  double totalEarned = 0;
  double totalRefunded = 0;
  double eligibleForWithdrawal = 0;

  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? vendorId = prefs.getString('vendor_id');

    if (vendorId == null || vendorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor ID not found. Please log in again.')),
      );
      return;
    }

    String apiUrl = 'https://www.savieshclub.com/restapi/home/transactions.php?vendor_id=5';

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data is Map<String, dynamic> && data.containsKey("transactions")) {
          setState(() {
            transactions = data["transactions"] as List;
            totalEarned = double.tryParse(data['total_earned'].toString()) ?? 0;
            totalRefunded = double.tryParse(data['total_refunded'].toString()) ?? 0;
            eligibleForWithdrawal = double.tryParse(data['eligible_for_withdrawal'].toString()) ?? 0;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error fetching transactions: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: isLoading ? _buildLoading() : _buildTransactionList(),
      backgroundColor: Colors.white,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text("Wallet", style: TextStyle(color: Colors.white, fontSize: 18)),
      centerTitle: true,
      backgroundColor: Colors.blueGrey[800],
      elevation: 2.0,
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator(color: Colors.white));
  }

  Widget _buildTransactionList() {
    return Column(
      children: [
        _buildSummaryContainer(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              return _buildTransactionItem(transactions[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryContainer() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      margin: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: Colors.blueGrey[700],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildSummaryRow("Total Earned", totalEarned, Colors.green),
          _buildSummaryRow("Total Refunded", totalRefunded, Colors.red),
          _buildSummaryRow("Eligible Withdraw", eligibleForWithdrawal, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
          Text("₹$amount", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(dynamic transaction) {
    Color cardColor = transaction['transaction_type'].toString().trim().toLowerCase() == "purchase"
        ? Colors.green
        : Colors.red;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: cardColor,

      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Transaction ID: ${transaction['transaction_id']}",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                Icon(
                  transaction['transaction_type'] == "Credit" ? Icons.arrow_upward : Icons.arrow_downward,
                  color: transaction['transaction_type'] == "Credit" ? Colors.white : Colors.white,
                ),
              ],
            ),
            const Divider(color: Colors.white38),
            _buildDetailRow("Order ID", transaction["reference_id"] ?? "N/A"),
            _buildDetailRow("Transaction Type", transaction["transaction_type"] ?? "N/A"),
            _buildDetailRow("Created At", transaction["created_at"] ?? "N/A"),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Row(
        children: [
          Text("$title: ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: Colors.white70), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
