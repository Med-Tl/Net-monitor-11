import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Group 2: GlobalKeys for Form validation & TextEditingControllers
  final _loginFormKey = GlobalKey<FormState>();
  final _pinFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController(text: 'admin@netmonitor.io');
  final _passwordController = TextEditingController(text: 'password123');
  final _pinController = TextEditingController();

  // Group 2: Local state using setState()
  bool _obscurePassword = true;
  String? _pinError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_loginFormKey.currentState!.validate()) {
      context.read<AppProvider>().submitCredentials(
            _emailController.text.trim(),
            _passwordController.text,
          );
    }
  }

  Future<void> _handleVerifyPin() async {
    if (_pinFormKey.currentState!.validate()) {
      final success = await context.read<AppProvider>().verify2FA(
            _pinController.text.trim(),
          );
      if (!success && mounted) {
        setState(() {
          _pinError = 'Invalid security PIN. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AppProvider>().authState;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: authState == AuthState.awaiting2FA
                    ? _build2FAForm()
                    : _buildLoginForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.security, size: 48, color: Colors.teal),
          const SizedBox(height: 16),
          const Text(
            'NetMonitor Admin',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Step 1: Sign in to access infrastructure',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Admin Email',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || !value.contains('@')) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _handleLogin,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Continue to 2FA'),
          ),
        ],
      ),
    );
  }

  Widget _build2FAForm() {
    return Form(
      key: _pinFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.phonelink_lock, size: 48, color: Colors.orange),
          const SizedBox(height: 16),
          const Text(
            '2FA Security Verification',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your 4-digit authenticator PIN',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 12),
            decoration: InputDecoration(
              labelText: '4-Digit PIN',
              errorText: _pinError,
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.length != 4) {
                return 'Enter exactly 4 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _handleVerifyPin,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Verify & Unlock Dashboard'),
          ),
          TextButton(
            onPressed: () => context.read<AppProvider>().logout(),
            child: const Text('Back to Login'),
          ),
        ],
      ),
    );
  }
}
