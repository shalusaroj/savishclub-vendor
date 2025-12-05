import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/SplashViewModel.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      final viewModel = Provider.of<SplashViewModel>(context, listen: false);
      viewModel.initializeState(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image.asset(
          'assets/images/splaash.gif',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
