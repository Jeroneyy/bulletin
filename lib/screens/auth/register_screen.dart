import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/glass_card.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();
  bool _obscure = true;
  bool _registrationComplete = false;

  @override
  void dispose() { _nameC.dispose(); _emailC.dispose(); _passC.dispose(); _confirmC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(children: [
        Positioned(top: -100, left: -100, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppTheme.secondary.withValues(alpha: 0.12), Colors.transparent])))),
        Positioned(bottom: -80, right: -60, child: Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppTheme.primary.withValues(alpha: 0.1), Colors.transparent])))),
        Center(child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _registrationComplete ? _buildSuccessView() : _buildRegisterForm(auth),
          ),
        )),
      ]),
    );
  }

  /// Success view shown after registration — tells user to wait for approval.
  Widget _buildSuccessView() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.amber.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.amber.withValues(alpha: 0.3), width: 2),
        ),
        child: const Icon(Icons.hourglass_top, color: AppTheme.amber, size: 48),
      ),
      const SizedBox(height: 24),
      Text('Registration Submitted!', style: Theme.of(context).textTheme.displayMedium),
      const SizedBox(height: 8),
      GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.amber.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.amber.withValues(alpha: 0.25)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline, color: AppTheme.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Your account has been created and is now pending approval. '
                'An admin will review your registration. You will be able to sign in once approved.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textPrimary, height: 1.5),
              )),
            ]),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Go to Sign In'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Back to Bulletin'),
          ),
        ]),
      ),
    ]);
  }

  /// Registration form.
  Widget _buildRegisterForm(AuthProvider auth) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8))]),
        child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1)),
      ),
      const SizedBox(height: 24),
      Text('Create Account', style: Theme.of(context).textTheme.displayMedium),
      const SizedBox(height: 4),
      Text('Register as staff (requires admin approval)', style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 32),
      GlassCard(
        padding: const EdgeInsets.all(32),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (auth.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.tertiary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.tertiary.withValues(alpha: 0.3))),
              child: Row(children: [Icon(Icons.error_outline, color: AppTheme.tertiary, size: 18), const SizedBox(width: 8), Expanded(child: Text(auth.errorMessage!, style: TextStyle(color: AppTheme.tertiary, fontSize: 13)))]),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline, size: 20)), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _emailC, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline, size: 20)), keyboardType: TextInputType.emailAddress, validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _passC, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline, size: 20), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure))), obscureText: _obscure, validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _confirmC, decoration: const InputDecoration(labelText: 'Confirm Password', prefixIcon: Icon(Icons.lock_outline, size: 20)), obscureText: _obscure, validator: (v) => v != _passC.text ? 'Passwords do not match' : null),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: GradientButton(label: 'Create Account', isLoading: auth.isLoading, onPressed: () => _register(auth))),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Already have an account? ', style: Theme.of(context).textTheme.bodySmall),
            TextButton(onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login), child: const Text('Sign In')),
          ]),
        ])),
      ),
      const SizedBox(height: 16),
      TextButton.icon(onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home), icon: const Icon(Icons.arrow_back, size: 16), label: const Text('Back to Bulletin')),
    ]);
  }

  Future<void> _register(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    auth.clearError();
    final success = await auth.register(_emailC.text, _passC.text, _nameC.text);
    if (success && mounted) {
      setState(() => _registrationComplete = true);
    }
  }
}
