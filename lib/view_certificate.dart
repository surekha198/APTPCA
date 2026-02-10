import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'api/certificate_api.dart';

class CertificateWidget extends StatefulWidget {
  final String userId;
  final String phone;

  const CertificateWidget({
    super.key,
    required this.userId,
    required this.phone,
  });

  @override
  _CertificateWidgetState createState() => _CertificateWidgetState();
}

class _CertificateWidgetState extends State<CertificateWidget> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String? fullname;
  String? idcard;
  String? validity;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _fetchCertificateData();
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _animationController.forward();
  }

  Future<void> _fetchCertificateData() async {
    print('Starting certificate data fetch...');
    print('UserId: ${widget.userId}');
    print('Phone: ${widget.phone}');
    
    try {
      final api = CertificateService();
      print('CertificateService instance created');
      
      final response = await api.fetchMemberName(widget.userId, widget.phone);
      print('Full API Response: $response');
      print('Response type: ${response.runtimeType}');

      print('Response keys: ${response.keys.toList()}');
    
      if (response['status'] == 'success') {
        print('Status is success');
        
        if (response['data'] != null) {
          print('Found nested data object: ${response['data']}');
          final data = response['data'];
          
          setState(() {
            fullname = data['fullname']?.toString() ?? 'Unknown Member';
            idcard = data['idcard']?.toString() ?? 'N/A';
            validity = data['validity']?.toString() ?? 'N/A';
            isLoading = false;
            errorMessage = '';
          });
          print('Updated from nested data - Name: $fullname, ID: $idcard, Validity: $validity');
        } else {
          print('No nested data, trying direct extraction');
          setState(() {
            fullname = response['fullname']?.toString() ?? 'Unknown Member';
            idcard = response['idcard']?.toString() ?? 'N/A';
            validity = response['validity']?.toString() ?? 'N/A';
            isLoading = false;
            errorMessage = '';
          });
          print('Updated from direct response - Name: $fullname, ID: $idcard, Validity: $validity');
        }
      } else {
        print('Status is not success. Status: ${response['status']}');
        print('Message: ${response['message']}');
        setState(() {
          fullname = 'API Error';
          idcard = 'N/A';
          validity = 'N/A';
          isLoading = false;
          errorMessage = response['message']?.toString() ?? 'Unknown API error';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message']?.toString() ?? 'Failed to load certificate data'),
              backgroundColor: Colors.red[600],
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('Exception caught: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        fullname = 'Exception occurred';
        idcard = 'N/A';
        validity = 'N/A';
        isLoading = false;
        errorMessage = 'Exception: $e';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Network error: ${e.toString()}'),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _downloadCertificate() async {
    final pdf = pw.Document();

    final imageBytes = await rootBundle.load('assets/images/surekha.png');
    final image = pw.MemoryImage(imageBytes.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(450, 300), // Match image dimensions
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              pw.Image(
                image,
                fit: pw.BoxFit.cover,
                width: 450,
                height: 300,
              ),
              pw.Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: pw.Text(
                  fullname ?? 'N/A',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromInt(0xFF000000),
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Positioned(
                top: 70,
                left: 60,
                child: pw.Text(
                  idcard ?? 'N/A',
                  style: pw.TextStyle(
                    fontSize: 6,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromInt(0xFF000000),
                  ),
                ),
              ),
              pw.Positioned(
                bottom: 30,
                left: 50,
                right: 40,
                child: pw.Text(
                  validity ?? 'N/A',
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColor.fromInt(0xFF000000),
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/certificate.pdf");
    await file.writeAsBytes(await pdf.save());
    OpenFile.open(file.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.yellow[300]!, Colors.yellow[100]!, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.yellow[900],
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.yellow[800]!.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Back button aligned to the left
                    Positioned(
                      left: 0,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white, size: 24),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    // Centered logo and name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 50,
                          height: 50,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.business, color: Colors.white, size: 32);
                          },
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "APTPCA",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    // Refresh button aligned to the right
                    Positioned(
                      right: 0,
                      child: IconButton(
                        icon: Icon(Icons.refresh, color: Colors.white, size: 24),
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                          });
                          _fetchCertificateData();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow[900]!),
                              strokeWidth: 2,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Loading certificate data...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "A.P. Tax Practitioners and Consultants Association",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey[800],
                                      letterSpacing: 0.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Professional Excellence in Tax Services",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.yellow[800]!.withOpacity(0.2),
                                          blurRadius: 16,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          'Certificate of Membership',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.yellow[900],
                                            letterSpacing: 0.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 16),
                                        Container(
                                          width: double.infinity,
                                          height: 200,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.yellow[200]!,
                                              width: 2,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                Image.asset(
                                                  'assets/images/surekha.png',
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Container(
                                                      color: Colors.yellow[50],
                                                      child: const Center(
                                                        child: Text(
                                                          'Image not found',
                                                          style: TextStyle(color: Colors.grey),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                Positioned(
                                                  bottom: 65,
                                                  left: 0,
                                                  right: 0,
                                                  child: Text(
                                                    fullname ?? 'Loading...',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.black,
                                                      shadows: [
                                                        Shadow(
                                                          blurRadius: 3,
                                                          color: Colors.white,
                                                          offset: Offset(1, 1),
                                                        ),
                                                      ],
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 40,
                                                  left: 40,
                                                  child: Text(
                                                    idcard ?? 'Loading...',
                                                    style: TextStyle(
                                                      fontSize: 4,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.black,
                                                      shadows: [
                                                        Shadow(
                                                          blurRadius: 3,
                                                          color: Colors.white,
                                                          offset: Offset(1, 1),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  bottom: 10,
                                                  left: 40,
                                                  right: 20,
                                                  child: Text(
                                                    validity ?? 'Loading...',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.black,
                                                      shadows: [
                                                        Shadow(
                                                          blurRadius: 3,
                                                          color: Colors.white,
                                                          offset: Offset(1, 1),
                                                        ),
                                                      ],
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Valid Certificate • Issued by A.P. Tax Practitioners Association',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  AnimatedBuilder(
                                    animation: _animationController,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: _animationController.value,
                                        child: Opacity(
                                          opacity: _animationController.value,
                                          child: ElevatedButton.icon(
                                            onPressed: _downloadCertificate,
                                            icon: Icon(Icons.download, color: Colors.white, size: 20),
                                            label: Text(
                                              "Download Certificate",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.yellow[900],
                                              padding: const EdgeInsets.symmetric(
                                                vertical: 14,
                                                horizontal: 24,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              elevation: 8,
                                              shadowColor: Colors.yellow[800]!.withOpacity(0.4),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    "© 2025 A.P. Tax Practitioners Association",
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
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
        ),
      ),
    );
  }
}