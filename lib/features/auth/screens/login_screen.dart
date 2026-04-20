import 'dart:ui';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:motareb/core/extensions/loc_extension.dart';

import 'signup_screen.dart';
import '../../home/screens/privacy_policy_screen.dart';
import '../../home/screens/home_screen.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/user_type_dialog.dart';
import '../../../utils/custom_snackbar.dart';
import '../../../utils/error_handler.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isPasswordVisible = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    try {
      await context.read<AuthProvider>().signIn(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (mounted) {
        CustomSnackBar.show(
          context: context,
          message: context.loc.loginSuccess,
          isError: false,
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.show(
          context: context,
          message: ErrorHandler.getMessage(e),
          isError: true,
        );
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      final isNewUser = await context.read<AuthProvider>().signInWithGoogle();
      if (mounted && context.read<AuthProvider>().isAuthenticated) {
        // Show UserTypeDialog for new users
        if (isNewUser) {
          final bool? isOwner = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const UserTypeDialog(),
          );
          if (isOwner != null && mounted) {
            await context.read<AuthProvider>().updateUserRole(isOwner);
          }
        }

        if (mounted) {
          CustomSnackBar.show(
            context: context,
            message: context.loc.googleLoginSuccess,
            isError: false,
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.show(
          context: context,
          message: ErrorHandler.getMessage(e),
          isError: true,
        );
      }
    }
  }

  Future<void> _signInWithApple() async {
    try {
      final isNewUser = await context.read<AuthProvider>().signInWithApple();
      if (mounted && context.read<AuthProvider>().isAuthenticated) {
        // Show UserTypeDialog for new users
        if (isNewUser) {
          final bool? isOwner = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const UserTypeDialog(),
          );
          if (isOwner != null && mounted) {
            await context.read<AuthProvider>().updateUserRole(isOwner);
          }
        }

        if (mounted) {
          CustomSnackBar.show(
            context: context,
            message: context.loc.appleLoginSuccess,
            isError: false,
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.show(
          context: context,
          message: ErrorHandler.getMessage(e),
          isError: true,
        );
      }
    }
  }

  Future<void> _signInAnonymously() async {
    try {
      await context.read<AuthProvider>().signInAnonymously();
      if (mounted && context.read<AuthProvider>().isAuthenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.show(
          context: context,
          message: ErrorHandler.getMessage(e),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background UI
          _buildBackgroundDecorations(isDark),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(color: Colors.transparent),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: constraints.maxWidth > 600
                              ? constraints.maxWidth * 0.2
                              : 24.0,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(flex: 2),

                            // Logo
                            FadeInDown(
                              delay: const Duration(milliseconds: 200),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    height: (constraints.maxHeight * 0.15).clamp(80.0, 120.0),
                                  ),
                                ),
                              ),
                            ),

                            // Title
                            FadeInDown(
                              delay: const Duration(milliseconds: 300),
                              child: ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(
                                  colors: [Color(0xFF39BB5E), Color(0xFF008695)],
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                ).createShader(bounds),
                                child: Text(
                                  context.loc.welcomeBack,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.cairo(
                                    fontSize: constraints.maxWidth > 600 ? 40 : 32,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),
                            FadeInDown(
                              delay: const Duration(milliseconds: 400),
                              child: Text(
                                context.loc.loginToContinue,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: constraints.maxWidth > 600 ? 16 : 14,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),
                            ),

                            const Spacer(flex: 1),

                            // Fields
                            FadeInUp(
                              delay: const Duration(milliseconds: 500),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    _buildEmailField(isDark),
                                    const SizedBox(height: 20),
                                    _buildPasswordField(isDark),
                                  ],
                                ),
                              ),
                            ),


                            const SizedBox(height: 20),

                            // Login Button
                            _buildLoginButton(),

                            const SizedBox(height: 30),

                            // Apple & Google Buttons Row
                            _buildSocialButtonsRow(isDark),

                            const SizedBox(height: 15),

                            // Guest Button
                            _buildGuestButton(isDark),

                            const Spacer(flex: 2),

                            // Signup Link
                            _buildSignupLink(isDark),

                            // Privacy Policy Link
                            _buildPrivacyLink(isDark),

                            const SizedBox(height: 8),

                            // Contact Rows
                            _buildContactRows(isDark),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundDecorations(bool isDark) {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? Colors.teal.withOpacity(0.1)
                  : const Color(0xFFE0F2F1).withOpacity(0.8),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? Colors.teal.withOpacity(0.1)
                  : const Color(0xFFE0F2F1).withOpacity(0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField(bool isDark) {
    return TextFormField(
      controller: _emailController,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      keyboardType: TextInputType.emailAddress,
      validator: (value) =>
          (value == null || value.isEmpty) ? context.loc.enterEmail : null,
      decoration: InputDecoration(
        hintText: 'example@mail.com',
        hintStyle: TextStyle(
          color: isDark ? Colors.grey[500] : Colors.grey[400],
        ),
        prefixIcon: const Icon(Icons.email_outlined, color: Colors.teal),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.teal),
        ),
        errorStyle: GoogleFonts.cairo(
          color: Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPasswordField(bool isDark) {
    return TextFormField(
      controller: _passwordController,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      obscureText: !_isPasswordVisible,
      validator: (value) =>
          (value == null || value.isEmpty) ? context.loc.enterPassword : null,
      decoration: InputDecoration(
        hintText: '........',
        hintStyle: TextStyle(
          color: isDark ? Colors.grey[500] : Colors.grey[400],
        ),
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.teal),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey,
          ),
          onPressed: () =>
              setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.teal),
        ),
        errorStyle: GoogleFonts.cairo(
          color: Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }




  Widget _buildLoginButton() {
    return FadeInUp(
      delay: const Duration(milliseconds: 700),
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF39BB5E), Color(0xFF008695)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF008695).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Selector<AuthProvider, bool>(
          selector: (context, auth) => auth.isLoading,
          builder: (context, isLoading, child) {
            return ElevatedButton(
              onPressed: isLoading ? null : _signIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      context.loc.loginAction,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSocialButtonsRow(bool isDark) {
    return FadeInUp(
      delay: const Duration(milliseconds: 800),
      child: Row(
        children: [
          Expanded(child: _buildAppleButton(isDark)),
          const SizedBox(width: 12),
          Expanded(child: _buildGoogleButton(isDark)),
        ],
      ),
    );
  }

  Widget _buildAppleButton(bool isDark) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.grey.shade200,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: _signInWithApple,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.apple,
                size: 28,
                color: isDark ? Colors.white : Colors.black87,
              ),
              const SizedBox(width: 10),
              Text(
                'Apple',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleButton(bool isDark) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.grey.shade200,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: _signInWithGoogle,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/google.png', height: 24, width: 24),
              const SizedBox(width: 10),
              Text(
                'Google',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestButton(bool isDark) {
    return FadeInUp(
      delay: const Duration(milliseconds: 850),
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade200,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: _signInAnonymously,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_outline, color: Colors.teal, size: 24),
                const SizedBox(width: 15),
                Text(
                  context.loc.continueAsGuest,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupLink(bool isDark) {
    return FadeInUp(
      delay: const Duration(milliseconds: 900),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.loc.noAccount,
            style: TextStyle(color: isDark ? Colors.grey[400] : Colors.black87),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SignupScreen()),
              );
            },
            child: Text(
              context.loc.createAccount,
              style: const TextStyle(
                color: Colors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyLink(bool isDark) {
    return FadeInUp(
      delay: const Duration(milliseconds: 950),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.loc.registerAgreeTo,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.black54,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 400),
                  reverseTransitionDuration:
                      const Duration(milliseconds: 350),
                  pageBuilder: (context, animation, secondary) =>
                      const PrivacyPolicyScreen(),
                  transitionsBuilder:
                      (context, animation, secondary, child) {
                    final tween = Tween(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).chain(
                        CurveTween(curve: Curves.easeOutCubic));
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
                ),
              );
            },
            child: Text(
              context.loc.privacyPolicy,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: Colors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRows(bool isDark) {
    final textColor = isDark ? Colors.grey[400]! : Colors.black54;
    const gradient = LinearGradient(
      colors: [Color(0xFF39BB5E), Color(0xFF008695)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );

    Widget iconWithGradient(IconData icon) => ShaderMask(
          shaderCallback: (bounds) => gradient.createShader(bounds),
          child: Icon(icon, color: Colors.white, size: 16),
        );

    return FadeInUp(
      delay: const Duration(milliseconds: 1000),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Email & Phone side by side
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Email
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse('mailto:khalekqoraeb@gmail.com');
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    iconWithGradient(Icons.email_outlined),
                    const SizedBox(width: 4),
                    Text(
                      'khalekqoraeb@gmail.com',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: textColor,
                        decoration: TextDecoration.underline,
                        decorationColor: textColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Separator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('|', style: TextStyle(color: textColor, fontSize: 12)),
              ),
              // Phone
              GestureDetector(
                onTap: () async {
                  final uri = Uri.parse('tel:01129455770');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    iconWithGradient(Icons.phone_outlined),
                    const SizedBox(width: 4),
                    Text(
                      '01129455770',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: textColor,
                        decoration: TextDecoration.underline,
                        decorationColor: textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Address below
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWithGradient(Icons.location_on_outlined),
              const SizedBox(width: 4),
              Text(
                context.loc.addressBeniSuef,
                style: GoogleFonts.cairo(fontSize: 11, color: textColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
