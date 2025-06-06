import 'package:flutter/material.dart';
import 'financial_support_card.dart';

class FinancialSupportList extends StatelessWidget {
  final List<dynamic> queries;

  const FinancialSupportList({super.key, required this.queries});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        itemCount: queries.length,
        itemBuilder: (context, index) {
          return FinancialSupportCard(query: queries[index]);
        },
      ),
    );
  }
}
