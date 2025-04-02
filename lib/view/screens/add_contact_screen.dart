import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:savishclub_vendor/view/screens/add_party_screen.dart';

class AddContactScreen extends StatefulWidget {
  @override
  _AddContactScreenState createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getContacts();
    _searchController.addListener(_filterContacts);
  }

  Future<void> _getContacts() async {
    final PermissionStatus status = await Permission.contacts.request();

    if (status.isGranted) {
      List<Contact> contacts = await FlutterContacts.getContacts(withProperties: true);
      setState(() {
        _contacts = contacts;
        _filteredContacts = contacts;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (status.isDenied) {
        print("Permission denied by user.");
      } else if (status.isPermanentlyDenied) {
        print("Permission permanently denied. Opening settings...");
        await openAppSettings();
      }
    }
  }

  void _filterContacts() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = query.isEmpty
          ? _contacts
          : _contacts.where((contact) =>
      contact.displayName != null &&
          contact.displayName!.toLowerCase().contains(query)).toList();
    });
  }

  void _selectContact(Contact contact) {
    String name = contact.displayName ?? "Unknown";
    String phoneNumber = contact.phones.isNotEmpty ? contact.phones.first.number.replaceAll(RegExp(r'\D'), '') : "";

    // If number starts with +91, take the last 10 digits
    if (phoneNumber.startsWith('91') && phoneNumber.length > 10) {
      phoneNumber = phoneNumber.substring(phoneNumber.length - 10);
    }

    if (phoneNumber.length == 10) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddPartyScreen(initialName: name, initialPhone: phoneNumber),
        ),
      );
    } else {
      _showInvalidNumberDialog();
    }
  }

  void _showInvalidNumberDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Invalid Number"),
        content: Text("Please select a contact with a valid 10-digit phone number."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Customer'), backgroundColor: Colors.black),
      body: Column(
        children: [
          SearchBarWidget(controller: _searchController, onClear: _filterContacts),
          AddCustomerTile(),
          Expanded(
            child: ContactListWidget(
              isLoading: _isLoading,
              contacts: _filteredContacts,
              searchQuery: _searchController.text,
              onSelect: _selectContact,
            ),
          ),
        ],
      ),
    );
  }
}

// 🌟 1️⃣ Search Bar Widget
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClear;

  SearchBarWidget({required this.controller, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: 'Search Contact',
          prefixIcon: Icon(Icons.search),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.cancel, color: Colors.grey),
            onPressed: () {
              controller.clear();
              onClear();
            },
          )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onChanged: (value) => onClear(),
      ),
    );
  }
}

// 🌟 2️⃣ Add Customer Tile
class AddCustomerTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        print("Adding new customer");
        Navigator.push(context, MaterialPageRoute(builder: (context) => AddPartyScreen()));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0), // Better touch area
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          leading: DottedBorder(
            borderType: BorderType.Circle,
            color: Colors.blueGrey,
            strokeWidth: 2,
            dashPattern: [5, 3],
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.transparent),
              child: Icon(Icons.add, color: Colors.blueGrey),
            ),
          ),
          title: Text("Add Customer"),
          trailing: Icon(Icons.arrow_forward_ios, size: 18, color: Colors.blueGrey),
        ),
      ),
    );
  }
}

// 🌟 3️⃣ Contact List Widget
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

    return ListView.builder(
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        Contact contact = contacts[index];
        bool isMatch = contact.displayName!
            .toLowerCase()
            .contains(searchQuery.toLowerCase());

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isMatch ? Colors.orange : Colors.blueGrey,
            child: Text(
              contact.displayName != null && contact.displayName!.isNotEmpty
                  ? contact.displayName![0].toUpperCase()
                  : '?',
              style: TextStyle(color: Colors.white),
            ),
          ),
          title: Text(
            contact.displayName ?? 'No Name',
            style: TextStyle(
              fontWeight: isMatch ? FontWeight.bold : FontWeight.normal,
              color: isMatch ? Colors.blueGrey : Colors.black,
            ),
          ),
          subtitle: Text(contact.phones.isNotEmpty ? contact.phones.first.number : 'No Number'),
          onTap: () => onSelect(contact),
        );
      },
    );
  }
}
