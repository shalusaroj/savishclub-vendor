import 'package:flutter/material.dart';
import '../../view/screens/single_cus_supplier_screen.dart';

class UserListTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final String Function(String) timeAgo;

  const UserListTile({required this.item, required this.timeAgo});

  @override
  Widget build(BuildContext context) {
    final String name = item['name'] ?? 'Unknown';
    final String userId = (item['user_id'] ?? 0).toString();
    final String createdAt = item['created_at'] ?? '';
    final dynamic amount = item['amount'];

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SingleCusSupScreen(userId: userId))),
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            SizedBox(height: 8),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.black12,
                child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: TextStyle(color: Colors.blueGrey)),
              ),
              title: Text(name),
              subtitle: Text(timeAgo(createdAt), style: TextStyle(color: Colors.grey, fontSize: 12)),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('₹${amount ?? 'No contact'}', style: TextStyle(color: Color(0xffd12232))),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('REMIND', style: TextStyle(color: Colors.blue, fontSize: 11)),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_forward_ios_outlined, size: 10, color: Colors.blue),
                    ],
                  ),
                ],
              ),
            ),
            Divider(thickness: 1.3, color: Colors.grey[100]),
          ],
        ),
      ),
    );
  }
}
