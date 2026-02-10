import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UpdateDataFormScreen extends StatefulWidget {
  final String userId;
  final String phone;

  const UpdateDataFormScreen({
    super.key,
    required this.userId,
    required this.phone,
  });

  @override
  State<UpdateDataFormScreen> createState() => _UpdateDataFormScreenState();
}

class _UpdateDataFormScreenState extends State<UpdateDataFormScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isLoadingData = true;

  final _fullNameController = TextEditingController();
  final _userIdController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _districtController = TextEditingController();
  final _pincodeController = TextEditingController();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    print('UpdateDataFormScreen initialized with user_id: ${widget.userId}, phone: ${widget.phone}');
    _userIdController.text = widget.userId;

    _fadeController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _startAnimations();
    _fetchUserData();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _userIdController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _pincodeController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    setState(() {
      _isLoadingData = true;
    });

    try {
      print('Fetching user data for user_id: ${widget.userId}');

      final url = 'https://aptpca.in/api/user_profile_by_id.php?user_id=${widget.userId}';
      print('API URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success' && jsonResponse['data'] != null) {
          final userData = jsonResponse['data'];
          print('User Data Keys: ${userData.keys.toList()}');

          setState(() {
            _fullNameController.text = _getFieldValue(userData, ['fullname', 'name', 'full_name']) ?? '';
            _mobileController.text = _getFieldValue(userData, ['mobile', 'mobile_no', 'phone', 'mobile_number']) ?? widget.phone;
            _emailController.text = _getFieldValue(userData, ['email', 'email_id', 'email_address']) ?? '';
            _dobController.text = _getFieldValue(userData, ['dob', 'date_of_birth', 'birth_date']) ?? '';
            _addressController.text = _getFieldValue(userData, ['address', 'residential_address', 'home_address']) ?? '';
            _cityController.text = _getFieldValue(userData, ['city', 'city_name']) ?? '';
            _stateController.text = _getFieldValue(userData, ['state', 'state_name']) ?? '';
            _districtController.text = _getFieldValue(userData, ['district', 'district_name']) ?? '';
            _pincodeController.text = _getFieldValue(userData, ['pincode', 'pin_code', 'postal_code', 'zip_code']) ?? '';
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Data loaded successfully!'),
                backgroundColor: Colors.green[600],
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        } else {
          String errorMessage = jsonResponse['message'] ?? 'Failed to load user data';
          print('API Error: $errorMessage');

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Colors.red[600],
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Server error: ${response.statusCode}'),
              backgroundColor: Colors.red[600],
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    } catch (e) {
      print('Error fetching user data: $e');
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
      }
    }
  }

  String? _getFieldValue(Map<String, dynamic> data, List<String> possibleKeys) {
    for (String key in possibleKeys) {
      if (data.containsKey(key) && data[key] != null) {
        String value = data[key].toString().trim();
        if (value.isNotEmpty && value.toLowerCase() != 'null') {
          return value;
        }
      }
    }
    return null;
  }

  Future<void> _updateUserProfile() async {
    if (!_formKey.currentState!.validate()) {
      print('Form validation failed');
      return;
    }

    if (widget.userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('User ID is missing. Cannot update profile.'),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updateData = <String, String>{};

      String fullName = _fullNameController.text.trim();
      if (fullName.isNotEmpty) updateData['fullname'] = fullName;

      String mobile = _mobileController.text.trim();
      if (mobile.isNotEmpty) updateData['mobile'] = mobile;

      String email = _emailController.text.trim();
      if (email.isNotEmpty) updateData['email'] = email;

      String dob = _dobController.text.trim();
      if (dob.isNotEmpty) updateData['dob'] = dob;

      String address = _addressController.text.trim();
      if (address.isNotEmpty) updateData['address'] = address;

      String city = _cityController.text.trim();
      if (city.isNotEmpty) updateData['city'] = city;

      String state = _stateController.text.trim();
      if (state.isNotEmpty) updateData['state'] = state;

      String district = _districtController.text.trim();
      if (district.isNotEmpty) updateData['district'] = district;

      String pincode = _pincodeController.text.trim();
      if (pincode.isNotEmpty) updateData['pincode'] = pincode;

      if (updateData.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No data provided to update. Please fill at least one field.'),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      print('Final update data being sent: $updateData');
      print('User ID: ${widget.userId}');

      final response = await _sendUpdateRequest(updateData);

      print('Update Response Status: ${response.statusCode}');
      print('Update Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(jsonResponse['message'] ?? 'Profile updated successfully!'),
                backgroundColor: Colors.green[600],
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
            await Future.delayed(const Duration(seconds: 1));
            Navigator.pop(context, true);
          }
        } else {
          String errorMessage = jsonResponse['message'] ?? 'Update failed';
          print('Update API Error: $errorMessage');

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $errorMessage'),
                backgroundColor: Colors.red[600],
                duration: const Duration(seconds: 4),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        }
      } else {
        print('HTTP Error during update: ${response.statusCode}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Server error: ${response.statusCode}'),
              backgroundColor: Colors.red[600],
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    } catch (e) {
      print('Error updating profile: $e');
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<http.Response> _sendUpdateRequest(Map<String, String> updateData) async {
    final url = 'https://aptpca.in/api/update_userprofile_api.php?user_id=${widget.userId}';
    final uri = Uri.parse(url);

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(updateData),
      ).timeout(const Duration(seconds: 30));

      print('Sending POST request to $url');
      print('Request body: ${json.encode(updateData)}');

      return response;
    } catch (e) {
      print('Error in _sendUpdateRequest: $e');
      return http.Response('{"status":"error","message":"Network error: $e"}', 500);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.yellow[900]!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day}-${picked.month}-${picked.year}";
      });
    }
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
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 32,
                          height: 32,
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
                    SizedBox(width: 48), // Balance the layout
                  ],
                ),
              ),
              // Content
              Expanded(
                child: _isLoadingData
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
                              'Loading user data...',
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
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Personal Information
                                      _buildSectionHeader("Personal Information"),
                                      const SizedBox(height: 12),
                                      buildTextField("Full Name", _fullNameController, required: true),
                                      buildTextField(
                                        "Mobile Number",
                                        _mobileController,
                                        keyboardType: TextInputType.phone,
                                        required: true,
                                      ),
                                      buildTextField(
                                        "Email Address",
                                        _emailController,
                                        keyboardType: TextInputType.emailAddress,
                                        required: true,
                                      ),
                                      buildDateField("Date of Birth", _dobController, required: true),
                                      const SizedBox(height: 20),
                                      // Address Information
                                      _buildSectionHeader("Address Information"),
                                      const SizedBox(height: 12),
                                      buildTextField("Address", _addressController, maxLines: 3, required: true),
                                      buildTextField("City", _cityController, required: true),
                                      buildTextField("State", _stateController, required: true),
                                      buildTextField("District", _districtController, required: true),
                                      buildTextField(
                                        "Pincode",
                                        _pincodeController,
                                        keyboardType: TextInputType.number,
                                        required: true,
                                      ),
                                      const SizedBox(height: 24),
                                      // Buttons
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: _isLoading ? null : () {
                                                _fetchUserData();
                                              },
                                              icon: Icon(Icons.refresh, color: Colors.yellow[900], size: 20),
                                              label: Text(
                                                "Refresh Data",
                                                style: TextStyle(
                                                  color: Colors.yellow[900],
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(color: Colors.yellow[900]!),
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            flex: 2,
                                            child: ElevatedButton.icon(
                                              onPressed: _isLoading ? null : _updateUserProfile,
                                              icon: _isLoading
                                                  ? const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                      ),
                                                    )
                                                  : Icon(Icons.save, color: Colors.white, size: 20),
                                              label: Text(
                                                _isLoading ? "Updating..." : "Update Profile",
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.yellow[900],
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                elevation: 8,
                                                shadowColor: Colors.yellow[800]!.withOpacity(0.4),
                                              ),
                                            ),
                                          ),
                                        ],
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
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.yellow[900],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Colors.yellow[900],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
    bool enabled = true,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        enabled: enabled,
        maxLines: maxLines,
        style: TextStyle(
          color: enabled ? Colors.black87 : Colors.grey[600],
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: required ? "$label *" : label,
          labelStyle: TextStyle(
            color: enabled ? Colors.yellow[900] : Colors.grey[500],
            fontSize: 12,
          ),
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
          filled: true,
          fillColor: enabled ? Colors.yellow[50] : Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.yellow[900]!, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.yellow[200]!, width: 1),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[400]!),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red[600]!),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red[600]!, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: maxLines > 1 ? 16 : 12,
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'Please enter $label';
          }

          if (!required && (value == null || value.trim().isEmpty)) {
            return null;
          }

          if (label.toLowerCase().contains('email')) {
            if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
              return 'Please enter a valid email address';
            }
          }

          if (label.toLowerCase().contains('mobile')) {
            String cleanedValue = value!.replaceAll(RegExp(r'[^\d]'), '');
            if (cleanedValue.length != 10) {
              return 'Please enter a valid 10-digit mobile number';
            }
          }

          if (label.toLowerCase().contains('pincode')) {
            String cleanedValue = value!.replaceAll(RegExp(r'[^\d]'), '');
            if (cleanedValue.length != 6) {
              return 'Please enter a valid 6-digit pincode';
            }
          }

          return null;
        },
      ),
    );
  }

  Widget buildDateField(String label, TextEditingController controller, {bool required = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: _selectDate,
        style: const TextStyle(color: Colors.black87, fontSize: 14),
        decoration: InputDecoration(
          labelText: required ? "$label *" : label,
          labelStyle: TextStyle(color: Colors.yellow[900], fontSize: 12),
          suffixIcon: Icon(Icons.calendar_today, color: Colors.yellow[900], size: 18),
          filled: true,
          fillColor: Colors.yellow[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.yellow[900]!, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.yellow[200]!, width: 1),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red[600]!),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.red[600]!, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'Please select $label';
          }
          return null;
        },
      ),
    );
  }
}