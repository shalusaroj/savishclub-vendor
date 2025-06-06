import 'package:flutter/material.dart';

import 'FirstPurchasePrompt.dart';
import 'PrivacyNotice.dart';


class UserInfoHeader extends StatelessWidget {
  final String partyName;
  final Animation<double> animation;

  const UserInfoHeader({required this.partyName, required this.animation});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrivacyNotice(partyName: partyName),
        const Spacer(),
        FirstPurchasePrompt(animation: animation),
      ],
    );
  }
}
