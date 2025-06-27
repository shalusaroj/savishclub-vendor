import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:savishclub_vendor/widgets/coloors.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({Key? key}) : super(key: key);

  @override
  _BarcodeScannerScreenState createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController cameraController = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            cameraController.stop();
            Navigator.pop(context, barcodes.first.rawValue);
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}

class BarcodeInputWithScanner extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final double height;
  final ValueChanged<String>? onChanged;

  const BarcodeInputWithScanner({
    Key? key,
    required this.controller,
    this.hintText = 'Barcode',
    this.height = 55,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.50, -1.64),
          end: Alignment(0.50, 1.00),
          colors: [
            AppColors.charcoal,
            AppColors.charcoalDark,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 1,
          color: const Color(0x5BD4AD55),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged, // 🔁 Connect input changes here
              style: const TextStyle(color: AppColors.greyLight),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            color: AppColors.yellowHead,
            onPressed: () async {
              var status = await Permission.camera.request();
              if (status.isGranted) {
                final String? scannedBarcode = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const BarcodeScannerScreen()),
                );

                if (scannedBarcode != null) {
                  controller.text = scannedBarcode;
                  if (onChanged != null) {
                    onChanged!(scannedBarcode); // 🔁 Trigger onChanged when scanned
                  }
                }
              } else if (status.isDenied) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Camera permission denied. Please enable it in settings.'),
                  ),
                );
              } else if (status.isPermanentlyDenied) {
                openAppSettings();
              }
            },
          ),
        ],
      ),
    );
  }
}
