import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/BalanceCard.dart';
import '../../widgets/backbutton.dart';
import '../../widgets/coloors.dart';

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
      body: isLoading ? _buildLoading() : _buildTransactionList(),
      backgroundColor: Colors.black,
    );
  }


  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator(color: Colors.white));
  }

  Widget _buildTransactionList() {
    return  Padding(
      padding: const EdgeInsets.only(left: 16.0,right: 16),
      child: Column(
        children: [

          SizedBox(height: 60,),

          Row(
            children: [
              BackButtonWidget(),
              SizedBox(width: 77,),
              Text(
                'Wallet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFFFEEB89) /* head */,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          SizedBox(height: 30,),


          _buildSummaryContainer(),

          SizedBox(height: 5,),
          Expanded(
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                return _buildTransactionItem(transactions[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContainer() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: BalanceCard(
        balance: "₹${totalEarned.toStringAsFixed(2)}",
        refundedIcon: Text(
          '₹${totalRefunded.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.orangeAccent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        withdrawIcon: Text(
          '₹${eligibleForWithdrawal.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.greenAccent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }


  Widget _buildTransactionItem(dynamic transaction) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(height: 3,),
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Transaction ID: ',
                      style: TextStyle(
                        color: const Color(0xFFE6E6E6) /* white */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: transaction['transaction_id'],
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
      
              Text(
                transaction["created_at"] ?? "N/A",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF999999) /* light-grey */,
                  fontSize: 12,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
              ),
      
      
            ],
          ),
          SizedBox(height: 5,),
          const Divider(color:Color(0x5BD3A94A),thickness: 1.5,),
          SizedBox(height: 5,),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDetailRow(
                  "Order ID",
                  transaction["reference_id"] ?? "N/A",
                ),
              ),
              const SizedBox(width: 8), // spacing between elements
              Container(
                width: 80,
                height: 25,
                decoration: ShapeDecoration(
                  color: const Color(0x5BD4AD55),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 1,
                      color: const Color(0x5BD4AD55),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Coupon used',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 5,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: _buildDetailRow("Transaction Type", transaction["transaction_type"] ?? "N/A")),
              Text(
                '+500',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF999999),
                  fontSize: 16,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 5,),
          const Divider(color:Color(0x5BD3A94A),thickness: 1.5,),
          SizedBox(height: 5,),
      
      
        ],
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
