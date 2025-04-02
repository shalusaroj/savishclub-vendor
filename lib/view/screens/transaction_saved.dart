import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/add_amount.dart';
import 'package:savishclub_vendor/view/screens/single_cus_supplier_screen.dart';

class TransactionSavedScreen extends StatefulWidget {
  final String result;
  final String partyName;
  final String transactionType; // ✅ Added transactionType
  final String userId; // ✅ New parameter



  const TransactionSavedScreen({
    required this.result,
    required this.partyName,
    required this.transactionType, // ✅ Receive transactionType
    required this.userId, // ✅ Receive userId

    Key? key,
  }) : super(key: key);

  @override
  _TransactionSavedScreenState createState() => _TransactionSavedScreenState();
}

class _TransactionSavedScreenState extends State<TransactionSavedScreen> {
  void _navigateToNextScreen(BuildContext context, String transactionType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAmountScreen(
          partyName: widget.partyName,
          transactionType: transactionType, userId: '',
        ),
      ),
    );
  }

  void _showSmsPopup() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Send SMS to ${widget.partyName}?",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${widget.transactionType} ₹${widget.result}",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text("Sent by: Your Business Name", style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _sendSms();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: Text("Yes", style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: Text("No", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _sendSms() async {
    String message =
        "${widget.transactionType} ₹${widget.result}\nSent by: Your Business Name";
    List<String> recipients = ["9555646907"];

    try {
      // String result = await sendSMS(message: message, recipients: recipients);
      // print("SMS sent: $result");
    } catch (e) {
      print("SMS failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.32,
            child: Container(
              color: Color(0xff059a77),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified, color: Colors.white, size: 60),
                  SizedBox(height: 10),
                  Text(
                    "Transaction Saved",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "₹${widget.result}",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.message_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 6),
                      Text(
                        "SMS sent from your SIM card",
                        style: TextStyle(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              "Add another Transaction for ${widget.partyName}",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black54),
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => _navigateToNextScreen(context, "YOU GAVE ₹"),
                  child: Text("YOU GAVE ₹", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => _navigateToNextScreen(context, "YOU GOT ₹"),
                  child: Text("YOU GOT ₹", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SingleCusSupScreen(
                    userId: widget.userId, // ✅ Pass userId here
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: Text("Done", style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
