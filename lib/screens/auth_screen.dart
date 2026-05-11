import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/app_colors.dart';
import '../widgets/gradient_button.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  bool _hasUppercase = false;
  bool _hasDigits = false;
  bool _hasSpecialCharacters = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePassword);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_validatePassword);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validatePassword() {
    final password = _passwordController.text;
    setState(() {
      _hasUppercase = password.contains(RegExp(r'[A-Z]'));
      _hasDigits = password.contains(RegExp(r'[0-9]'));
      _hasSpecialCharacters = password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  // --- FIREBASE LOGIC ---
  Future<void> _submitGoogleAuth() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.accentGreen)),
    );

    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: '846903421959-kjtcn6qludvq3lgmbpc4k3bgsoo8e0et.apps.googleusercontent.com',
      );
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('tbl_users').doc(userCredential.user!.uid).get();

      if (!userDoc.exists) {
        await FirebaseFirestore.instance.collection('tbl_users').doc(userCredential.user!.uid).set({
          'user_id': userCredential.user!.uid,
          'name': googleUser.displayName ?? userCredential.user!.displayName ?? googleUser.email.split('@')[0],
          'email': googleUser.email,
          'profile_picture': googleUser.photoUrl ?? userCredential.user!.photoURL ?? '',
          'role': 'student',
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      Navigator.pop(context);

      String successMessage = _isLogin ? 'Successfully logged in with Google.' : 'Google account linked successfully.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                  successMessage,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.accentGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          margin: const EdgeInsets.only(bottom: 40, left: 24, right: 24),
          elevation: 10,
          duration: const Duration(milliseconds: 1500),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: CurveTween(curve: Curves.easeInOut).animate(animation), child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      String errorMessage = 'Google Sign-In failed. Please try again.';
      if (e is FirebaseAuthException) {
        errorMessage = e.message ?? errorMessage;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $errorMessage'), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _submitAuth() async {
    if (!_formKey.currentState!.validate()) return;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.accentGreen)),
    );

    try {
      String email = _emailController.text.trim();
      String password = _passwordController.text.trim();

      if (_isLogin) {
          UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);

        DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('tbl_users').doc(userCredential.user!.uid).get();
        if (!userDoc.exists) {
          await FirebaseFirestore.instance.collection('tbl_users').doc(userCredential.user!.uid).set({
            'user_id': userCredential.user!.uid,
            'name': email.split('@')[0],
            'email': email,
            'role': 'student',
            'created_at': FieldValue.serverTimestamp(),
          });
        }
      } else {
          String name = _nameController.text.trim();
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        String profilePictureUrl = '';
        if (_profileImage != null) {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('profile_pictures')
              .child('${userCredential.user!.uid}.jpg');
          await storageRef.putFile(_profileImage!);
          profilePictureUrl = await storageRef.getDownloadURL();
        }

        await FirebaseFirestore.instance.collection('tbl_users').doc(userCredential.user!.uid).set({
          'user_id': userCredential.user!.uid,
          'name': name.isEmpty ? email.split('@')[0] : name,
          'email': email,
          'profile_picture': profilePictureUrl,
          'role': 'student',
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      Navigator.pop(context);

      String successMessage = _isLogin ? 'Successfully logged in.' : 'Account created successfully.';

      // Show the polished, pill-shaped feedback toast (using Accent Green for success)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                  successMessage,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.accentGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          margin: const EdgeInsets.only(bottom: 40, left: 24, right: 24),
          elevation: 10,
          duration: const Duration(milliseconds: 1500),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      String errorMessage = 'Authentication failed. Please try again.';
      if (e.code == 'invalid-credential' || e.code == 'user-not-found' || e.code == 'wrong-password') {
        errorMessage = 'The email or password is incorrect, try again.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'An account already exists for that email.';
      } else {
        errorMessage = e.message ?? errorMessage;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage, style: const TextStyle(fontWeight: FontWeight.w600)),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('System Error: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              height: _isLogin ? 250 : 260,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: _isLogin ? 80 : 80,
                          child: Image.asset('lib/img/logo.png'),
                        ),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            return FadeTransition(opacity: animation, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(animation), child: child));
                          },
                          child: Text(
                            _isLogin ? 'Welcome Back!' : 'Join Matuto-log!',
                            key: ValueKey<bool>(_isLogin),
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isLogin ? 'Log in to start learning.' : 'Explore interactive learning modules.',
                          style: const TextStyle(fontSize: 16, color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: AppColors.softShadow,
                ),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          child: _isLogin ? _buildLoginForm() : _buildRegisterForm(),
                        ),
                        const SizedBox(height: 32),
                        GradientButton(
                          text: _isLogin ? 'Log In' : 'Create Account',
                          onTap: _submitAuth,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(child: Divider(color: AppColors.hintGray.withValues(alpha: 0.5), thickness: 1)),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('OR', style: TextStyle(color: AppColors.hintGray, fontWeight: FontWeight.w600)),
                            ),
                            Expanded(child: Divider(color: AppColors.hintGray.withValues(alpha: 0.5), thickness: 1)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: OutlinedButton(
                            onPressed: _submitGoogleAuth,
                            style: OutlinedButton.styleFrom(
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(16),
                              side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                            ),
                            child: const FaIcon(
                              FontAwesomeIcons.google,
                              color: AppColors.primaryBlue,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isLogin = !_isLogin;
                                                      _nameController.clear();
                              _emailController.clear();
                              _passwordController.clear();
                              _profileImage = null;
                            });
                          },
                          child: Text(
                            _isLogin ? 'Don\'t have an account? Sign up' : 'Already have an account? Log in',
                            style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- FORM FRAGMENTS ---
  Widget _buildLoginForm() {
    return Column(
      key: const ValueKey('login'),
      children: [
        _buildTextField(_emailController, 'Email Address', Icons.email_outlined, TextInputType.emailAddress, false),
        const SizedBox(height: 20),
        _buildTextField(_passwordController, 'Password', Icons.lock_outline, TextInputType.visiblePassword, true),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      key: const ValueKey('register'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.backgroundLight,
              backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
              child: _profileImage == null
                  ? const Icon(Icons.camera_alt, size: 50, color: Colors.grey)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _buildTextField(_nameController, 'Full Name', Icons.person_outline, TextInputType.name, false),
        const SizedBox(height: 20),
        _buildTextField(_emailController, 'Email Address', Icons.email_outlined, TextInputType.emailAddress, false),
        const SizedBox(height: 20),
        _buildTextField(_passwordController, 'Password', Icons.lock_outline, TextInputType.visiblePassword, true),

        // Animated Password Requirements (Only visible during registration)
        const SizedBox(height: 16),
        _buildRequirementItem('At least one uppercase letter', _hasUppercase),
        _buildRequirementItem('At least one number', _hasDigits),
        _buildRequirementItem('At least one special character', _hasSpecialCharacters),
      ],
    );
  }

  Widget _buildRequirementItem(String text, bool isMet) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isMet ? AppColors.accentGreen : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isMet ? AppColors.accentGreen : AppColors.hintGray.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: Icon(
              Icons.check,
              size: 12,
              color: isMet ? Colors.white : Colors.transparent,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: isMet ? AppColors.textDark : AppColors.hintGray,
              fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, TextInputType type, bool isPassword) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primaryBlue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
        filled: true,
        fillColor: AppColors.backgroundLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'This field is required';
        if (label == 'Email Address' && !value.contains('@')) return 'Enter a valid email';

              if (label == 'Password') {
          if (value.length < 6) return 'Minimum 6 characters';
          if (!_isLogin) {
            if (!_hasUppercase) return 'Missing uppercase letter';
            if (!_hasDigits) return 'Missing number';
            if (!_hasSpecialCharacters) return 'Missing special character';
          }
        }
        return null;
      },
    );
  }
}
