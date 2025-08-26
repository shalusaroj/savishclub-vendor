import 'package:flutter/material.dart';

class NoInternetScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetScreen({Key? key, this.onRetry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const gradientColors = [
      Color(0xFFB27B2B),
      Color(0xFFFFEC8A),
      Color(0xFFB37C2C),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1C),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: gradientColors,
                ).createShader(bounds),
                child: const Icon(
                  Icons.wifi_off,
                  size: 100,
                  color: Colors.white, // Will be replaced by gradient
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'No Internet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You are not connected to the internet.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: onRetry ?? () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: gradientColors,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      color: Color(0xFF545454),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
