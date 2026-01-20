import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/products/presentation/screens/product_list_screen.dart';
import '../widgets/gradient_button.dart';
import '../providers/auth_providers.dart';
import 'sign_up_screen.dart';
import '../../../../core/utils/validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;

  Future<void> _handleForgotPassword() async {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    // Cache context objects for the dialog context
    // Note: showDialog returns a Future that completes when the dialog is dismissed.
    // The internal logic inside the dialog needs access to the dialog's context or the parent context.
    // However, getting safe access inside the builder callback is tricky if relying on the outer context.
    
    // Better approach: Pass logic callback or handle everything safely.
    
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog( // Use specific context name for clarity
        title: const Text('Reset Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter your email specifically to receive a reset link.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.validateEmail,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final email = emailController.text.trim();
                
                // Cache navigator/messenger associated with dialog/parent
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context); // Use outer context for SnackBar (dialog context might not have Scaffold)

                // Close dialog immediately (optimistic UI) or wait? 
                // User said "When I send link". 
                navigator.pop(); 

                // Perform async work
                final result = await ref.read(authControllerProvider.notifier).resetPassword(email);
                
                if (mounted) {
                   result.fold(
                    (failure) => messenger.showSnackBar(
                      SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
                    ),
                    (_) => messenger.showSnackBar(
                      const SnackBar(content: Text('Reset link sent! Check your email.'), backgroundColor: Colors.green),
                    ),
                  );
                }
              }
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
    emailController.dispose();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    await ref.read(authControllerProvider.notifier).signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes and navigate automatically
    ref.listen<AsyncValue>(
      authControllerProvider,
      (previous, next) {
        next.when(
          data: (user) {
            if (user != null) {
              // Successfully authenticated, navigate to home
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const ProductListScreen()),
              );
            }
          },
          loading: () {
            // Loading state, do nothing
          },
          error: (error, stackTrace) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error.toString()),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );

    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/auth_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          
          // Ethereal Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    AppTheme.elegantPink.withOpacity(0.3),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Elegant Logo/Icon
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.auto_awesome,
                                color: AppTheme.primaryRose,
                                size: 40,
                              ).animate().shimmer(duration: 2.seconds),
                            ),
                            const SizedBox(height: 24),
                            
                            Text(
                              'Login',
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppTheme.textDark,
                                fontFamily: 'Playfair Display',
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 40),

                            // Inputs
                            TextFormField(
                              controller: _emailController,
                              style: const TextStyle(color: AppTheme.textDark),
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: Validators.validateEmail,
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              style: const TextStyle(color: AppTheme.textDark),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                    color: AppTheme.textGrey,
                                  ),
                                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                ),
                              ),
                              validator: Validators.validatePassword,
                            ),
                            
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _handleForgotPassword,
                                child: Text(
                                  'Forgot?',
                                  style: TextStyle(
                                    color: AppTheme.primaryRose.withOpacity(0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            GradientButton(
                              text: 'LOGIN',
                              onTap: _handleLogin,
                              isLoading: isLoading,
                            ),
                            
                            const SizedBox(height: 30),
                            
                            // Sign Up link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'New here? ',
                                  style: TextStyle(color: AppTheme.textGrey.withOpacity(0.8)),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                                    );
                                  },
                                  child: const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      color: AppTheme.primaryRose,
                                      fontWeight: FontWeight.bold,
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
                ).animate().fadeIn(duration: 1.seconds).scale(begin: const Offset(0.9, 0.9)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
