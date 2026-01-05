import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/auth_controller.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final AuthController _authController = AuthController();

  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController shopNameController = TextEditingController();

  String selectedGender = 'male';
  DateTime? selectedDateOfBirth;
  String userType = 'client'; // will be set from arguments
  bool isLoading = false;
  String? errorMessage;
  GeoPoint? shopLocation;
  bool isGettingLocation = false;
  int startingHour = 9;
  int closingHour = 18;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  late AnimationController _animationController;
  late AnimationController _fullNameFocusController;
  late AnimationController _emailFocusController;
  late AnimationController _phoneFocusController;
  late AnimationController _passwordFocusController;
  late AnimationController _confirmPasswordFocusController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _fullNameFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _emailFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _phoneFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _passwordFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _confirmPasswordFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fullNameFocusController.dispose();
    _emailFocusController.dispose();
    _phoneFocusController.dispose();
    _passwordFocusController.dispose();
    _confirmPasswordFocusController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    shopNameController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get userType from arguments
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['userType'] != null) {
      userType = args['userType'];
    }
  }

  Future<void> _selectDateOfBirth() async {
    final isProvider = userType == 'provider';
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: ColorScheme.dark(
              primary: isProvider ? Color(0xFF0D9488) : Color(0xFF0f3460),
              surface: isProvider ? Color(0xFF0a2e1f) : Color(0xFF1a1a3e),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: isProvider ? Color(0xFF0f3d2a) : Color(0xFF16213e),
            useMaterial3: true,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                overlayColor: Colors.white.withOpacity(0.2),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => selectedDateOfBirth = picked);
    }
  }

  void _showGenderModal(BuildContext context) {
    final isProvider = userType == 'provider';
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: isProvider ? Color(0xFF0f3d2a) : Color(0xFF16213e),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isProvider ? Color(0xFF0D9488).withOpacity(0.5) : Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Male Option
                  _GenderOption(
                    icon: Icons.male,
                    iconColor: Colors.blue[300]!,
                    label: 'Male',
                    isSelected: selectedGender == 'male',
                    onTap: () {
                      setState(() => selectedGender = 'male');
                      Navigator.pop(context);
                    },
                  ),
                  Divider(
                    color: Colors.white.withOpacity(0.1),
                    height: 1,
                    thickness: 1,
                  ),
                  // Female Option
                  _GenderOption(
                    icon: Icons.female,
                    iconColor: Colors.pink[300]!,
                    label: 'Female',
                    isSelected: selectedGender == 'female',
                    onTap: () {
                      setState(() => selectedGender = 'female');
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getShopLocation() async {
    setState(() {
      isGettingLocation = true;
      errorMessage = null;
    });

    try {
      // First check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          errorMessage = 'Location services are disabled. Please enable GPS.';
          isGettingLocation = false;
        });
        return;
      }

      // Check and request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            errorMessage = 'Location permission denied';
            isGettingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          errorMessage = 'Location permission permanently denied. Please enable in settings.';
          isGettingLocation = false;
        });
        return;
      }

      // Get current position using LocationSettings (required for geolocator 13.x)
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      setState(() {
        shopLocation = GeoPoint(position.latitude, position.longitude);
        isGettingLocation = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Shop location captured successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error getting location: $e';
        isGettingLocation = false;
      });
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDateOfBirth == null) {
      setState(() => errorMessage = 'Please select your date of birth');
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      setState(() => errorMessage = 'Passwords do not match');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    // Pass userType to SignUp method 
    final result = await _authController.signUp(
      email: emailController.text.trim(),
      password: passwordController.text,
      fullName: fullNameController.text.trim(),
      phoneNumber: phoneController.text.trim(),
      gender: selectedGender,
      dateOfBirth: selectedDateOfBirth!,
      userType: userType, // This determines which collection to save to
      location: shopLocation,
      startingHour: userType == 'provider' ? startingHour : null,
      closingHour: userType == 'provider' ? closingHour : null,
      shopName: userType == 'provider' ? shopNameController.text.trim() : null,
    );

    setState(() => isLoading = false);

    if (result['success']) {
      // Show success dialog
      final isProvider = userType == 'provider';
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: isProvider ? Color(0xFF0f3d2a) : Color(0xFF16213e),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isProvider ? Color(0xFF0D9488).withOpacity(0.5) : Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: isProvider ? Color(0xFF0D9488) : Colors.green[300], size: 28),
              SizedBox(width: 12),
              Text(
                'Success!',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Text(
            'Account created successfully!',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(
                  context,
                  '/sign-in',
                  arguments: {'userType': userType},
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                overlayColor: Colors.white.withOpacity(0.2),
              ),
              child: Text(
                'Continue',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      setState(() => errorMessage = result['error']);

      // Show error in a dialog as well
      final isProvider = userType == 'provider';
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: isProvider ? Color(0xFF0f3d2a) : Color(0xFF16213e),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isProvider ? Color(0xFF0D9488).withOpacity(0.5) : Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[300], size: 28),
              SizedBox(width: 12),
              Text(
                'Sign Up Failed',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Text(result['error'] ?? 'Unknown error occurred',
              style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                overlayColor: Colors.white.withOpacity(0.2),
              ),
              child: Text(
                'OK',
                style: TextStyle(color: isProvider ? Color(0xFF0D9488) : Color(0xFF0f3460)),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Color scheme based on user type
    List<Color> gradientColors = userType == 'client'
        ? [
            Color(0xFF1a1a3e),
            Color(0xFF16213e),
            Color(0xFF0f3460),
            Color(0xFF533483),
          ]
        : [
            Color(0xFF0a2e1f),
            Color(0xFF0f3d2a),
            Color(0xFF155a4d),
            Color(0xFF1a7561),
          ];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 50,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // Back button
                    Align(
                      alignment: Alignment.topLeft,
                      child: _HoverBackButton(
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Icon
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          userType == 'client' ? Icons.person : Icons.business_center,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Title
                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      userType == 'client' ? 'Client Sign Up' : 'Provider Sign Up',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 30),

                    // Form Container with rounded background
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 30,
                            spreadRadius: 8,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.1),
                            blurRadius: 15,
                            spreadRadius: -8,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(28),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Full Name Field with Hover Animation
                            MouseRegion(
                              onEnter: (_) => _fullNameFocusController.forward(),
                              onExit: (_) => _fullNameFocusController.reverse(),
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 1.0, end: 1.02)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _fullNameFocusController,
                                    curve: Curves.easeOut,
                                  ),
                                ),
                                child: AnimatedBuilder(
                                  animation: _fullNameFocusController,
                                  builder: (context, child) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: _fullNameFocusController.value > 0.5
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.25),
                                                  blurRadius: 12,
                                                  spreadRadius: 2,
                                                )
                                              ]
                                            : [],
                                      ),
                                      child: TextFormField(
                                        controller: fullNameController,
                                        decoration: InputDecoration(
                                          hintText: 'Full Name',
                                          hintStyle: TextStyle(color: Colors.white60),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(0.15),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.3),
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.2),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                          prefixIcon: Icon(
                                            Icons.person,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        style: const TextStyle(color: Colors.white),
                                        validator: (value) =>
                                            value?.isEmpty ?? true ? 'Please enter your name' : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),

                            // Email Field with Hover Animation
                            MouseRegion(
                              onEnter: (_) => _emailFocusController.forward(),
                              onExit: (_) => _emailFocusController.reverse(),
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 1.0, end: 1.02)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _emailFocusController,
                                    curve: Curves.easeOut,
                                  ),
                                ),
                                child: AnimatedBuilder(
                                  animation: _emailFocusController,
                                  builder: (context, child) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: _emailFocusController.value > 0.5
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.25),
                                                  blurRadius: 12,
                                                  spreadRadius: 2,
                                                )
                                              ]
                                            : [],
                                      ),
                                      child: TextFormField(
                                        controller: emailController,
                                        decoration: InputDecoration(
                                          hintText: 'Email Address',
                                          hintStyle: TextStyle(color: Colors.white60),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(0.15),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.3),
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.2),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                          prefixIcon: Icon(
                                            Icons.email,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        style: const TextStyle(color: Colors.white),
                                        keyboardType: TextInputType.emailAddress,
                                        validator: (value) =>
                                            value?.isEmpty ?? true ? 'Please enter your email' : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),

                            // Phone Field with Hover Animation
                            MouseRegion(
                              onEnter: (_) => _phoneFocusController.forward(),
                              onExit: (_) => _phoneFocusController.reverse(),
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 1.0, end: 1.02)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _phoneFocusController,
                                    curve: Curves.easeOut,
                                  ),
                                ),
                                child: AnimatedBuilder(
                                  animation: _phoneFocusController,
                                  builder: (context, child) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: _phoneFocusController.value > 0.5
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.25),
                                                  blurRadius: 12,
                                                  spreadRadius: 2,
                                                )
                                              ]
                                            : [],
                                      ),
                                      child: TextFormField(
                                        controller: phoneController,
                                        decoration: InputDecoration(
                                          hintText: 'Phone Number',
                                          hintStyle: TextStyle(color: Colors.white60),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(0.15),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.3),
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white.withOpacity(0.2),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(15),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                          prefixIcon: Icon(
                                            Icons.phone,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        style: const TextStyle(color: Colors.white),
                                        keyboardType: TextInputType.phone,
                                        validator: (value) =>
                                            value?.isEmpty ?? true ? 'Please enter your phone' : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          const SizedBox(height: 15),

                          // Gender & Date of Birth Row
                          Row(
                            children: [
                              // Gender Dropdown - Custom with Rounded Modal
                              Expanded(
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () => _showGenderModal(context),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.08),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.2),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            selectedGender == 'male' ? Icons.male : Icons.female,
                                            color: selectedGender == 'male' ? Colors.blue[300] : Colors.pink[300],
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              selectedGender == 'male' ? 'Male' : 'Female',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_drop_down_rounded,
                                            color: Colors.white.withOpacity(0.7),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Date of Birth
                              Expanded(
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  onEnter: (_) {},
                                  child: InkWell(
                                    onTap: _selectDateOfBirth,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.08),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.2),
                                          width: 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: selectedDateOfBirth != null
                                            ? [
                                                BoxShadow(
                                                  color: Colors.white.withOpacity(0.1),
                                                  blurRadius: 8,
                                                  spreadRadius: 1,
                                                )
                                              ]
                                            : [],
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today_rounded,
                                            color: Colors.white.withOpacity(0.7),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'DOB',
                                                  style: TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  selectedDateOfBirth != null
                                                      ? '${selectedDateOfBirth!.day.toString().padLeft(2, '0')}/${selectedDateOfBirth!.month.toString().padLeft(2, '0')}/${selectedDateOfBirth!.year}'
                                                      : 'Select date',
                                                  style: TextStyle(
                                                    color: selectedDateOfBirth !=
                                                            null
                                                        ? Colors.white
                                                        : Colors.white60,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            color: Colors.white.withOpacity(0.5),
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),

                          // Provider-specific fields
                          if (userType == 'provider') ...[
                            // Shop Name
                            TextFormField(
                              controller: shopNameController,
                              decoration: InputDecoration(
                                labelText: 'Shop Name',
                                labelStyle: TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.15),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                prefixIcon: Icon(
                                  Icons.store,
                                  color: Colors.white70,
                                ),
                              ),
                              style: const TextStyle(color: Colors.white),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your shop name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 15),
                            // Starting & Closing Hour
                            Row(
                              children: [
                                Expanded(
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      scrollbarTheme: ScrollbarThemeData(
                                        thumbVisibility: MaterialStateProperty.all(false),
                                        trackVisibility: MaterialStateProperty.all(false),
                                      ),
                                    ),
                                    child: DropdownButtonFormField<int>(
                                      value: startingHour,
                                      decoration: InputDecoration(
                                        labelText: 'Start Hour',
                                        labelStyle: TextStyle(color: Colors.white70),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.15),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488).withOpacity(0.5)
                                                : Colors.white.withOpacity(0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488).withOpacity(0.3)
                                                : Colors.white.withOpacity(0.2),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488)
                                                : Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.access_time,
                                          color: userType == 'provider'
                                              ? Color(0xFF0D9488).withOpacity(0.8)
                                              : Colors.white70,
                                        ),
                                      ),
                                      dropdownColor: userType == 'provider' ? Color(0xFF0f3d2a) : Color(0xFF0f3460),
                                      style: const TextStyle(color: Colors.white),
                                      items: List.generate(24, (index) => index)
                                          .map((hour) => DropdownMenuItem(
                                                value: hour,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  child: Text(
                                                    '${hour.toString().padLeft(2, '0')}:00',
                                                    style: const TextStyle(color: Colors.white),
                                                  ),
                                                ),
                                              ))
                                          .toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          startingHour = value!;
                                          if (closingHour <= startingHour) {
                                            closingHour = (startingHour + 1) % 24;
                                          }
                                        });
                                      },
                                      menuMaxHeight: 300,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      scrollbarTheme: ScrollbarThemeData(
                                        thumbVisibility: MaterialStateProperty.all(false),
                                        trackVisibility: MaterialStateProperty.all(false),
                                      ),
                                    ),
                                    child: DropdownButtonFormField<int>(
                                      value: closingHour,
                                      decoration: InputDecoration(
                                        labelText: 'End Hour',
                                        labelStyle: TextStyle(color: Colors.white70),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.15),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488).withOpacity(0.5)
                                                : Colors.white.withOpacity(0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488).withOpacity(0.3)
                                                : Colors.white.withOpacity(0.2),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: userType == 'provider'
                                                ? Color(0xFF0D9488)
                                                : Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.access_time_filled,
                                          color: userType == 'provider'
                                              ? Color(0xFF0D9488).withOpacity(0.8)
                                              : Colors.white70,
                                        ),
                                      ),
                                      dropdownColor: userType == 'provider' ? Color(0xFF0f3d2a) : Color(0xFF0f3460),
                                      style: const TextStyle(color: Colors.white),
                                      items: List.generate(24, (index) => index)
                                          .map((hour) => DropdownMenuItem(
                                                value: hour,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  child: Text(
                                                    '${hour.toString().padLeft(2, '0')}:00',
                                                    style: const TextStyle(color: Colors.white),
                                                  ),
                                                ),
                                              ))
                                          .toList(),
                                      onChanged: (value) {
                                        if (value! > startingHour) {
                                          setState(() => closingHour = value);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'End hour must be after start hour'),
                                              backgroundColor: Colors.orange,
                                            ),
                                          );
                                        }
                                      },
                                      menuMaxHeight: 300,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                          ],

                          // Password Field with Hover Animation
                          MouseRegion(
                            onEnter: (_) => _passwordFocusController.forward(),
                            onExit: (_) => _passwordFocusController.reverse(),
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 1.0, end: 1.02)
                                  .animate(
                                CurvedAnimation(
                                  parent: _passwordFocusController,
                                  curve: Curves.easeOut,
                                ),
                              ),
                              child: AnimatedBuilder(
                                animation: _passwordFocusController,
                                builder: (context, child) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: _passwordFocusController.value > 0.5
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.25),
                                                blurRadius: 12,
                                                spreadRadius: 2,
                                              )
                                            ]
                                          : [],
                                    ),
                                    child: TextFormField(
                                      controller: passwordController,
                                      decoration: InputDecoration(
                                        hintText: 'Password',
                                        hintStyle: TextStyle(color: Colors.white60),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.15),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(0.2),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.lock,
                                          color: Colors.white70,
                                        ),
                                        suffixIcon: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _obscurePassword = !_obscurePassword;
                                            });
                                          },
                                          child: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                      style: const TextStyle(color: Colors.white),
                                      obscureText: _obscurePassword,
                                      validator: (value) => (value?.length ?? 0) < 6
                                          ? 'Password must be at least 6 characters'
                                          : null,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Confirm Password Field with Hover Animation
                          MouseRegion(
                            onEnter: (_) => _confirmPasswordFocusController.forward(),
                            onExit: (_) => _confirmPasswordFocusController.reverse(),
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 1.0, end: 1.02)
                                  .animate(
                                CurvedAnimation(
                                  parent: _confirmPasswordFocusController,
                                  curve: Curves.easeOut,
                                ),
                              ),
                              child: AnimatedBuilder(
                                animation: _confirmPasswordFocusController,
                                builder: (context, child) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: _confirmPasswordFocusController.value > 0.5
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.25),
                                                blurRadius: 12,
                                                spreadRadius: 2,
                                              )
                                            ]
                                          : [],
                                    ),
                                    child: TextFormField(
                                      controller: confirmPasswordController,
                                      decoration: InputDecoration(
                                        hintText: 'Confirm Password',
                                        hintStyle: TextStyle(color: Colors.white60),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(0.15),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(0.2),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(15),
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.lock_outline,
                                          color: Colors.white70,
                                        ),
                                        suffixIcon: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _obscureConfirmPassword =
                                                  !_obscureConfirmPassword;
                                            });
                                          },
                                          child: Icon(
                                            _obscureConfirmPassword
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                      style: const TextStyle(color: Colors.white),
                                      obscureText: _obscureConfirmPassword,
                                      validator: (value) => value?.isEmpty ?? true
                                          ? 'Please confirm your password'
                                          : null,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ),

                    const SizedBox(height: 15),

                    // Error Message
                    if (errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.15),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.6),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red[300],
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[100],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Get Shop Location (Provider only)
                    if (userType == 'provider') ...[
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.location_on, color: Colors.white70),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Shop Location',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              shopLocation != null
                                  ? 'Set: ${shopLocation!.latitude.toStringAsFixed(4)}, ${shopLocation!.longitude.toStringAsFixed(4)}'
                                  : 'Tap below to set your location',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _HoverButton(
                              onPressed: isGettingLocation ? null : _getShopLocation,
                              isLoading: isGettingLocation,
                              userType: userType,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isGettingLocation)
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  else
                                    Icon(Icons.my_location, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    shopLocation != null
                                        ? 'Update Location'
                                        : 'Get My Location',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],

                    // Sign Up Button
                    _HoverButton(
                      onPressed: isLoading ? null : _handleSignUp,
                      isLoading: isLoading,
                      userType: userType,
                      child: isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Sign In Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        _HoverTextButton(
                          label: 'Sign In',
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              '/sign-in',
                              arguments: {'userType': userType},
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Button Widget
class _HoverButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final String userType;

  const _HoverButton({
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.userType = 'client',
  });

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isClient = widget.userType == 'client';
    final buttonColor = isClient ? Color(0xFF1e1e3f) : Color(0xFF0a4d3c);
    final borderColor = isClient ? Colors.white.withOpacity(0.3) : Color(0xFF0D9488).withOpacity(0.5);
    
    return MouseRegion(
      cursor: widget.onPressed == null
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      onEnter: widget.onPressed == null
          ? null
          : (_) => _hoverController.forward(),
      onExit: widget.onPressed == null
          ? null
          : (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.isLoading ? null : widget.onPressed,
          child: Center(
            child: SizedBox(
              height: 52,
              width: 220,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  color: buttonColor,
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: buttonColor.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Center(child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Text Button Widget
class _HoverTextButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _HoverTextButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_HoverTextButton> createState() => _HoverTextButtonState();
}

class _HoverTextButtonState extends State<_HoverTextButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              widget.label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white.withOpacity(0.8),
                decorationThickness: 2.5,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Back Button Widget
class _HoverBackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _HoverBackButton({
    required this.onPressed,
  });

  @override
  State<_HoverBackButton> createState() => _HoverBackButtonState();
}

class _HoverBackButtonState extends State<_HoverBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// Gender Option Widget with Hover Animation
class _GenderOption extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderOption({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_GenderOption> createState() => _GenderOptionState();
}

class _GenderOptionState extends State<_GenderOption>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? Colors.white.withOpacity(0.15)
                  : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: widget.isSelected
                    ? Colors.white.withOpacity(0.5)
                    : Colors.white.withOpacity(0.2),
                width: widget.isSelected ? 2 : 1.5,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.iconColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.isSelected)
                  Icon(
                    Icons.check_circle,
                    color: Colors.green[300],
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
