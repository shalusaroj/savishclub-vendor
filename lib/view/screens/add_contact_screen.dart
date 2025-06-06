import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savishclub_vendor/view/screens/add_party_screen.dart';
import '../../widgets/AddCustomerTile.dart';
import '../../widgets/ContactListWidget.dart';
import '../../widgets/SearchBarWidget.dart';
import '../../widgets/backbutton.dart';

class AddContactScreen extends StatefulWidget {
  final bool isCustomer;

  AddContactScreen({Key? key, this.isCustomer = true}) : super(key: key);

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

    // If number starts with +91 or 91, take the last 10 digits
    if ((phoneNumber.startsWith('91') || phoneNumber.startsWith('+91')) && phoneNumber.length > 10) {
      phoneNumber = phoneNumber.substring(phoneNumber.length - 10);
    }

    if (phoneNumber.length == 10) {
      print('Navigating to AddPartyScreen with:');
      print('Name: $name');
      print('Phone: $phoneNumber');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddPartyScreen(
            initialName: name,
            initialPhone: phoneNumber,
            isCustomer: widget.isCustomer,  // Pass it if AddPartyScreen needs to know too
          ),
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
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16),
        child: Column(
          children: [
            SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16),
              child: Row(
                children: [
                  BackButtonWidget(),
                  SizedBox(width: 77),
                  Text(
                    'Khata book',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFFFEEB89),
                      fontSize: 20,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 35),

            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16),
              child: SearchBarWidget(controller: _searchController, onClear: _filterContacts),
            ),
            SizedBox(height: 15),

            AddCustomerTile(isCustomer: widget.isCustomer),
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
      ),
    );
  }
}
