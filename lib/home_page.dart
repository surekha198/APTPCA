import 'package:application_1/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'district_members.dart';
import 'grivences.dart';
import 'member_id_card.dart';
import 'notifications.dart';
import 'view_certificate.dart';
import 'profile_screen.dart';
import 'update_data_form_screen.dart';

class HomePage extends StatefulWidget {
  final String userId;
  final String phone;
  const HomePage({Key? key, required this.userId, required this.phone}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _staggerController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late List<Animation<double>> _buttonAnimations;

  int _currentIndex = 0;

  String fullName = "";
  String address = "";
  String membershipId = "";
  String profileImageUrl = "";
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    print('HomePage initialized with userId: ${widget.userId}, phone: ${widget.phone}');

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _buttonAnimations = List.generate(4, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _staggerController,
        curve: Interval(
          index * 0.15,
          (index * 0.15) + 0.3,
          curve: Curves.easeOutCubic,
        ),
      ));
    });

    _startAnimations();
    _fetchUserProfileData();
  }

  Future<void> _fetchUserProfileData() async {
    try {
      print('Fetching profile data for userId: ${widget.userId}');
      
      final response = await http.get(
        Uri.parse("https://aptpca.in/api/user_profile_by_id.php?user_id=${widget.userId}"),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (data['status'] == 'success') {
          setState(() {
            fullName = data['data']['fullname'] ?? "Unknown User";
            address = data['data']['address']?.toString() ?? "";
            membershipId = data['data']['idcard'] ?? "Unknown ID";
            String imageFileName = data['data']['photo'] ?? 'default.png';
            profileImageUrl = '$imageFileName';
            _isLoading = false;
          });
          return;
        } else {
          print('API Error: ${data['message']}');
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
    
    setState(() {
      _isLoading = false;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to load profile data'),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _staggerController.forward();
  }

  Future<void> _logout() async {
    // Clear stored login data
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_logged_in');
    await prefs.remove('user_id');
    await prefs.remove('phone');

    // Navigate to LoginScreen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen(userId: '')),
      );
    }
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    if (index == 1) {
      print('Navigating to ProfilePage with userId: ${widget.userId}, phone: ${widget.phone}');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfilePage(
            userId: widget.userId,
            phone: widget.phone,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.yellow[300]!,
              Colors.yellow[300]!,
              Colors.yellow[300]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _isLoading
                          ? _buildLoadingWidget()
                          : _buildProfileCard(),
                      const SizedBox(height: 24),
                      _buildActionGrid(),
                      const SizedBox(height: 32),
                      Text(
                        "© 2025 A.P. Tax Practitioners Association",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Spacer(),
          Row(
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
          const Spacer(),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white, size: 24),
                onPressed: () {
                  print('Navigating to NotificationsScreen with userId: ${widget.userId}, phone: ${widget.phone}');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationsScreen(
                        userId: widget.userId,
                        phone: widget.phone,
                        district: '',
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white, size: 24),
                onPressed: _logout,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow[900]!),
            strokeWidth: 2,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading profile...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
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
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: profileImageUrl.isNotEmpty ? NetworkImage(profileImageUrl) : null,
                backgroundColor: Colors.yellow[100],
                onBackgroundImageError: (exception, stackTrace) {
                  print('Profile image error: $exception');
                },
                child: profileImageUrl.isEmpty 
                    ? Icon(Icons.person, size: 50, color: Colors.yellow[900])
                    : null,
              ),
              const SizedBox(height: 12),
              _buildLabeledBox("WELCOME", Colors.yellow[900]!),
              const SizedBox(height: 12),
              Text(
                fullName.isEmpty ? "Loading..." : fullName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              _buildAddressBox(),
              const SizedBox(height: 16),
              _buildMembershipBox(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledBox(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildAddressBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.yellow[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.yellow[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on, color: Colors.yellow[900], size: 18),
              const SizedBox(width: 6),
              Text(
                "Address",
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            address.isEmpty ? "Loading address..." : address,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.yellow[700]!, Colors.yellow[900]!]),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.card_membership, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Column(
            children: [
              Text(
                "Membership ID",
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
              Text(
                membershipId.isEmpty ? "Loading..." : membershipId,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.8,
      children: [
        _buildActionButton(
          "Update My Data",
          Icons.edit,
          Colors.blue[600]!,
          _buttonAnimations[0],
          () {
            print('Navigating to UpdateDataFormScreen with userId: ${widget.userId}, phone: ${widget.phone}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UpdateDataFormScreen(
                  userId: widget.userId,
                  phone: widget.phone,
                ),
              ),
            );
          },
        ),
        _buildActionButton(
          "View Certificate",
          Icons.picture_as_pdf,
          Colors.red[600]!,
          _buttonAnimations[1],
          () {
            print('Navigating to CertificateWidget with userId: ${widget.userId}, phone: ${widget.phone}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CertificateWidget(
                  userId: widget.userId,
                  phone: widget.phone,
                ),
              ),
            );
          },
        ),
        _buildActionButton(
          "Member ID Card",
          Icons.card_membership,
          Colors.purple[600]!,
          _buttonAnimations[2],
          () {
            print('Navigating to MemberIDCardScreen with userId: ${widget.userId}, phone: ${widget.phone}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MemberIDCardScreen(
                  userId: widget.userId,
                  phone: widget.phone,
                ),
              ),
            );
          },
        ),
        _buildActionButton(
          "Membership",
          Icons.verified_user,
          Colors.green[600]!,
          _buttonAnimations[3],
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ComingSoonPage(),
              ),
            );
          },
        ),
        _buildActionButton(
          "District",
          Icons.location_city,
          Colors.red[600]!,
          _buttonAnimations[1],
          () {
            print('Navigating to DistrictForm with userId: ${widget.userId}, phone: ${widget.phone}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DistrictForm(userId: widget.userId, phone: widget.phone),
              ),
            );
          },
        ),
        _buildActionButton(
          "Grievances",
          Icons.help_outline,
          Colors.red[600]!,
          _buttonAnimations[1],
          () {
            print('Navigating to SupportFormApp with userId: ${widget.userId}, phone: ${widget.phone}');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SupportFormApp(userId: widget.userId),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String title,
    IconData icon,
    Color color,
    Animation<double> animation,
    VoidCallback onTap,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.scale(
          scale: animation.value,
          child: Opacity(
            opacity: animation.value,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: color.withOpacity(0.1),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.yellow[800]!.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        selectedItemColor: Colors.yellow[900],
        unselectedItemColor: Colors.grey[500],
        backgroundColor: Colors.white,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 24),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 24),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coming Soon'),
        backgroundColor: Colors.yellow[900],
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'This feature is coming soon!',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}