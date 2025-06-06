import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';

import 'coloors.dart';
class ContactListWidget extends StatelessWidget {
  final bool isLoading;
  final List<Contact> contacts;
  final String searchQuery;
  final Function(Contact) onSelect;

  ContactListWidget({
    required this.isLoading,
    required this.contacts,
    required this.searchQuery,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (contacts.isEmpty) {
      return Center(child: Text('No contacts found'));
    }

    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (context, index) => Divider(
        color: Color(0x3F936C00), // Subtle divider (you can change this)
        thickness: 2,
        indent: 18, // aligns with the title text
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        Contact contact = contacts[index];
        bool isMatch = contact.displayName!
            .toLowerCase()
            .contains(searchQuery.toLowerCase());

        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: ShapeDecoration(
              shape: CircleBorder(),
              gradient: LinearGradient(
                begin: Alignment(0.50, -1.64),
                end: Alignment(0.50, 1.00),
                colors: [
                  AppColors.charcoal,
                  AppColors.charcoalDark,
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              contact.displayName != null && contact.displayName!.isNotEmpty
                  ? contact.displayName![0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: const Color(0xFF999999),
                fontSize: 19,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          title: Text(
            contact.displayName ?? 'No Name',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMatch ? FontWeight.bold : FontWeight.w500,
              color: isMatch ? Color(0xFF999999) : Colors.black,
            ),
          ),
          subtitle: Text(contact.phones.isNotEmpty ? contact.phones.first.number : 'No Number'),
          onTap: () => onSelect(contact),
        );
      },
    );
  }
}
