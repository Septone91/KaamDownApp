import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:app/widgets/qr_code_widget.dart';
import 'package:app/utils/share_utils.dart';

class ShareQrDialog extends StatelessWidget {
  final String title;
  final String description;
  final String url;
  final Widget? customCard;

  ShareQrDialog({
    Key? key,
    required this.title,
    required this.description,
    required this.url,
    this.customCard,
  }) : super(key: key);

  final GlobalKey _qrKey = GlobalKey();

  Future<void> _copyQrCodeImage(BuildContext context) async {
    try {
      RenderRepaintBoundary? boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        Uint8List pngBytes = byteData.buffer.asUint8List();
        await Pasteboard.writeImage(pngBytes);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QR Code image copied to clipboard!')));
        }
      }
    } catch (e) {
      debugPrint('Error copying QR code image: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to copy QR code image.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      title: Text(title, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onLongPress: () => _copyQrCodeImage(context),
              child: Tooltip(
                message: 'Long press to copy image',
                child: RepaintBoundary(
                  key: _qrKey,
                  child: customCard != null 
                      ? Builder(
                          builder: (context) {
                            // The height of the card becomes its visual width when rotated.
                            // We want the visual width to span about 80% of the screen width.
                            final cardHeight = MediaQuery.of(context).size.width * 0.8;
                            final cardWidth = cardHeight * 1.586;
                            return RotatedBox(
                              quarterTurns: 1,
                              child: SizedBox(
                                width: cardWidth, 
                                height: cardHeight,
                                child: customCard,
                              ),
                            );
                          }
                        )
                      : Container(
                          color: Colors.white, // Ensure a white background for the copied image
                          padding: const EdgeInsets.all(8.0),
                          child: QrCodeWidget(
                            url: url,
                            size: 200,
                          ),
                        ),
                ),
              ),
            ),
            if (customCard == null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        url,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9094A6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(Icons.copy, size: 18, color: Theme.of(context).primaryColor),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('URL copied to clipboard!')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
