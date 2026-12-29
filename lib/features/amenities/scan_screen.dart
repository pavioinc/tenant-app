import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_fit.dart';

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
      appBar: AppBar(title: PavioAppBarTitle(context.l10n.amenitiesScanTitle)),
      body: MobileScanner(
        onDetect: _onDetect,
        errorBuilder: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(PavioSpacing.s24),
            child: Text(
              error.errorCode == MobileScannerErrorCode.permissionDenied
                  ? context.l10n.amenitiesCameraPermission
                  : context.l10n.amenitiesCameraFailed,
              style: PavioText.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
