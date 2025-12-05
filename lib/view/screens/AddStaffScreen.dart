import 'dart:math';
import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/profile_screen.dart';
import 'package:savishclub_vendor/view/screens/teammanagement_list.dart';

import '../../widgets/CustomDropdownField.dart';
import '../../widgets/CustomTextField.dart';
import '../../widgets/PhoneInputField.dart';
import '../../widgets/UploadPhotoBox.dart';
import '../../widgets/backbutton.dart';

class Addstaffscreen extends StatefulWidget {
  const Addstaffscreen({Key? key}) : super(key: key);

  @override
  State<Addstaffscreen> createState() => _AddstaffscreenState();
}

class _AddstaffscreenState extends State<Addstaffscreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? selectedRole;
  // Map to track the checked state of dynamic access items
  Map<String, bool> selectedAccess = {};

  // State variable for custom validation error message for the access checklist
  String? accessErrorText;

  bool showPassword = false; // toggle password visibility
  bool showPasswordField = false; // password field visible or not

  final Map<String, Map<String, dynamic>> roleDetails = {
    "Shop Manager": {
      "description":
      "The shop manager is responsible for the overall running of the shop. They supervise staff, make sure customers are happy, check that targets are met, and handle any issues that come up. They are also the link between the owner and the shop team.",
      "access": [
        "Can view and update product listings",
        "Can check sales reports and analytics",
        "Can manage billing, payments, and orders",
        "Can see and control inventory",
        "Can post shop updates and offers",
      ]
    },
    "Cashier": {
      "description":
      "The cashier handles billing and payments, ensuring smooth checkout experience for customers.",
      "access": [
        "Can manage billing and payments",
        "Can view orders",
        "Limited access to inventory",
      ]
    },
    "Stock and inventory manager": {
      "description":
      "Responsible for stock management and ensuring inventory levels are maintained properly.",
      "access": [
        "Can view and update stock",
        "Can manage product availability",
        "Cannot access billing or payments",
      ]
    },
    "Cleaner": {
      "description":
      "Responsible for maintaining cleanliness and hygiene in the shop.",
      "access": [
        "No access to app features",
        "Physical maintenance role only",
      ]
    },
    "Security guard": {
      "description":
      "Ensures safety and security of the shop premises.",
      "access": [
        "No access to app features",
        "Security supervision only",
      ]
    },
  };

  // Simple email regex check
  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  // Generate random 6+ digit password
  String generatePassword() {
    final random = Random();
    int length = 8; // at least 6, here we make it 8 digits
    String password = "";
    for (int i = 0; i < length; i++) {
      password += random.nextInt(10).toString(); // only digits 0-9
    }
    return password;
  }

  // Custom validator for the access checklist (to ensure at least one is selected)
  String? validateAccessChecklist() {
    if (selectedRole == null) {
      // Role dropdown validation handles this
      return null;
    }

    // Check if any access item is true
    bool isAnyChecked = selectedAccess.containsValue(true);

    // Only validate if the role has access items defined
    if (!isAnyChecked && roleDetails[selectedRole]!["access"].isNotEmpty) {
      return "Please select at least one access permission for the staff.";
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    emailController.addListener(() {
      final text = emailController.text.trim();
      if (isValidEmail(text)) {
        setState(() {
          showPasswordField = true;
          if (passwordController.text.isEmpty) {
            passwordController.text = generatePassword();
          }
        });
      } else {
        setState(() {
          showPasswordField = false;
          passwordController.clear();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: InkWell(
          onTap: () {
            // 1. Validate FormFields (Name, Email, Phone, Role)
            final isFormValid = _formKey.currentState!.validate();

            // 2. Validate custom checklist
            final customValidationError = validateAccessChecklist();

            // 3. Update error state for checklist display
            setState(() {
              accessErrorText = customValidationError;
            });

            // 4. Check all validations before proceeding
            if (isFormValid && customValidationError == null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>  TeammanagementList(),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(31),
          child: Container(
            width: double.infinity,
            height: 50,
            decoration: ShapeDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFB27B2B),
                  Color(0xFFFFEC8A),
                  Color(0xFFB37C2C),
                ],
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(31),
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Save Staff',
              style: TextStyle(
                color: Color(0xFF303030),
                fontSize: 16,
                fontFamily: 'Urbanist',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),


      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    BackButtonWidget(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProfileScreen()),
                        );
                      },
                    ),
                    const SizedBox(width: 40),
                    const Text(
                      'Add new staff',
                      style: TextStyle(
                        color: Color(0xFFFEEB89),
                        fontSize: 20,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Name
                CustomTextFields(
                  hintText: "Enter staff name",
                  labelText: "Staff Name",
                  controller: nameController,
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter staff name"
                      : null,
                ),

                // Email
                CustomTextFields(
                  hintText: "Enter Email address",
                  labelText: "Email address",
                  controller: emailController,
                  validator: (value) => value == null || value.isEmpty
                      ? "Please enter Email Address"
                      : null,
                ),

                // Password field
                if (showPasswordField)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment(0.50, -1.64),
                        end: Alignment(0.50, 1.00),
                        colors: [
                          Color(0x99989191),
                          Color(0x19676767),
                        ],
                      ),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                          width: 1,
                          color: Color(0x5BD4AD55),
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                    child: TextFormField(
                      controller: passwordController,
                      readOnly: true,
                      obscureText: !showPassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password not generated";
                        } else if (value.length < 6) {
                          return "Password must be at least 6 digits";
                        }
                        return null;
                      },
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        hintText: "Auto-generated password",
                        labelText: "Password",
                        labelStyle: const TextStyle(color: Colors.grey),
                        suffixIcon: IconButton(
                          icon: Icon(
                            showPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 16),
                      ),
                    ),
                  ),

                // Phone field
                PhoneInputField(
                  controller: _phoneController,
                  onChanged: (value) {
                    print("Phone number entered: $value");
                  },
                  decoration: InputDecoration(
                    label: RichText(
                      text: const TextSpan(
                        text: 'Phone Number',
                        style: TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFFFEEB89), width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone number is required';
                    }
                    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                      return 'Enter a valid 10-digit phone number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 8),

                // Upload boxes
                Row(
                  children: [
                    Expanded(child: UploadPhotoBox()),
                    const SizedBox(width: 12),
                    Expanded(child: UploadPhotoBox()),
                  ],
                ),
                const SizedBox(height: 10),


                // Dropdown role
                CustomDropdownField<String>(
                  labelText: "Staff Role",
                  hintText: "Select role",
                  value: selectedRole,
                  items: [
                    "Shop Manager",
                    "Cashier",
                    "Stock and inventory manager",
                    "Cleaner",
                    "Security guard"
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value;
                      // Initialize selectedAccess map when role changes
                      selectedAccess = {};
                      if (selectedRole != null && roleDetails.containsKey(selectedRole)) {
                        List<String> accessItems = roleDetails[selectedRole]!["access"] as List<String>;
                        for (var item in accessItems) {
                          // Initialize all access items to false
                          selectedAccess[item] = false;
                        }
                      }
                      // Clear previous checklist error on role change
                      accessErrorText = null;
                    });
                  },
                  validator: (value) =>
                  value == null ? "Please select a role" : null,
                ),

                // Role description + access
                if (selectedRole != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Role Description",
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        roleDetails[selectedRole]!["description"],
                        style:
                        const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Access in the App:",
                        style: TextStyle(
                          color: Color(0xFFFEEB89),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...List.generate(
                        (roleDetails[selectedRole]!["access"] as List).length,
                            (index) {
                          String accessItem =
                          roleDetails[selectedRole]!["access"][index];

                          // Use the state map to manage the checked status
                          return CheckboxListTile(
                            value: selectedAccess[accessItem] ?? false,
                            activeColor: const Color(0xFFFEEB89),
                            checkColor: Colors.black,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              accessItem,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            controlAffinity:
                            ListTileControlAffinity.leading,
                            onChanged: (val) {
                              setState(() {
                                // Update the state map value
                                selectedAccess[accessItem] = val ?? false;

                                // Optional: Clear error immediately if user selects one
                                if (val == true && accessErrorText != null) {
                                  accessErrorText = null;
                                }
                              });
                            },
                          );
                        },
                      ),

                      // Display Custom Error Text Here
                      if (accessErrorText != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            accessErrorText!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}