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
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onLongPress: () => _copyQrCodeImage(context),
            child: Tooltip(
              message: 'Long press to copy image',
              child: RepaintBoundary(
                key: _qrKey,
                child: customCard != null 
                    ? Builder(
                        builder: (context) {
                          final cardWidth = MediaQuery.of(context).size.height * 0.55;
                          final cardHeight = cardWidth / 1.586;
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
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    url,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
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
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              ShareUtils.shareUrl(url, subject: title);
            },
            icon: const Icon(Icons.share),
            label: const Text('Share via App'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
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
