import 'package:flutter/material.dart';
import '../view/screens/Legal_list.dart';
import '../view/screens/anaylisreport.dart';
import '../view/screens/content_center.dart';
import '../view/screens/crossbranding_home.dart';
import '../view/screens/financial_list.dart';
import '../view/screens/groups.dart';
import '../view/screens/khata_book_screen.dart';
import '../view/screens/traval_list.dart';
import '../view/screens/upload_document.dart';
import 'info_card.dart';
import 'info_card_support.dart';

class InfoRow extends StatelessWidget {
  final int documentsCount;
  final int productsCount;
  final int servicesCount;
  final String documentPercentage;
  final ValueChanged<int> onCardTap;
  final List<GlobalKey> cardKeys;

  const InfoRow({
    Key? key,
    required this.documentsCount,
    required this.productsCount,
    required this.servicesCount,
    required this.documentPercentage,
    required this.onCardTap,
    required this.cardKeys,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    assert(cardKeys.length >= 9, 'Not enough GlobalKeys provided for all InfoCards.');

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10,),
        Container(
          width: double.infinity,
          height: 225,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.50, -0.00),
              end: Alignment(0.50, 1.00),
              colors: [
                Color(0x00212121),
                Color(0xFF161616),
              ],
            ),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                width: 0.50,
                color: Color(0xFFB27B2B),
              ),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InfoCard(
                      key: cardKeys[0],
                      title: "Documents",
                      imagePath: "assets/images/documents.gif", // GIF path
                      percentage: documentPercentage,
                      status: "Done",
                      onTap: () async {
                        onCardTap(0);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UploadedDocumentScreen(),
                          ),
                        );
                      },
                    ),
                    InfoCard(
                      key: cardKeys[1],
                      title: "Products",
                      imagePath: "assets/images/product.gif",
                      extraNote: (servicesCount + productsCount).toString(),
                      subtitle: "Total product",
                      onTap: () async {
                        onCardTap(1);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GroupsPage(),
                          ),
                        );
                      },
                    ),
                    InfoCard(
                      key: cardKeys[2],
                      title: "Khata\nBook",
                      imagePath: "assets/images/khatabook.gif",
                      onTap: () async {
                        onCardTap(2);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => KhataBookScreen(reload: true),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InfoCard(
                      key: cardKeys[3],
                      title: "Analysis Report",
                      imagePath: "assets/images/anaylis.gif",
                      onTap: () async {
                        onCardTap(3);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AnaylisreportScreen(),
                          ),
                        );
                      },
                    ),
                    InfoCard(
                      key: cardKeys[4],
                      title: "Cross Branding",
                      imagePath: "assets/images/cross.gif",
                      onTap: () async {
                        onCardTap(4);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CrossBrandingHome(),
                          ),
                        );
                      },
                    ),
                    InfoCard(
                      key: cardKeys[8],
                      title: "Content Center",
                      imagePath: "assets/images/content.gif",
                      onTap: () async {
                        onCardTap(8);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VendorContentPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 15),
        Text(
          'Supports',
          style: TextStyle(
            color: const Color(0xFFFEEB89) /* head */,
            fontSize: 18,
            fontFamily: 'Urbanist',
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            InfoCardSupport(
              key: cardKeys[5], // Assign key
              title: "Travel Portal",
              imagePath: "assets/images/trav.png",
              onTap: () async { // Make onTap async
                onCardTap(5);
                await Navigator.push(context, MaterialPageRoute(builder: (context) => TravelListScreen()));
              },
            ),

            InfoCardSupport(
              key: cardKeys[6], // Assign key
              title: "Financial Support",
              imagePath: "assets/images/fin.png",
              onTap: () async { // Make onTap async
                onCardTap(6);
                await Navigator.push(context, MaterialPageRoute(builder: (context) => FinancialSupportScreenList()));
              },
            ),
            const SizedBox(width: 15),
            InfoCardSupport(
              key: cardKeys[7], // Assign key
              title: "Legal Support",
              imagePath: "assets/images/Legal.png",
              onTap: () async { // Make onTap async
                onCardTap(7);
                await Navigator.push(context, MaterialPageRoute(builder: (context) => LegalSupportListScreen()));
              },
            ),
          ],
        ),

        SizedBox(height: 45),
      ],
    );
  }
}