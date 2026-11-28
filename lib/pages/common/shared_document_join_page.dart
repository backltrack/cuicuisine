import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

import '../../generated/l10n.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/shared_document_share_page.dart';

/// Join a shared list or menu by code, paste or QR code: same layout as the
/// book join page. Pops with the document id.
class SharedDocumentJoinPage extends StatefulWidget {
  final String title;
  final String label;
  final String failed;

  const SharedDocumentJoinPage({super.key, required this.title, required this.label, required this.failed});

  @override
  State<SharedDocumentJoinPage> createState() => _SharedDocumentJoinPageState();
}

class _SharedDocumentJoinPageState extends State<SharedDocumentJoinPage> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');
  bool _showQr = false;

  bool get _canScan => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    _paste();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final String? id = sharedDocumentIdFromText(await FlutterClipboard.paste());
    if (id != null && mounted) setState(() => _controller.text = id);
  }

  void _onQrViewCreated(QRViewController controller) {
    controller.scannedDataStream.listen((data) {
      final String? id = sharedDocumentIdFromText(data.code ?? '');
      if (id != null && mounted) {
        setState(() {
          _controller.text = id;
          _showQr = false;
        });
      }
    });
  }

  void _submit() {
    final String? id = sharedDocumentIdFromText(_controller.text);
    if (id == null) {
      ToastNotifier().showError(widget.failed);
      return;
    }
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(widget.title)),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MyTextField(
              textEditingController: _controller,
              autofocus: true,
              icon: FontAwesomeIcons.solidKeyboard,
              label: widget.label,
              onSubmit: _submit,
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: ElevatedButton(onPressed: _paste, child: const FaIcon(FontAwesomeIcons.paste, size: 20)),
            ),
            if (_canScan) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: ElevatedButton(
                  onPressed: () => setState(() => _showQr = !_showQr),
                  child: const FaIcon(FontAwesomeIcons.qrcode, size: 20),
                ),
              ),
              const SizedBox(height: 48),
              if (_showQr) SizedBox(width: 300, height: 300, child: QRView(key: _qrKey, onQRViewCreated: _onQrViewCreated)),
            ],
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        label: Text(S.of(context).join_button),
        onPressed: _submit,
      ),
    );
  }
}
