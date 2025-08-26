import 'package:flutter/material.dart';

import '../view/screens/auth_screen/otp_screen.dart';
import '../view/screens/upload_document.dart';
import 'VerificationBanner.dart';

class StatusBanner extends StatelessWidget {
  final String status;
  final bool isEmailVerified;

  const StatusBanner({
    Key? key,
    required this.status,
    required this.isEmailVerified,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String lowerStatus = status.toLowerCase();

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Email not verified
        if (!isEmailVerified)
          VerificationBanner(
            title: "EMAIL NOT VERIFIED",
            subtitle: "Tap here to verify your email.",
            color: Colors.redAccent,
            icon: Icons.email_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OtpScreen()),
              );
            },
            isEmail: true,
          ),

        // Requested → Show document upload prompt
        if (lowerStatus == "requested")
          VerificationBanner(
            title: "DOCUMENTS NEEDED",
            subtitle: "Upload documents for faster approval.",
            color: const Color(0xFFFEEB89),
            icon: Icons.description_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UploadedDocumentScreen()),
              );
            },
            isEmail: false,
          ),

        // Active → Verified message
        if (lowerStatus == "active")
          VerificationBanner(
            title: "ACCOUNT VERIFIED",
            subtitle: "Your documents are verified and your account\n is active.",
            color: Colors.green,
            icon: Icons.description_outlined,
            onTap: () {
              // You can add navigation here if needed, or leave empty
            },
            isEmail: false,
          ),

        // Blocked → Contact support
        if (lowerStatus == "blocked")
          VerificationBanner(
            title: "ACCOUNT BLOCKED",
            subtitle: "Your account is blocked. Contact support.",
            color: Colors.red,
            icon: Icons.description_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please contact support@example.com")),
              );
            },
            isEmail: false,
          ),

        // Unknown or any other status
        if (!["requested", "active", "blocked"].contains(lowerStatus))
          VerificationBanner(
            title: "UNKNOWN STATUS",
            subtitle: "Please contact support for clarification.",
            color: Colors.grey,
            icon: Icons.description_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please contact support@example.com")),
              );
            },
            isEmail: false,
          ),
      ],
    );
  }
}
