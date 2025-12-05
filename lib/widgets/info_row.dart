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
    assert(cardKeys.length == 9, "9 GlobalKeys required");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),

        // ROW 1 — Documents, Products, Khata
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InfoCard(
              key: cardKeys[0],
              title: "Documents",
              imagePath: "assets/images/documents.gif",
              percentage: documentPercentage,
              status: "Done",
              onTap: () async {
                onCardTap(0);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => UploadedDocumentScreen()));
              },
            ),
            InfoCard(
              key: cardKeys[1],
              title: "Products",
              imagePath: "assets/images/product.gif",
              extraNote: (servicesCount + productsCount).toString(),
              subtitle: "Total",
              onTap: () async {
                onCardTap(1);
                await Navigator.push(
                    context, MaterialPageRoute(builder: (_) => GroupsPage()));
              },
            ),
            InfoCard(
              key: cardKeys[2],
              title: "Khata\nBook",
              imagePath: "assets/images/khatabook.gif",
              onTap: () async {
                onCardTap(2);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => KhataBookScreen(reload: true)));
              },
            ),
          ],
        ),

        SizedBox(height: 20),

        // ROW 2 — Analysis, CrossBranding, Content Center
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InfoCard(
              key: cardKeys[3],
              title: "Analysis Report",
              imagePath: "assets/images/anaylis.gif",
              onTap: () async {
                onCardTap(3);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => AnaylisreportScreen()));
              },
            ),
            InfoCard(
              key: cardKeys[4],
              title: "Cross Branding",
              imagePath: "assets/images/cross.gif",
              onTap: () async {
                onCardTap(4);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => CrossBrandingHome()));
              },
            ),
            InfoCard(
              key: cardKeys[5],
              title: "Content Center",
              imagePath: "assets/images/content.gif",
              onTap: () async {
                onCardTap(5);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => VendorContentPage()));
              },
            ),
          ],
        ),

        SizedBox(height: 20),

        Text("Supports",
            style: TextStyle(
                color: Color(0xFFFEEB89),
                fontSize: 18,
                fontWeight: FontWeight.w700)),

        SizedBox(height: 15),

        // ROW 3 — Travel, Financial, Legal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InfoCardSupport(
              key: cardKeys[6],
              title: "Travel Portal",
              imagePath: "assets/images/trav.png",
              onTap: () async {
                onCardTap(6);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TravelListScreen()));
              },
            ),
            InfoCardSupport(
              key: cardKeys[7],
              title: "Financial Support",
              imagePath: "assets/images/fin.png",
              onTap: () async {
                onCardTap(7);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => FinancialSupportScreenList()));
              },
            ),
            InfoCardSupport(
              key: cardKeys[8],
              title: "Legal Support",
              imagePath: "assets/images/Legal.png",
              onTap: () async {
                onCardTap(8);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => LegalSupportListScreen()));
              },
            ),
          ],
        ),

        SizedBox(height: 45),
      ],
    );
  }
}
