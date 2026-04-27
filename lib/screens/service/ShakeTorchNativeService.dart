import 'package:flutter/services.dart';

class ShakeTorchNativeService {
  static const MethodChannel _channel =
  MethodChannel('shake_torch_channel');

  Future<void> startShakeService() async {
    await _channel.invokeMethod('startShakeService');
  }

  Future<void> stopShakeService() async {
    await _channel.invokeMethod('stopShakeService');
  }

  Future<void> updateShakeIntensity(double intensity) async {
    await _channel.invokeMethod('updateShakeIntensity', {
      'intensity': intensity,
    });
  }
}