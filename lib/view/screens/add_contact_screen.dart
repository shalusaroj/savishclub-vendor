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

class _AddContactScreenState extends State<AddContactScreen> with WidgetsBindingObserver {
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  bool _permissionDenied = false;
  bool _dialogShown = false;
  bool _neverAskAgain = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // 👈 Listen for app lifecycle changes
    _checkPermissionAndLoadContacts();
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // 👈 Clean up lifecycle observer
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissionAndLoadContacts(); // 👈 Reload contacts on resume
    }
  }

  Future<void> _checkPermissionAndLoadContacts() async {
    setState(() {
      _isLoading = true; // 👈 Always show loader while checking/loading
    });

    final status = await Permission.contacts.status;

    if (status.isGranted) {
      await _loadContacts(); // this will set _isLoading = false
    } else if (status.isDenied || status.isRestricted || status.isPermanentlyDenied) {
      setState(() {
        _isLoading = false;
        _permissionDenied = true;
      });
    }
  }

  Future<void> _loadContacts() async {
    List<Contact> contacts = await FlutterContacts.getContacts(withProperties: true);
    setState(() {
      _contacts = contacts;
      _filteredContacts = contacts;
      _isLoading = false;
      _permissionDenied = false;
    });
  }

  void _filterContacts() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = query.isEmpty
          ? _contacts
          : _contacts
          .where((contact) =>
      contact.displayName != null &&
          contact.displayName!.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _showPermissionDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Color(0xFFFEEB89), width: 2),
        ),
        title: Column(
          children: [
            Icon(Icons.lock, size: 48, color: Color(0xFFFEEB89)),
            SizedBox(height: 12),
            Text(
              "Allow Contact Access?",
              style: TextStyle(
                color: Color(0xFFFEEB89),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          "This app needs contact access to show your contacts list.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text("Yes", style: TextStyle(color: Color(0xFFFEEB89))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _dialogShown = true;
                _neverAskAgain = true;
              });
            },
            child: Text("No", style: TextStyle(color: Color(0xFFFEEB89))),
          ),
        ],
      ),
    );
  }

  void _selectContact(Contact contact) {
    String name = contact.displayName ?? "Unknown";
    String phoneNumber = contact.phones.isNotEmpty
        ? contact.phones.first.number.replaceAll(RegExp(r'\D'), '')
        : "";

    if ((phoneNumber.startsWith('91') || phoneNumber.startsWith('+91')) &&
        phoneNumber.length > 10) {
      phoneNumber = phoneNumber.substring(phoneNumber.length - 10);
    }

    if (phoneNumber.length == 10) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddPartyScreen(
            initialName: name,
            initialPhone: phoneNumber,
            isCustomer: widget.isCustomer,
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
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Color(0xFFFEEB89), width: 2),
        ),
        title: Text(
          "Invalid Number",
          style: TextStyle(
            color: Color(0xFFFEEB89),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Text(
          "Please select a contact with a valid 10-digit phone number.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "OK",
              style: TextStyle(color: Color(0xFFFEEB89)),
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (_permissionDenied && !_dialogShown && !_neverAskAgain) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showPermissionDialog();
      });
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFEEB89), // 👈 Yellow loader
        ),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            SizedBox(height: 60),
            Row(
              children: [
                BackButtonWidget(),
                SizedBox(width: 77),
                Text(
                  'Khata book',
                  style: TextStyle(
                    color: const Color(0xFFFEEB89),
                    fontSize: 20,
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 35),
            SearchBarWidget(
              controller: _searchController,
              onClear: _filterContacts,
            ),
            SizedBox(height: 15),
            AddCustomerTile(isCustomer: widget.isCustomer),
            Expanded(
              child: ContactListWidget(
                isLoading: _isLoading,
                contacts: _permissionDenied ? [] : _filteredContacts,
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
