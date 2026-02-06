import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

import '../widgets/sptc_app_bar.dart';

class PdfViewPage extends StatefulWidget {
  final String pdfUrl;

  const PdfViewPage({Key? key, required this.pdfUrl}) : super(key: key);

  @override
  State<PdfViewPage> createState() => _PdfViewPageState();
}

class _PdfViewPageState extends State<PdfViewPage> {
  PdfControllerPinch? _pdfController;
  String _localPath = "";
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _preparePdf();
  }

  Future<void> _preparePdf() async {
    try {
      final file = await _downloadPdf(widget.pdfUrl);

      // Cria o controller do pdfx a partir de arquivo local

      if (!mounted) return;
      setState(() {
        _localPath = file.path;
        _pdfController = PdfControllerPinch(
          document: PdfDocument.openFile(file.path),
        );

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<File> _downloadPdf(String url) async {
    final dir = await getApplicationDocumentsDirectory();

    // Nome SEMPRE seguro
    final safeName = "doc_${DateTime.now().millisecondsSinceEpoch}.pdf";
    final file = File("${dir.path}/$safeName");

    final client = HttpClient();
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();

    if (response.statusCode != 200) {
      throw Exception("Falha ao baixar PDF (HTTP ${response.statusCode})");
    }

    final bytes = await consolidateHttpClientResponseBytes(response);
    await file.writeAsBytes(bytes, flush: true);

    return file;
  }


  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: const SptcAppBar(
          titleText: 'PDF',
          backgroundColor: Colors.black,
          titleColor: Colors.white,
          titleFontSize: 35,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            "Não foi possível abrir o PDF.\n\nErro:\n$_error\n\nURL:\n${widget.pdfUrl}",
          ),
        ),
      );
    }

    if (_pdfController == null || _localPath.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("PDF indisponível.")),
      );
    }

    return Scaffold(
      appBar: const SptcAppBar(
        titleText: 'PDF',
        backgroundColor: Colors.black,
        titleColor: Colors.white,
        titleFontSize: 35,
        showBack: true,
        backIconColor: Colors.white,
        backIconSize: 30,
      ),
      body: PdfViewPinch(
        controller: _pdfController!,
        onDocumentError: (err) {
          setState(() => _error = err.toString());
        },
      ),
    );
  }
}
