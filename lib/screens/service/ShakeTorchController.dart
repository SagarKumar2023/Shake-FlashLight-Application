import 'package:flutter/foundation.dart';
import 'package:shake_torch/screens/service/ShakeTorchNativeService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShakeTorchController extends ChangeNotifier {
  final ShakeTorchNativeService _nativeService = ShakeTorchNativeService();

  static const String _serviceRunningKey = "shake_service_running";
  static const String _intensityKey = "shake_intensity";

  bool isRunning = false;
  bool isLoading = false;
  double intensity = 0.5;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    intensity = prefs.getDouble(_intensityKey) ?? 0.5;
    isRunning = prefs.getBool(_serviceRunningKey) ?? false;

    notifyListeners();

    if (isRunning) {
      await _nativeService.startShakeService();
      await _nativeService.updateShakeIntensity(intensity);
    }
  }

  Future<void> startService() async {
    isLoading = true;
    notifyListeners();

    try {
      await _nativeService.startShakeService();
      await _nativeService.updateShakeIntensity(intensity);

      isRunning = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_serviceRunningKey, true);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> stopService() async {
    isLoading = true;
    notifyListeners();

    try {
      await _nativeService.stopShakeService();

      isRunning = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_serviceRunningKey, false);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateIntensity(double value) async {
    intensity = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_intensityKey, value);

    if (isRunning) {
      await _nativeService.updateShakeIntensity(value);
    }
  }
}