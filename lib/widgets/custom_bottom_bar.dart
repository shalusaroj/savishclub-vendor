import 'package:flutter/material.dart';
import '../../view/screens/add_contact_screen.dart';

class CustomBottomBar extends StatelessWidget {
  final TabController tabController;

  const CustomBottomBar({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: CircularNotchedRectangle(),
      color: Color(0xffe0eaf4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddContactScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: tabController.index == 0 ? Color(0xff8f0529) : Color(0xff084002),
              ),
              icon: Icon(tabController.index == 0 ? Icons.person_add : Icons.group_add, color: Colors.white),
              label: Text(
                tabController.index == 0 ? 'ADD CUSTOMER' : 'ADD SUPPLIER',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          )
        ],
      ),
    );
  }
}
