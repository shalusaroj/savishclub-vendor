import 'package:flutter/material.dart';
import './TransactionTile.dart';

class TransactionList extends StatelessWidget {
  final ScrollController scrollController; // NOT nullable, required

  final List<dynamic> transactions;
  final Future<List<double>> balanceFuture;
  final String Function(String) formatDateTime;
  final double columnWidth;
  final Function(dynamic transaction, double balance) onTransactionTap;

  const TransactionList({
    required this.scrollController,  // <-- required and non-nullable
    required this.transactions,
    required this.balanceFuture,
    required this.formatDateTime,
    required this.columnWidth,
    required this.onTransactionTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<double>>(
      future: balanceFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final balances = snapshot.data!;

        return ListView.builder(
          controller: scrollController, // Use passed non-null scroll controller here
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            final balance = balances.length > index ? balances[index] : 0.0;

            return TransactionTile(
              transaction: transaction,
              balance: balance,
              columnWidth: columnWidth,
              formatDateTime: formatDateTime,
              onTap: () => onTransactionTap(transaction, balance),
            );
          },
        );
      },
    );
  }
}
