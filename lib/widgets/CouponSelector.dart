import 'package:flutter/material.dart';

class CouponSelector extends StatefulWidget {
  @override
  _CouponSelectorState createState() => _CouponSelectorState();
}

class _CouponSelectorState extends State<CouponSelector> {
  String selectedCouponType = 'Manual';
  final couponData = {
    'name': 'Welcome Offer',
    'code': 'SAVE20',
    'appliesTo': 'Product',
    'discount': '20% OFF',
    'minPurchase': '\$50.00',
    'expiry': '12/31/2024',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SELECT COUPON',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white
          ),
        ),

        const SizedBox(height: 20),
        Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(16),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(0.50, -1.64),
              end: Alignment(0.50, 1.00),
              colors: [
                Color(0xFF1C1C1E), // AppColors.charcoal
                Color(0xFF121212), // AppColors.charcoalDark

              ],
            ),
            shape: RoundedRectangleBorder(
              side: const BorderSide(
                width: 0.5,
                color: Color(0x5BD4AD55), // Soft border like original
              ),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                couponData['name']!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE6E6E6), // Light text
                  fontFamily: 'Urbanist',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                couponData['code']!,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF999999),
                  fontFamily: 'Urbanist',
                ),
              ),
              const Divider(
                height: 24,
                thickness: 1,
                color: Color(0xFF2E2E2E), // Subtle divider
              ),
              infoRow('Applies to', couponData['appliesTo']!),
              infoRow('Discount', couponData['discount']!),
              infoRow('Min. purchase', couponData['minPurchase']!),
              infoRow('Exp. date', couponData['expiry']!),
            ],
          ),
        )
      ],
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF999999),
                fontFamily: 'Urbanist',
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFEEB89), // Highlighted value
                fontFamily: 'Urbanist',
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
