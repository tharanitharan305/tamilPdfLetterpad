import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../getTamilFonts.dart';

class DescriptionPage extends StatefulWidget {
  final String title;
  final String date;
  const DescriptionPage({super.key, required this.title, required this.date});

  @override
  State<DescriptionPage> createState() => _DescriptionPageState();
}

class _DescriptionPageState extends State<DescriptionPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _description = TextEditingController();
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;
  double _titleFontSize = 18;
  double _bodyFontSize = 14;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _description.dispose();
    super.dispose();
  }
  Future<Uint8List> generatePDF(
      PdfPageFormat format,
      String title,
      String date,
      String body,
      double titleFontSize,
      double bodyFontSize,
      ) async
  {

    final pdf = pw.Document();

    final fontData = await rootBundle.load('assets/custom_Anand_MuktaMalar.ttf');
    final logoData = await rootBundle.load('assets/logo.jpg');
    final headerData = await rootBundle.load('assets/header.png');
    final footerData = await rootBundle.load('assets/footer.png');
    final signatureData=await rootBundle.load('assets/signature.png');
    final tamilFont = pw.Font.ttf(fontData);
    final header = pw.MemoryImage(headerData.buffer.asUint8List());
    final footer = pw.MemoryImage(footerData.buffer.asUint8List());
    final logo=pw.MemoryImage(logoData.buffer.asUint8List());
    final signature=pw.MemoryImage(signatureData.buffer.asUint8List());
    pdf.addPage(
      pw.MultiPage(


          pageFormat: format,
          margin: pw.EdgeInsets.zero,
          theme: pw.ThemeData(defaultTextStyle: pw.TextStyle(font: tamilFont)),
          header: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Image(header, width: format.width),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text(
                    "தேதி: $date".toPrintPdf,
                    style: pw.TextStyle(
                      fontSize: 14,
                    ),
                  ),
                  pw.SizedBox(width: 10),
                ],
              ),
              pw.SizedBox(height: 10),
            ],
          ),
          footer: (context) => pw.Column(
            children: [
              pw.SizedBox(height: 10),
              pw.Image(footer, width: format.width),
            ],
          ),
          build: (context) {
            return [
              pw.Center(child: pw.Text(title.toPrintPdf,style: pw.TextStyle(fontSize: titleFontSize),),),
              pw.Container(child:   pw.Paragraph(padding: pw.EdgeInsets.all(10),
                text: body.toPrintPdf,
                style: pw.TextStyle(fontSize: bodyFontSize),
              )),
              pw.Spacer(),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end,children: [pw.Image(signature,height: 500,width: 200),])
            ];
          }
      ),
    );

    return pdf.save();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF141E30),
                  Color(0xFF243B55),
                  Color(0xFF6A5AE0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: SlideTransition(
                position: _slideAnim,
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        TweenAnimationBuilder(
                          duration: const Duration(milliseconds: 1000),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          builder: (context, value, child) => Transform.scale(
                            scale: value,
                            child: child,
                          ),
                          child: Material(
                            elevation: 10,
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withOpacity(0.15),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: TextField(
                                  controller: _description,
                                  onChanged: (_) => setState(() {}),
                                  minLines: 10,
                                  maxLines: null,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontFamily: 'Poppins',
                                  ),
                                  keyboardType: TextInputType.multiline,
                                  decoration: InputDecoration(
                                    labelText: "💬 Description",
                                    labelStyle: const TextStyle(
                                        color: Colors.white70, fontFamily: 'Poppins'),
                                    hintText: "Description",
                                    hintStyle: const TextStyle(
                                        color: Colors.white38, fontFamily: 'Poppins'),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SizedBox(height: 24),
                        Card(
                          color: Colors.white.withOpacity(0.1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "📝 Title Font Size",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Slider(
                                  value: _titleFontSize,
                                  min: 14,
                                  max: 40,
                                  divisions: 13,
                                  label: _titleFontSize.toInt().toString(),
                                  onChanged: (val) => setState(() => _titleFontSize = val),
                                ),
                                const Text(
                                  "📃 Body Font Size",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Slider(
                                  value: _bodyFontSize,
                                  min: 10,
                                  max: 30,
                                  divisions: 10,
                                  label: _bodyFontSize.toInt().toString(),
                                  onChanged: (val) => setState(() => _bodyFontSize = val),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          "📄 Preview",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Montserrat',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOutCubic,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              height: 500,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: PdfPreview(
                                build: (format) => generatePDF(
                                  format,
                                  widget.title,
                                  widget.date,
                                  _description.text,
                                  _titleFontSize,
                                  _bodyFontSize,
                                ),
                                pdfFileName: "${widget.title}.pdf",
                                allowSharing: true,
                                allowPrinting: true,
                                canChangeOrientation: false,
                                canChangePageFormat: false,
                                useActions: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
