import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savishclub_vendor/widgets/progressbar.dart';
import 'package:savishclub_vendor/widgets/sinupcustom.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/coloors.dart';
import '../../widgets/AppFontSizes.dart';
import '../../widgets/AppFontWeights.dart';
import '../../widgets/textfield.dart';
import '../../widgets/custombutton.dart';
import '../../widgets/AuthRedirectText.dart';
import '../view/screens/auth_screen/login_screen.dart';
import '../view/screens/map_screen.dart';
import 'locationwidget.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';


class SignupScreenCard extends StatefulWidget {
  final List<Map<String, dynamic>> states;
  final Function(int) fetchCities;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> subcategories;
  final Future<void> Function(String categoryId) fetchSubcategoryData;
  final List<Map<String, dynamic>> companyTypes;

  const SignupScreenCard({
    super.key,
    required this.states,
    required this.fetchCities,
    required this.categories,
    required this.subcategories,
    required this.fetchSubcategoryData,
    required this.companyTypes,
  });

  @override
  State<SignupScreenCard> createState() => _SignupScreenCardState();
}

class _SignupScreenCardState extends State<SignupScreenCard> {
  int currentStep = 1;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController businessCategoryController =
      TextEditingController();
  final TextEditingController subCategoryController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController referralController = TextEditingController();
  final TextEditingController companyTypeController = TextEditingController();
  String? selectedCompanyType;
  double? latitude;
  double? longitude;
  String? location;

  String? selectedState;
  String? selectedCity;
  List<Map<String, dynamic>> cities = [];
  bool isButtonClicked = false;


  void _nextStep() {
    if (_formKey.currentState?.validate() ?? false) {
      // STEP 2: Validate Business Category & SubCategory
      if (currentStep == 2) {
        if (businessCategoryController.text.isEmpty ||
            subCategoryController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please select both a Business Category and SubCategory.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      // STEP 3: Validate Company Type, State, and City
      if (currentStep == 3) {
        if (selectedCompanyType == null ||
            selectedState == null ||
            selectedCity == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please select Company Type, State, and City.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      // STEP 4: Validate Address
      if (currentStep == 4) {
        if (addressController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please enter your address.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }
      }

      if (currentStep < 4) {
        setState(() => currentStep++);
      }
    }
  }


  Future<void> signup(BuildContext context) async {
    if (businessCategoryController.text.isEmpty ||
        subCategoryController.text.isEmpty) {

      return;
    }

    final url =
        Uri.parse('https://www.savieshclub.com/restapi/vendor/signup.php');

    final body = {
      "name": fullNameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": mobileController.text.trim(),
      "address": addressController.text.trim(),
      "city": selectedCity ?? '',
      "state": selectedState ?? '',
      "location": location ?? '',
      "latitude": latitude?.toString() ?? '',
      "longitude": longitude?.toString() ?? '',
      "catid": widget.categories
          .firstWhere(
            (cat) => cat['category'] == businessCategoryController.text,
            orElse: () => {'id': ''},
          )['id']
          .toString(),
      "category": businessCategoryController.text,
      "subcatid": widget.subcategories
          .firstWhere(
            (sub) => sub['subcategory'] == subCategoryController.text,
            orElse: () => {'id': ''},
          )['id']
          .toString(),
      "subcategory": subCategoryController.text,
      "businessname": businessNameController.text.trim(),
      "companytypeid": widget.companyTypes
          .firstWhere(
            (type) => type['name'] == selectedCompanyType,
            orElse: () => {'id': ''},
          )['id']
          .toString(),
      "companytype": selectedCompanyType ?? '',
      "referral_code": referralController.text.trim(),
    };

    print("📤 Request Body: ${json.encode(body)}");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        if (responseBody['status'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('email', responseBody['email']);
          await prefs.setString('password', "asdgh");
          await prefs.setString('vendor_id', responseBody['vendor_id']);

          _showDialog(
            context,
            title: 'Signup Successful',
            content: 'Signup successful. Please verify your email with the OTP sent.',
            isError: false,
            onOkay: () {
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
          );

        } else {
          throw Exception('${responseBody['message']}');
        }
      }

      else {
        throw Exception('Failed with status code: ${response.statusCode}');
      }
    } catch (error) {
      print("❌ Error occurred: $error");
      _showDialog(
        context,
        title: 'Error',
        content: error.toString(),
        isError: true,
      );
    }
  }

  void _showDialog(
      BuildContext context, {
        required String title,
        required String content,
        required bool isError,
        VoidCallback? onOkay,
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(
              color: Color(0xFFFEEB89),
              width: 0.5,
            ),
          ),
          backgroundColor: const Color(0xFF101010),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFFEEB89),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  content,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (isError)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFEEB89),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          if (onOkay != null) onOkay();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFFEEB89),
                        ),
                        child: const Text(
                          'OK',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMapDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            height: 400,
            child: LocationPickerScreen(
              onLocationPicked: (latitude, longitude) async {
                String address = 'Location selected';
                try {
                  List<Placemark> placemarks =
                  await placemarkFromCoordinates(latitude, longitude);
                  if (placemarks.isNotEmpty) {
                    final place = placemarks.first;
                    address =
                    '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
                  }
                } catch (e) {
                  print('❌ Error in reverse geocoding: $e');
                }

                setState(() {
                  this.latitude = latitude;
                  this.longitude = longitude;
                  location = address;
                });

                Navigator.pop(context); // Close the dialog
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> stateNames =
        widget.states.map((state) => state['name']?.toString() ?? '').toList();

    final List<String> cityNames =
        cities.map((city) => city['name']?.toString() ?? '').toList();

    return WillPopScope(
      onWillPop: () async {
        if (currentStep > 1) {
          setState(() => currentStep--);
          return false; // prevent default back navigation
        }
        return true; // allow back if on step 1
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 50.0, left: 16, right: 16),
        child: Form(
          key: _formKey,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            decoration: BoxDecoration(
              color: AppColors.charcoalDark,
              border: Border.all(color: AppColors.yellowHead, width: 0.5),
              borderRadius: BorderRadius.circular(23),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create account now',
                    style: TextStyle(
                      fontSize: AppFontSizes.subheading,
                      fontWeight: AppFontWeights.heading1,
                      fontFamily: 'Urbanist',
                      color: AppColors.greyGradientStart,
                    )),
                const SizedBox(height: 6),
                Text('Please Fill Your Details',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading2,
                      fontWeight: AppFontWeights.buttonBold,
                      fontFamily: 'Urbanist',
                      color: AppColors.greyLight,
                    )),
                const SizedBox(height: 24),
                StepProgressBar(currentStep: currentStep),
                const SizedBox(height: 24),

                /// STEP 1
                if (currentStep == 1) ...[
                  CustomDarkTextField(
                    controller: fullNameController,
                    label: 'Full Name',
                    keyboardType: TextInputType.name,
                    obscureText: false,
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    obscureText: false,
                    isRequired: true,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Required';
                      }
                      // Basic email regex pattern
                      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(val)) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: mobileController,
                    label: 'Mobile Number',
                    keyboardType: TextInputType.phone,
                    obscureText: false,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    isRequired: true,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (!RegExp(r'^\d{10}$').hasMatch(val)) {
                        return 'Enter valid 10-digit number';
                      }
                      return null;
                    },
                  ),
                ],
                if (currentStep == 2) ...[
                  Sinupcustom(
                    label: 'Business Category',
                    value: businessCategoryController.text.isNotEmpty
                        ? businessCategoryController.text
                        : null,
                    items: widget.categories.map((cat) => cat['category'].toString()).toList(),
                    onChanged: (val) async {
                      businessCategoryController.text = val ?? '';
                      setState(() {
                        subCategoryController.clear();
                      });

                      final selectedCategory = widget.categories.firstWhere(
                            (cat) => cat['category'] == val,
                        orElse: () => {},
                      );

                      if (selectedCategory.isNotEmpty && selectedCategory['id'] != null) {
                        await widget.fetchSubcategoryData(selectedCategory['id'].toString());
                        setState(() {});
                      }
                    },
                    isRequired: true,  // <-- red star will appear next to label
                  ),
                  const SizedBox(height: 12),
                  Sinupcustom(
                    label: 'Business SubCategory',
                    value: subCategoryController.text.isNotEmpty ? subCategoryController.text : null,
                    items: widget.subcategories
                        .map((sub) => sub['subcategory'].toString())
                        .toList(),
                    onChanged: (val) {
                      subCategoryController.text = val ?? '';
                      setState(() {});
                    },
                    isRequired: true, // Add if you want the red star (optional)
                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: businessNameController,
                    label: 'Business Name',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,

                  ),
                ],
                /// STEP 3
                if (currentStep == 3) ...[
                  Sinupcustom(
                    label: 'Company Type',
                    value: selectedCompanyType,
                    items: widget.companyTypes
                        .map((type) => type['name'].toString())
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCompanyType = val;
                      });
                    },
                    isRequired: true, // Add if you want the red star (optional)
                  ),
                  const SizedBox(height: 16),
                  Sinupcustom(
                    label: 'State',
                    value: selectedState,
                    items: stateNames,
                    onChanged: (val) async {
                      final selected = widget.states.firstWhere(
                        (s) => s['name'] == val,
                        orElse: () => {}, // Return an empty map instead of null
                      );

                      if (selected.isNotEmpty && selected['id'] != null) {
                        final stateId = int.parse(selected['id'].toString());
                        final cityList = await widget.fetchCities(stateId);

                        setState(() {
                          selectedState = val;
                          cities = cityList;
                          selectedCity = null;
                        });
                      }
                    },
                    isRequired: true, // Add if you want the red star (optional)

                  ),
                  const SizedBox(height: 16),
                  Sinupcustom(
                    label: 'City',
                    value: selectedCity,
                    items: cityNames, // ❌ ERROR: cityNames is not defined
                    onChanged: (val) => setState(() => selectedCity = val),
                    isRequired: true, // Add if you want the red star (optional)

                  ),
                ],

                /// STEP 4
                if (currentStep == 4) ...[
                  CustomDarkTextField(
                    controller: addressController,
                    label: 'Address',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Required' : null,
                    isRequired: true,

                  ),
                  const SizedBox(height: 16),
                  CustomDarkTextField(
                    controller: referralController,
                    label: 'Referral code (optional)',
                    keyboardType: TextInputType.text,
                    obscureText: false,
                  ),
                  const SizedBox(height: 20),
                  location == null
                      ? Locationwidget(onTap: () => _openMapDialog(context))
                      : Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151616),
                      border: Border.all(color: const Color(0xFFB27B2B), width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_outline, color: Color(0xFFB27B2B)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location selected:\n$location',
                                style: const TextStyle(
                                  color: Color(0xFFB27B2B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () => _openMapDialog(context),
                                child: Text(
                                  'Change Location',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    decoration: TextDecoration.underline,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  GradientButton(
                    text: 'Finish',
                    onTap: isButtonClicked
                        ? null
                        : () async {
                      setState(() => isButtonClicked = true);

                      await signup(context);

                      if (mounted) {
                        setState(() => isButtonClicked = false);
                      }
                    },
                  ),
                ],

                const SizedBox(height: 38),

                if (currentStep < 4)
                  GradientButton(
                    text: 'Next',
                    onTap: isButtonClicked
                        ? null
                        : () {
                      FocusScope.of(context).unfocus();
                      setState(() => isButtonClicked = true);

                      _nextStep();

                      // Simulate delay or reset immediately if needed
                      Future.delayed(Duration(milliseconds: 500), () {
                        if (mounted) {
                          setState(() => isButtonClicked = false);
                        }
                      });
                    },
                  ),
                const SizedBox(height: 16),

                AuthRedirectText(
                  questionText: 'Already have an account?',
                  actionText: 'Login',
                  questionColor: AppColors.greyLight,
                  actionColor: AppColors.yellowHead,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AuthLoginScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
