import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:open_file/open_file.dart';
import 'api/member_id_api.dart';

class MemberIDCardScreen extends StatefulWidget {
  final String userId;
  final String phone;

  const MemberIDCardScreen({
    super.key,
    required this.userId,
    required this.phone,
  });

  @override
  State<MemberIDCardScreen> createState() => _MemberIDCardScreenState();
}

class _MemberIDCardScreenState extends State<MemberIDCardScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? fullname, dob, photo, qrcode, idcard;
  bool isLoading = true;
  bool isDownloading = false;

  // FREE IMAGE PROXY: Converts HEIF → JPG
  String _proxyImage(String url) {
    final encoded = Uri.encodeComponent(url);
    return 'https://images.weserv.nl/?url=$encoded&output=jpg&quality=85&w=500';
  }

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

    _fetchMemberData();
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _animationController.forward();
  }

  Future<void> _fetchMemberData() async {
    try {
      final api = CertificateService();
      final response = await api.fetchMemberData(widget.userId, widget.phone);

      debugPrint('API Response: $response');

      if (response['data'] != null) {
        setState(() {
          fullname = response['data']['fullname'] ?? "Unknown User";
          dob = response['data']['dob'] ?? "N/A";

          String? photoFromApi = response['data']['photo']?.toString().trim();
          if (photoFromApi != null && photoFromApi.isNotEmpty && photoFromApi != 'null') {
            if (photoFromApi.startsWith('https://') || photoFromApi.startsWith('http://')) {
              photo = _proxyImage(photoFromApi);
            } else if (photoFromApi.startsWith('aptpca.in/')) {
              photo = _proxyImage("https://$photoFromApi");
            } else {
              photo = _proxyImage("https://aptpca.in/aptpca/gaptpca/web_images/$photoFromApi");
            }
          } else {
            photo = "https://aptpca.in/aptpca/gaptpca/web_images/default.png";
          }

          String? qrcodeFromApi = response['data']['qrcode']?.toString().trim();
          if (qrcodeFromApi != null && qrcodeFromApi.isNotEmpty && qrcodeFromApi.toLowerCase() != 'null') {
            if (qrcodeFromApi.startsWith('https://') || qrcodeFromApi.startsWith('http://')) {
              qrcode = _proxyImage(qrcodeFromApi);
            } else if (qrcodeFromApi.startsWith('aptpca.in/')) {
              qrcode = _proxyImage("https://$qrcodeFromApi");
            } else {
              qrcode = _proxyImage("https://aptpca.in/aptpca/admin/codes/$qrcodeFromApi");
            }
          } else {
            qrcode = "https://aptpca.in/aptpca/admin/codes/default_qr.png";
          }

          idcard = response['data']['idcard'] ?? "Unknown ID";
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        _showErrorSnackBar('Failed to load data: ${response['message']}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorSnackBar('Network error');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<Uint8List?> _downloadAndConvert(String url) async {
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode != 200) return null;
      final bytes = res.bodyBytes;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      return png?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Convert failed: $e');
      return null;
    }
  }

  Future<void> _downloadIDCard() async {
    if (fullname == null || idcard == null) {
      _showErrorSnackBar('Data not ready');
      return;
    }

    setState(() => isDownloading = true);

    try {
      final pdf = pw.Document();
      final bgBytes = (await rootBundle.load('assets/images/id.png')).buffer.asUint8List();
      final bgImage = pw.MemoryImage(bgBytes);

      final profilePng = await _downloadAndConvert(photo!);
      final qrPng = await _downloadAndConvert(qrcode!);

      const cardWidth = 400.0;
      const cardHeight = cardWidth * 0.63;

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(cardWidth, cardHeight),
          build: (_) => pw.Stack(
            children: [
              pw.Positioned.fill(child: pw.Image(bgImage, fit: pw.BoxFit.contain)),
              pw.Positioned(
                top: 70, left: 20,
                child: pw.Container(
                  width: 100, height: 120,
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.white, width: 2)),
                  child: profilePng != null
                      ? pw.Image(pw.MemoryImage(profilePng), fit: pw.BoxFit.cover)
                      : pw.Container(color: PdfColors.grey300, child: pw.Center(child: pw.Text('Photo'))),
                ),
              ),
              pw.Positioned(
                top: 80, left: 120, right: 100,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  color: PdfColors.white,
                  child: pw.Text(fullname!, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold), maxLines: 2),
                ),
              ),
              pw.Positioned(
                top: 100, left: 140,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(2),
                  color: PdfColors.white,
                  child: pw.Text(dob!, style: pw.TextStyle(fontSize: 7)),
                ),
              ),
              pw.Positioned(
                top: 120, left: 140,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  color: PdfColors.white,
                  child: pw.Text(idcard!, style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
                ),
              ),
              pw.Positioned(
                top: cardHeight * 0.35, right: 30,
                child: pw.Container(
                  width: 50, height: 50,
                  decoration: pw.BoxDecoration(color: PdfColors.white, border: pw.Border.all(color: PdfColors.yellow)),
                  child: qrPng != null
                      ? pw.Image(pw.MemoryImage(qrPng), fit: pw.BoxFit.contain)
                      : pw.Center(child: pw.Text('QR')),
                ),
              ),
            ],
          ),
        ),
      );

      final dir = await getTemporaryDirectory();
      final file = File("${dir.path}/ID_$idcard.pdf");
      await file.writeAsBytes(await pdf.save());

      _showSuccessSnackBar('ID Card downloaded!');
      OpenFile.open(file.path);
    } catch (e) {
      _showErrorSnackBar('Download failed');
    } finally {
      if (mounted) setState(() => isDownloading = false);
    }
  }

  void _showErrorSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red[600], behavior: SnackBarBehavior.floating),
    );
  }

  void _showSuccessSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green[600], behavior: SnackBarBehavior.floating),
    );
  }

  // SAFE IMAGE: No setState() during build
  Widget _buildSafeImage(String? url, double size, IconData icon, {bool circle = false}) {
    if (url == null || url.isEmpty) return _fallback(size, icon, circle);

    return ClipRRect(
      borderRadius: circle ? BorderRadius.circular(size) : BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: Colors.yellow[50],
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (_, __, ___) {
          // DEFER any state update
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // Optional: You can add retry logic here
            }
          });
          return _fallback(size, icon, circle);
        },
      ),
    );
  }

  Widget _fallback(double size, IconData icon, bool circle) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.yellow[50],
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(8),
      ),
      child: Icon(icon, size: size * 0.4, color: Colors.grey[600]),
    );
  }

  Widget _buildAppBar() {
    return Container(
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
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.business, color: Colors.yellow, size: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "APTPCA",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.2,
                    shadows: [Shadow(offset: Offset(0, 1), blurRadius: 2, color: Colors.black26)],
                  ),
                ),
              ],
            ),
            const Align(alignment: Alignment.centerRight, child: SizedBox(width: 56)),
          ],
        ),
      ),
    );
  }

  Widget _buildPositionedIDCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double sw = MediaQuery.of(context).size.width;
        double cw = sw - 32;
        double ch = cw * 0.63;
        if (ch > MediaQuery.of(context).size.height * 0.5) {
          ch = MediaQuery.of(context).size.height * 0.5;
          cw = ch / 0.63;
        }

        return Container(
          width: cw,
          height: ch,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.yellow[200]!, width: 2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.yellow[800]!.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset('assets/images/id.png', fit: BoxFit.contain)),
                Positioned(
                  top: 70, left: 10,
                  child: Container(
                    width: 90, height: 100,
                    decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 2)),
                    child: _buildSafeImage(photo, 90, Icons.person, circle: false),
                  ),
                ),
                Positioned(
                  top: 80, left: 100, right: cw * 0.25,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    color: Colors.white.withOpacity(0.95),
                    child: Text(fullname ?? '', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700), maxLines: 2, textAlign: TextAlign.center),
                  ),
                ),
                Positioned(
                  top: 100, left: 100, right: cw * 0.25,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    color: Colors.white.withOpacity(0.95),
                    child: Text('DOB: ${dob ?? 'N/A'}', style: TextStyle(fontSize: ch * 0.03, fontWeight: FontWeight.w600)),
                  ),
                ),
                Positioned(
                  top: 120, left: 100, right: cw * 0.25,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    color: Colors.white.withOpacity(0.95),
                    child: Text('ID: ${idcard ?? 'N/A'}', style: TextStyle(fontSize: ch * 0.03, fontWeight: FontWeight.w600)),
                  ),
                ),
                Positioned(
                  top: ch * 0.35, right: 30,
                  child: Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.yellow[200]!), borderRadius: BorderRadius.circular(6)),
                    child: _buildSafeImage(qrcode, 50, Icons.qr_code, circle: false),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.yellow[300]!, Colors.yellow[100]!, Colors.white], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Column(
                              children: [
                                const Text("A.P. Tax Practitioners and Consultants Association", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                                const Text("Official Member ID Card", style: TextStyle(fontSize: 14, color: Colors.grey)),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.yellow[800]!.withOpacity(0.2), blurRadius: 16)]),
                                  child: Column(children: [
                                    const Text('Member ID Card', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.amber)),
                                    const SizedBox(height: 16),
                                    _buildPositionedIDCard(),
                                  ]),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: isDownloading ? null : _downloadIDCard,
                                  icon: isDownloading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.download),
                                  label: Text(isDownloading ? "Downloading..." : "Download ID Card"),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow[900], padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                                ),
                                const SizedBox(height: 24),
                                const Text("© 2025 A.P. Tax Practitioners Association", style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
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