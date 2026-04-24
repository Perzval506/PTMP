import 'package:flutter/material.dart';

import '../services/supabase_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoginMode = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginWithEmail() async {
    if (!supabaseService.isSupabaseReady) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_isLoginMode) {
      await supabaseService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      return;
    }
    await supabaseService.signUpWithEmail(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoginMode = true;
    });
  }

  Future<void> _continueWithGoogle() async {
    if (!supabaseService.isSupabaseReady) {
      return;
    }
    await supabaseService.signInWithGoogle();
  }

  Future<void> _loginAsGuest() async {
    await supabaseService.loginAsGuest();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: supabaseService,
          builder: (context, _) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDDF5F1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.directions_transit_filled_outlined,
                                size: 36,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Davao PTMP Tracker',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Login with email, Google, or continue as guest.',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: const Color(0xFF4B5563),
                              ),
                            ),
                            if (supabaseService.initializationError != null) ...[
                              const SizedBox(height: 16),
                              _InfoBanner(
                                message: supabaseService.initializationError!,
                              ),
                            ],
                            if (supabaseService.errorMessage != null) ...[
                              const SizedBox(height: 16),
                              _ErrorBanner(message: supabaseService.errorMessage!),
                            ],
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty || !email.contains('@')) {
                                  return 'Enter a valid email address.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if ((value ?? '').length < 6) {
                                  return 'Password must be at least 6 characters.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: supabaseService.isLoading
                                    ? null
                                    : _loginWithEmail,
                                icon: const Icon(Icons.lock_open_outlined),
                                label: Text(
                                  supabaseService.isLoading
                                      ? 'Loading...'
                                      : (_isLoginMode
                                            ? 'Login with Email'
                                            : 'Register'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: supabaseService.isLoading
                                    ? null
                                    : _continueWithGoogle,
                                icon: const Icon(Icons.account_circle_outlined),
                                label: const Text('Continue with Gmail'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: supabaseService.isLoading
                                    ? null
                                    : _loginAsGuest,
                                icon: const Icon(Icons.person_outline),
                                label: const Text('Continue as Guest'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: supabaseService.isLoading
                                    ? null
                                    : () {
                                        setState(() {
                                          _isLoginMode = !_isLoginMode;
                                        });
                                      },
                                icon: const Icon(Icons.swap_horiz),
                                label: Text(
                                  _isLoginMode
                                      ? 'Need an account? Register'
                                      : 'Already registered? Login',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7D6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFFB91C1C)),
      ),
    );
  }
}
