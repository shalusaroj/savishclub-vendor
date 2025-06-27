import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';

import '../view/screens/add_party_screen.dart';

class AddCustomerTile extends StatelessWidget {
  final bool isCustomer;

  AddCustomerTile({this.isCustomer = true}); // Optional param with default

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        print("Adding new ${isCustomer ? "customer" : "supplier"}");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddPartyScreen(
              isCustomer: isCustomer,
            ),
          ),
        );
      },
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        leading: DottedBorder(
          borderType: BorderType.Circle,
          color: AppColors.yellowHead,
          strokeWidth: 2,
          dashPattern: [5, 3],
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.transparent),
            child: Icon(Icons.add, color: AppColors.yellowHead),
          ),
        ),
        title: Text(
          isCustomer ? "Add Customer" : "Add Supplier",
          style: TextStyle(
            color: const Color(0xFFE6E6E6),
            fontSize: 16,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white),
      ),
    );
  }
}
