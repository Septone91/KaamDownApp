import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:app/services/version_service.dart';
import 'package:app/widgets/update_dialog.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  
  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          alignment: Alignment.center,
          child: Lottie.asset(
            'assets/lottie/Splash_60FPS.json',
            controller: _controller,
            onLoaded: (composition) {
              _controller.duration = composition.duration;
              _controller.forward().whenComplete(() async {
                final status = await VersionService.checkForUpdate();
                if (!mounted) return;
                
                if (status == VersionStatus.forceUpdate) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const UpdateDialog(isMandatory: true),
                  );
                } else if (status == VersionStatus.softUpdate) {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) => const UpdateDialog(isMandatory: false),
                  ).then((_) {
                    if (mounted) widget.onFinish();
                  });
                } else {
                  widget.onFinish();
                }
              });
            },
          ),
        ),
      ),
    );
  }
}
