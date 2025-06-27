import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';
import 'coloors.dart';

class ContactListWidget extends StatelessWidget {
  final bool isLoading;
  final List<Contact> contacts;
  final String searchQuery;
  final Function(Contact) onSelect;

  const ContactListWidget({
    Key? key,
    required this.isLoading,
    required this.contacts,
    required this.searchQuery,
    required this.onSelect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89)));
    }

    if (contacts.isEmpty) {
      // Show "no contacts found" ONLY if search is empty (i.e. nothing to load)
      return Center(
        child: Text(
          'No contacts found',
          style: TextStyle(
            color: Color(0xFFFEEB89), // 👈 Yellow color
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    // If search query is active but no match, hide list
    if (searchQuery.isNotEmpty &&
        !contacts.any((contact) => contact.displayName!
            .toLowerCase()
            .contains(searchQuery.toLowerCase()))) {
      return SizedBox.shrink(); // 👈 Hide list on no match
    }

    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (context, index) => Divider(
        color: Color(0x3F936C00),
        thickness: 2,
        indent: 18,
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final isMatch = contact.displayName!
            .toLowerCase()
            .contains(searchQuery.toLowerCase());

        return ListTile(
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.charcoal,
            child: Text(
              contact.displayName != null && contact.displayName!.isNotEmpty
                  ? contact.displayName![0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          title: Text(
            contact.displayName ?? 'No Name',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMatch ? FontWeight.bold : FontWeight.w500,
              color: Colors.white,
            ),
          ),
          subtitle: Text(
            contact.phones.isNotEmpty
                ? contact.phones.first.number
                : 'No Number',
            style: TextStyle(color: Colors.white54),
          ),
          onTap: () => onSelect(contact),
        );
      },
    );
  }
}
