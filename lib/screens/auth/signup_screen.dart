import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tabler_icons/tabler_icons.dart';

import '../../constants.dart';
import '../../screens/splash/splash_screen.dart';
import '../../services/api_service.dart';

class _AuthPalette {
  static const bg = Color(0xFF0B0A12);
  static const surface = Color(0xFF16151F);
  static const surfaceSoft = Color(0xFF1E1D2A);
  static const border = Color(0xFF2A2838);
  static const accent = Color(0xFF534AB7);
  static const accent2 = Color(0xFF6c4fd4);
  static const highlight = Color(0xFFb89eff);
  static const danger = Color(0xFFE34F4F);
}

class _Breakpoints {
  static const mobile = 480.0;
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _serverError;

  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _entrance.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter your email.';
    }
    final email = value!.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _serverError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ApiService.signup(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const SplashScreen(nextRoute: '/home'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _serverError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AuthPalette.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < _Breakpoints.mobile;

          return Stack(
            children: [
              _AmbientBackground(isMobile: isMobile),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isMobile ? double.infinity : 460,
                      ),
                      child: AnimatedBuilder(
                        animation: _entrance,
                        builder: (context, child) {
                          final t = Curves.easeOutCubic.transform(
                            _entrance.value,
                          );
                          return Opacity(
                            opacity: t,
                            child: Transform.translate(
                              offset: Offset(0, (1 - t) * 24),
                              child: child,
                            ),
                          );
                        },
                        child: _GlassCard(
                          isMobile: isMobile,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _BrandMark(
                                  icon: TablerIcons.user_plus,
                                  isMobile: isMobile,
                                ),
                                SizedBox(height: isMobile ? 14 : 18),
                                Text(
                                  'Create your account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isMobile ? 21 : 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Join SkillLink and start sharing your skills.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: isMobile ? 12.5 : 13.5,
                                  ),
                                ),
                                SizedBox(height: isMobile ? 22 : 28),
                                _AuthField(
                                  controller: _nameController,
                                  label: 'Full name',
                                  icon: TablerIcons.user,
                                  isMobile: isMobile,
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) {
                                      return 'Please enter your name.';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: isMobile ? 12 : 14),
                                _AuthField(
                                  controller: _emailController,
                                  label: 'Email',
                                  keyboardType: TextInputType.emailAddress,
                                  icon: TablerIcons.mail,
                                  isMobile: isMobile,
                                  validator: _validateEmail,
                                ),
                                SizedBox(height: isMobile ? 12 : 14),
                                _AuthField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  obscureText: _obscurePassword,
                                  icon: TablerIcons.lock,
                                  isMobile: isMobile,
                                  suffixIcon: IconButton(
                                    icon: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      transitionBuilder: (child, anim) =>
                                          FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(
                                              scale: anim,
                                              child: child,
                                            ),
                                          ),
                                      child: Icon(
                                        _obscurePassword
                                            ? TablerIcons.eye
                                            : TablerIcons.eye_off,
                                        key: ValueKey(_obscurePassword),
                                        color: Colors.white54,
                                        size: isMobile ? 18 : 19,
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').trim().length < 6) {
                                      return 'Password must be at least 6 characters.';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: isMobile ? 12 : 14),
                                _AuthField(
                                  controller: _confirmPasswordController,
                                  label: 'Confirm password',
                                  obscureText: _obscureConfirmPassword,
                                  icon: TablerIcons.lock,
                                  isMobile: isMobile,
                                  suffixIcon: IconButton(
                                    icon: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      transitionBuilder: (child, anim) =>
                                          FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(
                                              scale: anim,
                                              child: child,
                                            ),
                                          ),
                                      child: Icon(
                                        _obscureConfirmPassword
                                            ? TablerIcons.eye
                                            : TablerIcons.eye_off,
                                        key: ValueKey(_obscureConfirmPassword),
                                        color: Colors.white54,
                                        size: isMobile ? 18 : 19,
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscureConfirmPassword =
                                            !_obscureConfirmPassword;
                                      });
                                    },
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').isEmpty) {
                                      return 'Please confirm your password.';
                                    }
                                    if (value != _passwordController.text) {
                                      return 'Passwords do not match.';
                                    }
                                    return null;
                                  },
                                ),
                                _ErrorBanner(message: _serverError),
                                SizedBox(height: isMobile ? 18 : 22),
                                _AuthButton(
                                  isLoading: _isSubmitting,
                                  label: 'Create account',
                                  isMobile: isMobile,
                                  onTap: _submit,
                                ),
                                SizedBox(height: isMobile ? 14 : 18),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Already have an account?',
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: isMobile ? 12.5 : 13.5,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(
                                          context,
                                        ).pushReplacementNamed('/login');
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: _AuthPalette.highlight,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                      ),
                                      child: Text(
                                        'Sign in',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: isMobile ? 12.5 : 13.5,
                                        ),
                                      ),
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Soft blurred gradient orbs behind the auth card for depth. Purely
/// decorative, ignore pointer events so it never blocks form interaction.
/// Uses ImageFiltered (blurs the widget itself) rather than BackdropFilter
/// (which blurs whatever's behind it, and had nothing to blur here).
class _AmbientBackground extends StatelessWidget {
  final bool isMobile;

  const _AmbientBackground({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final primarySize = isMobile ? 200.0 : 300.0;
    final secondarySize = isMobile ? 220.0 : 340.0;
    final blurSigma = isMobile ? 55.0 : 85.0;

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: isMobile ? -60 : -100,
            right: isMobile ? -70 : -90,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: blurSigma,
                sigmaY: blurSigma,
              ),
              child: _blob(_AuthPalette.accent.withOpacity(0.5), primarySize),
            ),
          ),
          Positioned(
            bottom: isMobile ? -110 : -150,
            left: isMobile ? -80 : -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: blurSigma + 10,
                sigmaY: blurSigma + 10,
              ),
              child: _blob(
                _AuthPalette.highlight.withOpacity(0.36),
                secondarySize,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _BrandMark extends StatelessWidget {
  final IconData icon;
  final bool isMobile;

  const _BrandMark({required this.icon, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final size = isMobile ? 52.0 : 60.0;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_AuthPalette.accent, _AuthPalette.accent2],
          ),
          borderRadius: BorderRadius.circular(isMobile ? 16 : 18),
          boxShadow: [
            BoxShadow(
              color: _AuthPalette.accent.withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: isMobile ? 24 : 28),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final bool isMobile;

  const _GlassCard({required this.child, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(isMobile ? 22 : 28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 20 : 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.07),
                _AuthPalette.surface.withOpacity(0.9),
              ],
            ),
            borderRadius: BorderRadius.circular(isMobile ? 22 : 28),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _AuthField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool isMobile;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.isMobile,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  @override
  State<_AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<_AuthField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.isMobile ? 13.0 : 15.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: _AuthPalette.accent.withOpacity(0.28),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focus,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        validator: widget.validator,
        style: TextStyle(
          color: Colors.white,
          fontSize: widget.isMobile ? 13.5 : 14,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(
            color: _focused ? _AuthPalette.highlight : Colors.white54,
            fontSize: widget.isMobile ? 12.5 : 13.5,
          ),
          prefixIcon: Icon(
            widget.icon,
            color: _focused ? _AuthPalette.highlight : Colors.white38,
            size: widget.isMobile ? 18 : 19,
          ),
          suffixIcon: widget.suffixIcon,
          filled: true,
          fillColor: _AuthPalette.surfaceSoft.withOpacity(0.7),
          contentPadding: EdgeInsets.symmetric(
            horizontal: widget.isMobile ? 14 : 16,
            vertical: widget.isMobile ? 14 : 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: _AuthPalette.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: _AuthPalette.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(
              color: _AuthPalette.highlight.withOpacity(0.7),
              width: 1.4,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: _AuthPalette.danger),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(
              color: _AuthPalette.danger,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String? message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) => SizeTransition(
        sizeFactor: anim,
        axisAlignment: -1,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: message == null
          ? const SizedBox.shrink(key: ValueKey('no-error'))
          : Padding(
              key: const ValueKey('error'),
              padding: const EdgeInsets.only(top: 14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _AuthPalette.danger.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: _AuthPalette.danger.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      TablerIcons.alert_circle,
                      color: _AuthPalette.danger,
                      size: 17,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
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

class _AuthButton extends StatefulWidget {
  final bool isLoading;
  final String label;
  final bool isMobile;
  final VoidCallback onTap;

  const _AuthButton({
    required this.isLoading,
    required this.label,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<_AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<_AuthButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.isLoading ? null : widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: widget.isMobile ? 46 : 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_AuthPalette.accent, _AuthPalette.accent2],
            ),
            borderRadius: BorderRadius.circular(widget.isMobile ? 13 : 15),
            boxShadow: [
              BoxShadow(
                color: _AuthPalette.accent.withOpacity(0.4),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: widget.isLoading
                ? const SizedBox(
                    key: ValueKey('loading'),
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.label,
                    key: const ValueKey('label'),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: widget.isMobile ? 14 : 15,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
