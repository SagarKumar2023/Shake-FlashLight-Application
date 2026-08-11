import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shake_torch/screens/service/ShakeTorchController.dart';
import 'package:shake_torch/screens/splash_Screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ShakeTorchController()..init(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: "Shake Flashlight",
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
