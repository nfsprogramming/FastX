import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../main.dart'; // To access MainScreen (shell)
import '../core/motion/fastx_motion.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _obscurePassword = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isEmailError = false;
  bool _isPasswordError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    bool hasError = false;
    if (_emailController.text.isEmpty) {
      setState(() => _isEmailError = false);
      Future.microtask(() => setState(() => _isEmailError = true));
      hasError = true;
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _isPasswordError = false);
      Future.microtask(() => setState(() => _isPasswordError = true));
      hasError = true;
    }

    if (hasError) return;

    // Navigate to the main app shell
    Navigator.of(context)
        .pushReplacement(FastXPageTransition(page: const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FastXTheme.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: FastXTheme.textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome back.",
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                "Enter your details to access your shipments.",
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: FastXTheme.textMuted),
              ),
              const SizedBox(height: 48),

              // Email Field
              Text("Email", style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              FastXErrorShake(
                isError: _isEmailError,
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: "name@example.com",
                    prefixIcon: const Icon(
                      LucideIcons.mail,
                      color: FastXTheme.textMuted,
                    ),
                    enabledBorder: _isEmailError
                        ? OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: FastXTheme.error,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          )
                        : null,
                    focusedBorder: _isEmailError
                        ? OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: FastXTheme.error,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    if (_isEmailError) setState(() => _isEmailError = false);
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Password Field
              Text("Password", style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              FastXErrorShake(
                isError: _isPasswordError,
                child: TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: "••••••••",
                    prefixIcon: const Icon(
                      LucideIcons.lock,
                      color: FastXTheme.textMuted,
                    ),
                    enabledBorder: _isPasswordError
                        ? OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: FastXTheme.error,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          )
                        : null,
                    focusedBorder: _isPasswordError
                        ? OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: FastXTheme.error,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          )
                        : null,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                        color: FastXTheme.textMuted,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  onChanged: (val) {
                    if (_isPasswordError) {
                      setState(() => _isPasswordError = false);
                    }
                  },
                ),
              ),

              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    "Forgot password?",
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: FastXTheme.accentBlue),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: FastXPressAnimation(
                  child: ElevatedButton(
                    onPressed: _signIn,
                    child: const Text("Sign In"),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Divider
              Row(
                children: [
                  const Expanded(child: Divider(color: FastXTheme.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "or",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const Expanded(child: Divider(color: FastXTheme.border)),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(LucideIcons.globe), // Placeholder for Google
                  label: const Text("Continue with Google"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
