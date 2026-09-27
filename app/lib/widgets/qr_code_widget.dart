import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrCodeWidget extends StatelessWidget {
  final String url;
  final double size;
  final Color backgroundColor;

  const QrCodeWidget({
    super.key,
    required this.url,
    this.size = 200.0,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: size,
        height: size,
        child: QrImageView(
          data: url,
          version: QrVersions.auto,
          size: size,
          backgroundColor: backgroundColor,
        ),
      ),
    );
  }
}
