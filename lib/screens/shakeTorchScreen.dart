import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shake_torch/screens/service/ShakeTorchController.dart';
import 'package:shake_torch/utils/colors_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShakeTorchScreen extends StatefulWidget {
  @override
  State<ShakeTorchScreen> createState() => _ShakeTorchScreenState();
}

class _ShakeTorchScreenState extends State<ShakeTorchScreen> {

  Future<void> _requestInitialPermissions() async {
    final cameraStatus = await Permission.camera.request();

    if (cameraStatus.isDenied || cameraStatus.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    final notificationStatus = await Permission.notification.request();

    if (notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
  }

  Future<void> _enableService(BuildContext context) async {
    final cameraStatus = await Permission.camera.status;
    final notificationStatus = await Permission.notification.status;

    if (!cameraStatus.isGranted || !notificationStatus.isGranted) {
      await _requestInitialPermissions();
      return;
    }

    if (!context.mounted) return;
    await context.read<ShakeTorchController>().startService();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestInitialPermissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShakeTorchController>();
    final bool isRunning = controller.isRunning;

    return Scaffold(
      backgroundColor: ColorsUtils.deepDark,
      appBar: AppBar(
        backgroundColor: Colors.white,
        toolbarHeight: 3,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal:15, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.bolt, color: ColorsUtils.neonYellow, size: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: const Text("V 1.0.0", style: TextStyle(color: Colors.white38, fontSize: 10)),
                      )
                    ],
                  ),
                ),

                // --- POWER BUTTON SECTION ---
                Column(
                  children: [
                    GestureDetector(
                      onTap: controller.isLoading ? null : () async {
                        if (isRunning) {
                          await controller.stopService();
                        } else {
                          await _enableService(context);
                          await checkAndShowRateDialog(context);
                        }
                      },
                      child: _GlowingButton(active: isRunning),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isRunning ? "SYSTEM ACTIVE" : "SYSTEM READY",
                      style: TextStyle(
                        color: isRunning ? ColorsUtils.neonBlue : Colors.white38,
                        letterSpacing: 4,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),

                _intensitySection(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _intensitySection(BuildContext context) {
    final controller = context.watch<ShakeTorchController>();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: ColorsUtils.glassBackground,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("SENSITIVITY", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              Text("${(controller.intensity * 100).toInt()}%", style: const TextStyle(color: ColorsUtils.neonBlue, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ColorsUtils.neonBlue,
              inactiveTrackColor: Colors.white10,
              trackHeight: 2,
              thumbColor: Colors.white,
              thumbShape: _CustomThumbShape(),
              overlayColor: ColorsUtils.neonBlue.withOpacity(0.1),
            ),
            child: Slider(
              padding: EdgeInsets.zero,
              min: 0.0,
              max: 1.0,
              value: controller.intensity,
              onChanged: controller.updateIntensity,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("LIGHT SHAKE", style: TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.w800)),
              Text("HARD SHAKE", style: TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }

  void showRateDialog(BuildContext context) {
    int selectedRating = 0;
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            contentPadding: EdgeInsets.only(left: 12,right: 12,top: 15,bottom: 15),
            backgroundColor: Color(0xFF161B22),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: BorderSide(color: Colors.white10)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: ColorsUtils.neonYellow, size: 40),
                const SizedBox(height: 20),
                const Text("Enjoying Shake Torch?", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text("Your 5-star rating helps us keep the lights on!", textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) => IconButton(
                    icon: Icon(index < selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: index < selectedRating ? ColorsUtils.neonYellow : Colors.white24, size: 35),
                    onPressed: () => setState(() => selectedRating = index + 1),
                  )),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: selectedRating == 0 ? null : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorsUtils.neonBlue,
                      disabledBackgroundColor: Colors.white10,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text("SUBMIT FEEDBACK", style: TextStyle(color: ColorsUtils.deepDark, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  ),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("May be Later", style: TextStyle(color: Colors.white38))),
              ],
            ),
          );
        }),
      ),
    );
  }


  Future<void> checkAndShowRateDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool("rate_dialog_shown") ?? false)) {
      showRateDialog(context);
      await prefs.setBool("rate_dialog_shown", true);
    }
  }
}

// --- CUSTOM ANIMATED BUTTON COMPONENT ---
class _GlowingButton extends StatelessWidget {
  final bool active;
  const _GlowingButton({required this.active});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: 220, width: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ColorsUtils.deepDark,
        boxShadow: [
          BoxShadow(color: active ? ColorsUtils.neonBlue.withOpacity(0.3) : Colors.black, blurRadius: active ? 50 : 20, spreadRadius: active ? 10 : 0),
          BoxShadow(color: active ? ColorsUtils.neonBlue.withOpacity(0.1) : Colors.transparent, blurRadius: 100, spreadRadius: 20),
        ],
        border: Border.all(color: active ? ColorsUtils.neonBlue : Colors.white10, width: 1.5),
      ),
      child: Center(
        child: Icon(Icons.power_settings_new_rounded, size: 100, color: active ? ColorsUtils.neonBlue : Colors.white10),
      ),
    );
  }
}

// --- CUSTOM SLIDER THUMB ---
class _CustomThumbShape extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(20, 20);
  @override
  void paint(PaintingContext context, Offset center, {required Animation<double> activationAnimation, required Animation<double> enableAnimation, required bool isDiscrete, required TextPainter labelPainter, required RenderBox parentBox, required SliderThemeData sliderTheme, required TextDirection textDirection, required double value, required double textScaleFactor, required Size sizeWithOverflow}) {
    final Canvas canvas = context.canvas;
    canvas.drawCircle(center, 12, Paint()..color = ColorsUtils.neonBlue.withOpacity(0.2));
    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
  }
}
