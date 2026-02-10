import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'api/signup_api_service.dart'; // Import the API service
import 'home_page.dart'; // Import HomePage for navigation

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final SignUpApiService _apiService = SignUpApiService(); // Instantiate API service

  // Controllers for form fields
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController fatherHusbandNameController = TextEditingController();
  final TextEditingController motherNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController panCardController = TextEditingController();
  final TextEditingController aadharCardController = TextEditingController();
  final TextEditingController enrollmentNoController = TextEditingController();
  final TextEditingController professionSinceController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController nomineeNameController = TextEditingController();
  final TextEditingController nomineeRelationController = TextEditingController();
  final TextEditingController nomineeAddressController = TextEditingController();
  final TextEditingController nomineeMobileController = TextEditingController();
  final TextEditingController nomineeEmailController = TextEditingController();

  // State variables
  String gender = "Male";
  String qualification = "Graduation";
  String enrollment = "GST Practitioner";
  File? _selectedImage; // To store the selected image
  final ImagePicker _picker = ImagePicker(); // ImagePicker instance

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 75));
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    fatherHusbandNameController.dispose();
    motherNameController.dispose();
    dobController.dispose();
    addressController.dispose();
    stateController.dispose();
    districtController.dispose();
    pincodeController.dispose();
    mobileController.dispose();
    emailController.dispose();
    panCardController.dispose();
    aadharCardController.dispose();
    enrollmentNoController.dispose();
    professionSinceController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nomineeNameController.dispose();
    nomineeRelationController.dispose();
    nomineeAddressController.dispose();
    nomineeMobileController.dispose();
    nomineeEmailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: Colors.yellow[900]!),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.day}-${picked.month}-${picked.year}";
      });
    }
  }

  Future<void> _pickImage() async {
    // Show dialog to choose between camera and gallery
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Select Image Source",
          style: TextStyle(color: Colors.yellow[900], fontWeight: FontWeight.bold),
        ),
        content: const Text("Choose whether to take a photo or select from gallery."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text(
              "Camera",
              style: TextStyle(color: Colors.yellow[900]),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text(
              "Gallery",
              style: TextStyle(color: Colors.yellow[900]),
            ),
          ),
        ],
      ),
    );

    if (source != null) {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    }
  }

  Future<void> _showAadhaarErrorDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Aadhaar Number Already Registered",
          style: TextStyle(color: Colors.red[600], fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "The Aadhaar number you entered is already registered. Please use a different Aadhaar number or contact support to resolve this issue.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                aadharCardController.clear(); // Clear the Aadhaar field
              });
            },
            child: Text(
              "Try Again",
              style: TextStyle(color: Colors.yellow[900]),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              print('User chose to contact support');
              // Optionally navigate to a support page
            },
            child: Text(
              "Contact Support",
              style: TextStyle(color: Colors.yellow[900]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    print('Submit button clicked');
    // Debug validation for each field
    print('Validating form fields:');
    print('First Name: ${firstNameController.text.isEmpty ? "empty" : firstNameController.text}');
    print('Last Name: ${lastNameController.text.isEmpty ? "empty" : lastNameController.text}');
    print('Father/Husband Name: ${fatherHusbandNameController.text.isEmpty ? "empty" : fatherHusbandNameController.text}');
    print('Mother Name: ${motherNameController.text.isEmpty ? "empty" : motherNameController.text}');
    print('DOB: ${dobController.text.isEmpty ? "empty" : dobController.text}');
    print('Email: ${emailController.text.isEmpty ? "empty" : emailController.text}, Valid: ${RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailController.text)}');
    print('PAN: ${panCardController.text.isEmpty ? "empty" : panCardController.text}, Valid: ${RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(panCardController.text)}');
    print('Aadhaar: ${aadharCardController.text.isEmpty ? "empty" : aadharCardController.text}, Valid: ${RegExp(r'^\d{12}$').hasMatch(aadharCardController.text)}');
    print('Address: ${addressController.text.isEmpty ? "empty" : addressController.text}');
    print('State: ${stateController.text.isEmpty ? "empty" : stateController.text}');
    print('District: ${districtController.text.isEmpty ? "empty" : districtController.text}');
    print('Pincode: ${pincodeController.text.isEmpty ? "empty" : pincodeController.text}, Valid: ${RegExp(r'^\d{6}$').hasMatch(pincodeController.text)}');
    print('Mobile: ${mobileController.text.isEmpty ? "empty" : mobileController.text}, Valid: ${RegExp(r'^[6-9]\d{9}$').hasMatch(mobileController.text)}');
    print('Qualification: $qualification');
    print('Enrollment: $enrollment');
    print('Enrollment No: ${enrollmentNoController.text.isEmpty ? "empty" : enrollmentNoController.text}');
    print('Profession Since: ${professionSinceController.text.isEmpty ? "empty" : professionSinceController.text}');
    print('Password: ${passwordController.text.isEmpty ? "empty" : passwordController.text}, Length: ${passwordController.text.length}');
    print('Confirm Password: ${confirmPasswordController.text.isEmpty ? "empty" : confirmPasswordController.text}, Matches: ${confirmPasswordController.text == passwordController.text}');
    print('Nominee Name: ${nomineeNameController.text.isEmpty ? "empty" : nomineeNameController.text}');
    print('Nominee Relation: ${nomineeRelationController.text.isEmpty ? "empty" : nomineeRelationController.text}');
    print('Nominee Address: ${nomineeAddressController.text.isEmpty ? "empty" : nomineeAddressController.text}');
    print('Nominee Mobile: ${nomineeMobileController.text.isEmpty ? "empty" : nomineeMobileController.text}, Valid: ${nomineeMobileController.text.isEmpty || RegExp(r'^[6-9]\d{9}$').hasMatch(nomineeMobileController.text)}');
    print('Nominee Email: ${nomineeEmailController.text.isEmpty ? "empty" : nomineeEmailController.text}, Valid: ${nomineeEmailController.text.isEmpty || RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(nomineeEmailController.text)}');
    print('Photo: ${_selectedImage == null ? "not selected" : _selectedImage!.path}');

    if (!_formKey.currentState!.validate()) {
      print('Form validation failed');
      // Check if PAN is the only invalid field
      if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(panCardController.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Please enter a valid PAN card number (e.g., AAAPG1234A)"),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Please fill all required fields correctly"),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
      return;
    }

    // Convert image to base64 if selected
    String? base64Image;
    if (_selectedImage != null) {
      final bytes = await _selectedImage!.readAsBytes();
      base64Image = base64Encode(bytes);
    }

    // Prepare form data
    final formData = {
      'name': firstNameController.text,
      'lname': lastNameController.text,
      'fname': fatherHusbandNameController.text,
      'mname': motherNameController.text,
      'dob': dobController.text,
      'office_address': addressController.text,
      'residential_address': nomineeAddressController.text,
      'state': stateController.text,
      'district': districtController.text,
      'city': '',
      'circle': '',
      'designation': '',
      'sex': gender,
      'pin_code': pincodeController.text,
      'comm_to_send': '',
      'mobile_no': mobileController.text,
      'email_id': emailController.text,
      'qualification': qualification,
      'pan_card_no': panCardController.text,
      'aadhar_no': aadharCardController.text,
      'enrollment': enrollment,
      'enrollment_no': enrollmentNoController.text,
      'profession_since': professionSinceController.text,
      'astatus': '1',
      'password': passwordController.text,
      'pstatus': '0',
      'date': DateTime.now().toIso8601String().split('T')[0],
      'photo': base64Image ?? '', // Add photo to form data
      // Nominee fields
      'nominee_name': nomineeNameController.text,
      'nominee_relation': nomineeRelationController.text,
      'nominee_address': nomineeAddressController.text,
      'nominee_mobile': nomineeMobileController.text,
      'nominee_email': nomineeEmailController.text,
    };

    try {
      final response = await _apiService.signUp(formData);
      print('API Response: $response');

      if (response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? "Sign Up Successful"),
            backgroundColor: Colors.green[600],
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        // Navigate to HomePage
        String userId = response['data']?['user_id']?.toString() ?? mobileController.text;
        print('Navigating to HomePage with userId: $userId, phone: ${mobileController.text}');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              userId: userId,
              phone: mobileController.text,
            ),
          ),
        );
      } else {
        print('Sign up failed: ${response['message']}');
        if (response['message'] == "A user with this Aadhaar number is already registered.") {
          await _showAadhaarErrorDialog();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? "Sign Up Failed"),
              backgroundColor: Colors.red[600],
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    } catch (e) {
      print('Error during sign up: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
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

  Widget _buildTextFormField({
    required String label,
    required TextEditingController controller,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
    int maxLines = 1,
    bool obscureText = false,
    String? Function(String?)? validator,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        obscureText: obscureText,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.yellow[900]) : null,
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
          labelStyle: TextStyle(color: Colors.grey[700]),
        ),
        validator: validator ?? (required ? (value) => value!.isEmpty ? "Enter $label" : null : null),
      ),
    );
  }

  Widget _buildPhotoUploadField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Photo',
            style: TextStyle(color: Colors.grey[700], fontSize: 16),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.yellow[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.yellow[200]!, width: 1),
              ),
              child: _selectedImage == null
                  ? Icon(Icons.camera_alt, color: Colors.yellow[900], size: 40)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    ),
            ),
          ),
        ],
      ),
    );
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
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo Section
                      Hero(
                        tag: 'logo',
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromRGBO(255, 202, 40, 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            image: const DecorationImage(
                              image: AssetImage('assets/images/logo.png'),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "A.P. Tax Practitioners and Consultants Association",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.yellow[900],
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Form Container
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(255, 202, 40, 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Personal Information
                              _buildSectionHeader("Personal Information"),
                              _buildPhotoUploadField(), // Add photo upload field
                              _buildTextFormField(
                                label: "First Name",
                                controller: firstNameController,
                                prefixIcon: Icons.person,
                              ),
                              _buildTextFormField(
                                label: "Last Name",
                                controller: lastNameController,
                                prefixIcon: Icons.person,
                              ),
                              _buildTextFormField(
                                label: "Father/Husband Name",
                                controller: fatherHusbandNameController,
                                prefixIcon: Icons.person,
                              ),
                              _buildTextFormField(
                                label: "Mother Name",
                                controller: motherNameController,
                                prefixIcon: Icons.person,
                              ),
                              _buildTextFormField(
                                label: "Date of Birth",
                                controller: dobController,
                                prefixIcon: Icons.calendar_today,
                                validator: (value) => value!.isEmpty ? "Select DOB" : null,
                                required: true,
                                onTap: () => _selectDate(context, dobController),
                              ),
                              _buildTextFormField(
                                label: "Email ID",
                                controller: emailController,
                                prefixIcon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter email ID";
                                  if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                    return "Enter a valid email address";
                                  }
                                  return null;
                                },
                              ),
                              _buildTextFormField(
                                label: "PAN Card Number",
                                controller: panCardController,
                                prefixIcon: Icons.credit_card,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter PAN card number";
                                  if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value)) {
                                    return "Enter a valid PAN (e.g., AAAPG1234A)";
                                  }
                                  return null;
                                },
                              ),
                              _buildTextFormField(
                                label: "Aadhar Card Number",
                                controller: aadharCardController,
                                prefixIcon: Icons.perm_identity,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter Aadhar card number";
                                  if (!RegExp(r'^\d{12}$').hasMatch(value)) {
                                    return "Enter a valid 12-digit Aadhar number";
                                  }
                                  return null;
                                },
                              ),

                              // Gender
                              _buildSectionHeader("Gender"),
                              RadioGroup<String>(
                                items: const ["Male", "Female", "Other"],
                                initialValue: gender,
                                onChanged: (value) {
                                  setState(() => gender = value);
                                },
                                builder: (item, index, group) {
                                  return Row(
                                    children: [
                                      Radio<String>(
                                        value: item,
                                        groupValue: group.initialValue,
                                        onChanged: (value) => group.onChanged(value!),
                                      ),
                                      Text(item, style: TextStyle(color: Colors.grey[700])),
                                    ],
                                  );
                                },
                              ),

                              // Address Information
                              _buildSectionHeader("Address Information"),
                              _buildTextFormField(
                                label: "Address",
                                controller: addressController,
                                prefixIcon: Icons.location_on,
                                maxLines: 3,
                              ),
                              _buildTextFormField(
                                label: "State",
                                controller: stateController,
                                prefixIcon: Icons.map,
                              ),
                              _buildTextFormField(
                                label: "District",
                                controller: districtController,
                                prefixIcon: Icons.map,
                              ),
                              _buildTextFormField(
                                label: "Pincode",
                                controller: pincodeController,
                                prefixIcon: Icons.pin_drop,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter pincode";
                                  if (!RegExp(r'^\d{6}$').hasMatch(value)) {
                                    return "Enter a valid 6-digit pincode";
                                  }
                                  return null;
                                },
                              ),
                              _buildTextFormField(
                                label: "Mobile Number",
                                controller: mobileController,
                                prefixIcon: Icons.phone,
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter mobile number";
                                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                                    return "Enter a valid 10-digit mobile number";
                                  }
                                  return null;
                                },
                              ),

                              // Professional Information
                              _buildSectionHeader("Professional Information"),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: DropdownButtonFormField<String>(
                                  value: qualification,
                                  decoration: InputDecoration(
                                    labelText: "Qualification *",
                                    prefixIcon: Icon(Icons.school, color: Colors.yellow[900]),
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
                                    labelStyle: TextStyle(color: Colors.grey[700]),
                                  ),
                                  items: ["Graduation", "Post Graduation", "Others"]
                                      .map((String value) => DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(value),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => qualification = value!);
                                  },
                                  validator: (value) => value == null ? "Select qualification" : null,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: DropdownButtonFormField<String>(
                                  value: enrollment,
                                  decoration: InputDecoration(
                                    labelText: "Enrollment *",
                                    prefixIcon: Icon(Icons.work, color: Colors.yellow[900]),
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
                                    labelStyle: TextStyle(color: Colors.grey[700]),
                                  ),
                                  items: ["GST Practitioner", "Advocate", "Cost Accountant", "Chartered Accountant"]
                                      .map((String value) => DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(value),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => enrollment = value!);
                                  },
                                  validator: (value) => value == null ? "Select enrollment" : null,
                                ),
                              ),
                              _buildTextFormField(
                                label: "Enrollment Number",
                                controller: enrollmentNoController,
                                prefixIcon: Icons.confirmation_number,
                                required: false,
                              ),
                              _buildTextFormField(
                                label: "Profession Since",
                                controller: professionSinceController,
                                prefixIcon: Icons.calendar_today,
                                validator: (value) => value!.isEmpty ? "Select profession start date" : null,
                                required: true,
                                onTap: () => _selectDate(context, professionSinceController),
                              ),

                              // Password
                              _buildSectionHeader("Account Security"),
                              _buildTextFormField(
                                label: "Password",
                                controller: passwordController,
                                prefixIcon: Icons.lock,
                                keyboardType: TextInputType.visiblePassword,
                                obscureText: true,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter password";
                                  if (value.length < 8) return "Password must be at least 8 characters";
                                  return null;
                                },
                              ),
                              _buildTextFormField(
                                label: "Confirm Password",
                                controller: confirmPasswordController,
                                prefixIcon: Icons.lock,
                                keyboardType: TextInputType.visiblePassword,
                                obscureText: true,
                                validator: (value) {
                                  if (value!.isEmpty) return "Enter confirm password";
                                  if (value != passwordController.text) return "Passwords do not match";
                                  return null;
                                },
                              ),

                              // Nominee Details
                              _buildSectionHeader("Nominee Details"),
                              _buildTextFormField(
                                label: "Nominee Name",
                                controller: nomineeNameController,
                                prefixIcon: Icons.person,
                                required: false,
                              ),
                              _buildTextFormField(
                                label: "Relation with Nominee",
                                controller: nomineeRelationController,
                                prefixIcon: Icons.family_restroom,
                                required: false,
                              ),
                              _buildTextFormField(
                                label: "Nominee Address",
                                controller: nomineeAddressController,
                                prefixIcon: Icons.location_on,
                                maxLines: 3,
                                required: false,
                              ),
                              _buildTextFormField(
                                label: "Nominee Mobile Number",
                                controller: nomineeMobileController,
                                prefixIcon: Icons.phone,
                                keyboardType: TextInputType.phone,
                                required: false,
                                validator: (value) {
                                  if (value == null || value.isEmpty) return null;
                                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                                    return "Enter a valid 10-digit mobile number";
                                  }
                                  return null;
                                },
                              ),
                              _buildTextFormField(
                                label: "Nominee Email ID",
                                controller: nomineeEmailController,
                                prefixIcon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                required: false,
                                validator: (value) {
                                  if (value == null || value.isEmpty) return null;
                                  if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                    return "Enter a valid email address";
                                  }
                                  return null;
                                },
                              ),

                              // Submit Button
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _submitForm,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.yellow[900],
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 8,
                                    shadowColor: Color.fromRGBO(255, 202, 40, 0.4),
                                  ),
                                  child: const Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
    );
  }
}

// Custom RadioGroup widget to handle deprecated Radio properties
class RadioGroup<T> extends StatelessWidget {
  final List<T> items;
  final T initialValue;
  final ValueChanged<T> onChanged;
  final Widget Function(T, int, RadioGroup<T>) builder;

  const RadioGroup({
    super.key,
    required this.items,
    required this.initialValue,
    required this.onChanged,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<T>(
      valueListenable: ValueNotifier<T>(initialValue),
      builder: (context, value, child) {
        return Row(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return builder(item, index, this);
          }).toList(),
        );
      },
    );
  }
}