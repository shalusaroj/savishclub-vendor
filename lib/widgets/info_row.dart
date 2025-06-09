import 'package:flutter/material.dart';
import '../view/screens/Legal_list.dart';
import '../view/screens/anaylisreport.dart';
import '../view/screens/content_center.dart';
import '../view/screens/crossbranding_home.dart';
import '../view/screens/financial_list.dart';
import '../view/screens/groups.dart';
import '../view/screens/khata_book_screen.dart';
import '../view/screens/product_service_list.dart';
import '../view/screens/traval_list.dart';
import '../view/screens/upload_document.dart';
import 'info_card.dart';

class InfoRow extends StatelessWidget {
  final int documentsCount;
  final int productsCount;

  const InfoRow({Key? key, required this.documentsCount, required this.productsCount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InfoCard(
              title: "Documents",
              count: documentsCount,
              imagePath: "assets/images/doc.png",
              percentage: "10%",
              status: "Pending",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => UploadedDocumentScreen()));
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Products",
              imagePath: "assets/images/service.png",
              extraNote: '100', // This is the new optional field
              subtitle: "Total product",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => GroupsPage()));
              },
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          children: [
            InfoCard(
              title: "Khata Book",
              imagePath: "assets/images/book.png",
              subtitle: "Supplier & Customer’s\ndues",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => KhataBookScreen(reload: true)));
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Analysis Report",
              imagePath: "assets/images/bar-chart.png",
              subtitle: "Overview & Sales report",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AnaylisreportScreen()));
              },
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          children: [
            InfoCard(
              title: "Cross Branding",
              imagePath: "assets/images/Handshake.png",
              subtitle: "Supplier & Customer’s dues",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => CrossBrandingHome()));
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Travel Portal",
              imagePath: "assets/images/trav.png",
              subtitle: "Ticket booking",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TravelListScreen()));
              },
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          children: [
            InfoCard(
              title: "Financial Support",
              imagePath: "assets/images/fin.png",
              subtitle: "Loans and funding help",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => FinancialSupportScreenList()));
              },
            ),
            const SizedBox(width: 15),
            InfoCard(
              title: "Legal Support",
              imagePath: "assets/images/Legal.png",
              subtitle: "Legal services and advice",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => LegalSupportListScreen()));
              },
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          children: [
          InfoCard(
          title: "Content Center",
          imagePath: "assets/images/conentcenter.png",
          subtitle: "Upload you post or video on social media",
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => VendorContentPage()));
          },
        ),],),
        SizedBox(height: 20),




      ],
    );
  }
}