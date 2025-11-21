import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import '../../application/providers/resume_provider.dart';
import '../../core/services/pdf_service.dart';
import '../../core/services/template_service.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({super.key});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  Uint8List? _pdfData;
  bool _isGenerating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generatePdf();
  }

  Future<void> _generatePdf() async {
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final resume = ref.read(currentResumeProvider);
      final template = TemplateService.getTemplateById(resume.templateId ?? '') ??
          TemplateService.getDefaultTemplate();
      final colorScheme = TemplateService.getColorSchemeById(resume.colorSchemeId ?? '') ??
          TemplateService.getDefaultColorScheme();

      final pdfService = PdfService();
      final pdfData = await pdfService.generateResumePdf(
        resumeData: resume,
        template: template,
        colorScheme: colorScheme,
      );

      if (mounted) {
        setState(() {
          _pdfData = pdfData;
          _isGenerating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generatePdf,
            tooltip: 'Regenerate',
          ),
          if (_pdfData != null)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _share,
              tooltip: 'Share',
            ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _pdfData != null
          ? FloatingActionButton.extended(
              onPressed: _print,
              icon: const Icon(Icons.print),
              label: const Text('Print/Save'),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isGenerating) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Generating your resume...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error generating PDF', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generatePdf,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_pdfData == null) {
      return const Center(
        child: Text('No PDF data available'),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Preview your resume below. You can print or share it.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PdfPreview(
            build: (format) => _pdfData!,
            allowPrinting: true,
            allowSharing: true,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
          ),
        ),
      ],
    );
  }

  Future<void> _print() async {
    if (_pdfData == null) return;

    await Printing.layoutPdf(
      onLayout: (format) async => _pdfData!,
    );
  }

  Future<void> _share() async {
    if (_pdfData == null) return;

    final resume = ref.read(currentResumeProvider);
    final fileName = '${resume.personalInfo.fullName.replaceAll(' ', '_')}_Resume.pdf';

    await Printing.sharePdf(
      bytes: _pdfData!,
      filename: fileName,
    );
  }
}
