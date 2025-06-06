import 'package:flutter/material.dart';
import 'package:savishclub_vendor/view/screens/legalChat_screen.dart';

import 'ChatWithSupportButton.dart';
import 'coloors.dart';

class LegalQueryCard extends StatelessWidget {
  final dynamic query;

  const LegalQueryCard({Key? key, required this.query}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment(0.50, -1.64),
            end: Alignment(0.50, 1.00),
            colors: [
              AppColors.charcoal,
              const Color(0x19676767)
            ],
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              width: 0.5,
              color: Color(0x5BD4AD55),
            ),
            borderRadius: BorderRadius.circular(14),
          ),

        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                query["legal_issue"] ?? "No Title",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 84,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                          width: 1,
                          color: Color(0xFFD4AD55),
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(query["status"] ?? "Unknown",
                      style: const TextStyle(
                        color: Color(0xFFD4AD55),
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 5,),
                  Text(
                    "Created At: ${query["created_at"] ?? "N/A"}",
                    style: TextStyle(
                      color: const Color(0xFF999999) /* light-grey */,
                      fontSize: 12,
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                "Support Type: ${query["support_type"] ?? "N/A"}",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),



              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: "Description: ",
                      style: TextStyle(
                        color: const Color(0xFFE6E6E6) /* white */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: query["description"] ?? "No Description",
                      style: TextStyle(
                        color: const Color(0xFF999999) /* light-grey */,
                        fontSize: 14,
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10,),

              ChatWithSupportButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LegalChatScreen(supportId: query["id"]),
                    ),
                  );
                },
              ),




            ],
          ),
        ),
      ),
    );
  }

}
