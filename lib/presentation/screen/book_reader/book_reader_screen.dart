import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../data/model/book_data.dart';

class BookReaderScreen extends StatefulWidget {
  const BookReaderScreen({super.key, required this.data});
  final BookData data;

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  bool isLoading = true;
  String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.data.name),
      ),
      body: SizedBox.expand(
        child: Stack(
          children: [
            SfPdfViewer.network(
              widget.data.pdfUrl,

              onDocumentLoaded: (details) {
                debugPrint(
                  'PDF loaded: ${details.document.pages.count} pages',
                );

                if (mounted) {
                  setState(() {
                    isLoading = false;
                    errorMessage = null;
                  });
                }
              },

              onDocumentLoadFailed: (details) {
                debugPrint('PDF ERROR: ${details.error}');
                debugPrint('DESCRIPTION: ${details.description}');

                if (mounted) {
                  setState(() {
                    isLoading = false;
                    errorMessage = details.description;
                  });
                }
              },
            ),

            if (isLoading)
              const ColoredBox(
                color: Colors.white,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),

            if (errorMessage != null)
              ColoredBox(
                color: Colors.white,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'ERROR:\n$errorMessage',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
