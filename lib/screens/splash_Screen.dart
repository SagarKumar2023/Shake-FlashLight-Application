import 'package:flutter/material.dart';
import 'package:shake_torch/screens/shakeTorchScreen.dart';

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
      // TODO: change to your HomeScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ShakeTorchScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: Image.asset(
          "assets/images/spash_img.png",
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}