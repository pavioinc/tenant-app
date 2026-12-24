import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';

/// The camera, until it reads a QR code. Pops with the code's text.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _done = false;

  void _onDetect(BarcodeCapture capture) {
    // The camera keeps reporting the same code until this screen has gone.
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;
      _done = true;
      Navigator.of(context).pop(value);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan the machine')),
      body: MobileScanner(
        onDetect: _onDetect,
        errorBuilder: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(PavioSpacing.s24),
            child: Text(
              error.errorCode == MobileScannerErrorCode.permissionDenied
                  ? 'Pavio needs the camera to read the code. Allow it in your phone settings.'
                  : 'The camera could not start. Ask the hostel to mark your slot as used.',
              style: PavioText.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
