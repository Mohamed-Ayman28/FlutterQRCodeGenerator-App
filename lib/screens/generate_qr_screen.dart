import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:code_generator_app/utils/qr_exporter/qr_exporter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class GenerateQrScreen extends StatefulWidget {
  const GenerateQrScreen({super.key});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  final TextEditingController _textController = TextEditingController();
  final GlobalKey _qrBoundaryKey = GlobalKey();

  String _qrData = '';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<Uint8List?> _captureQrBytes() async {
    if (_qrData.isEmpty) {
      return null;
    }

    final boundary = _qrBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      return null;
    }

    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  String _buildFileName() {
    final safeText = _qrData.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
    final truncated = safeText.isEmpty ? 'qr_code' : safeText.substring(0, safeText.length > 24 ? 24 : safeText.length);
    return '${truncated}_${DateTime.now().millisecondsSinceEpoch}.png';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveQrCode() async {
    final bytes = await _captureQrBytes();
    if (bytes == null) {
      _showMessage('Add text or a URL first.');
      return;
    }

    final path = await saveQrCodeImage(bytes, _buildFileName());
    if (!mounted) {
      return;
    }

    if (path == null) {
      _showMessage('Saving QR code is not supported on this platform.');
      return;
    }

    _showMessage('Saved to $path');
  }

  Future<void> _shareQrCode() async {
    final bytes = await _captureQrBytes();
    if (bytes == null) {
      _showMessage('Add text or a URL first.');
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'image/png', name: _buildFileName())],
        text: 'QR code for $_qrData',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07111F), Color(0xFF0D7C7A), Color(0xFFB4F8C8)],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 1100 : constraints.maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(theme: theme),
                        const SizedBox(height: 20),
                        isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _InputPanel(
                                      controller: _textController,
                                      qrData: _qrData,
                                      onChanged: (value) {
                                        setState(() {
                                          _qrData = value.trim();
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 6,
                                    child: _PreviewPanel(
                                      boundaryKey: _qrBoundaryKey,
                                      qrData: _qrData,
                                      onSave: _saveQrCode,
                                      onShare: _shareQrCode,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _InputPanel(
                                    controller: _textController,
                                    qrData: _qrData,
                                    onChanged: (value) {
                                      setState(() {
                                        _qrData = value.trim();
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  _PreviewPanel(
                                    boundaryKey: _qrBoundaryKey,
                                    qrData: _qrData,
                                    onSave: _saveQrCode,
                                    onShare: _shareQrCode,
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withValues(alpha: 0.12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 18)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QR Studio',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create, preview, save, and share QR codes in a responsive workspace designed for mobile and desktop.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputPanel extends StatelessWidget {
  const _InputPanel({
    required this.controller,
    required this.qrData,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String qrData;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withValues(alpha: 0.92),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 26, offset: Offset(0, 16)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Generate content',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter a message, link, contact, or any text you want encoded.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            maxLines: 4,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'Paste text or URL here',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              prefixIcon: const Icon(Icons.qr_code_2_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            ),
          ),
          const SizedBox(height: 16),
          _InfoTile(
            icon: Icons.auto_awesome,
            title: 'Live preview',
            subtitle: qrData.isEmpty ? 'Your QR code will appear instantly here.' : 'Ready to save or share.',
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.devices_rounded,
            title: 'Responsive by design',
            subtitle: 'The layout adapts from compact phones to wide desktop windows.',
          ),
        ],
      ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({
    required this.boundaryKey,
    required this.qrData,
    required this.onSave,
    required this.onShare,
  });

  final GlobalKey boundaryKey;
  final String qrData;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withValues(alpha: 0.1),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 30, offset: Offset(0, 18)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Preview',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Icon(Icons.rocket_launch_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: RepaintBoundary(
              key: boundaryKey,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: qrData.isEmpty
                    ? const _EmptyPreview(key: ValueKey('empty'))
                    : Column(
                        key: const ValueKey('qr'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          QrImageView(
                            data: qrData,
                            size: 250,
                            backgroundColor: Colors.white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Color(0xFF0F766E),
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Color(0xFF0B1324),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Scan-ready code',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: const Color(0xFF0B1324),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Saved as a crisp PNG for sharing and downloads.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 180,
                child: FilledButton.icon(
                  onPressed: qrData.isEmpty ? null : onSave,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Save QR Code'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: OutlinedButton.icon(
                  onPressed: qrData.isEmpty ? null : onShare,
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Share QR Code'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFF5F7FA), Color(0xFFE8EEF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFD8E1EA)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.qr_code_scanner_rounded, size: 56, color: Color(0xFF5D6B7D)),
          SizedBox(height: 12),
          Text(
            'Your QR canvas is waiting',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF223048)),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F4F0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF0F766E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}