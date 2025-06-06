import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../view/screens/account_screen/account_screen.dart';

class SettingsActionBar extends StatelessWidget {
  const SettingsActionBar({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: ShapeDecoration(
        color: const Color(0xFF303030),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.50,
            color: Color(0x5BD4AD55),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x1EBDC5D3),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionItem(
            imagePath: 'assets/images/share.png',
            subtitle: 'Share the app',
            onTap: () {
              Share.share(
                'Check out this amazing app: [Your App Name]! Download it now: https://example.com',
                subject: 'Share the app!',
              );
            },
          ),
          _buildVerticalDivider(),
          _buildActionItem(
            imagePath: 'assets/images/privcy.png',
            subtitle: 'Account privacy',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountScreen()),
              );
            },
          ),
          _buildVerticalDivider(),
          _buildActionItem(
            imagePath: 'assets/images/log-out.png',
            subtitle: 'Logout',
            onTap: onLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required String imagePath,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFB0B0B0),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'Urbanist',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1.5,
      height: 48,
      color: const Color(0x5BD4AD55),
    );
  }
}
