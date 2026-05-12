import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/glass_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _emailC.dispose(); _passC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Background gradient orbs
          Positioned(top: -100, right: -100, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppTheme.primary.withValues(alpha: 0.15), Colors.transparent])))),
          Positioned(bottom: -120, left: -80, child: Container(width: 350, height: 350, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppTheme.secondary.withValues(alpha: 0.1), Colors.transparent])))),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo area
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset('assets/images/brgy_delapaz.jpg', width: 72, height: 72, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('De La Paz Bulletin', style: Theme.of(context).textTheme.displayMedium),
                    const SizedBox(height: 4),
                    Text('Staff Portal', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 32),

                    GlassCard(
                      padding: EdgeInsets.all(size.width < 400 ? 20 : 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sign In', style: Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text('Enter your credentials to continue', style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 24),

                            if (auth.errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppTheme.tertiary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.tertiary.withValues(alpha: 0.3))),
                                child: Row(children: [Icon(Icons.error_outline, color: AppTheme.tertiary, size: 18), const SizedBox(width: 8), Expanded(child: Text(auth.errorMessage!, style: TextStyle(color: AppTheme.tertiary, fontSize: 13)))]),
                              ),
                              const SizedBox(height: 16),
                            ],

                            TextFormField(
                              controller: _emailC,
                              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline, size: 20)),
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passC,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                                suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
                              ),
                              obscureText: _obscure,
                              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _forgotPassword(context, auth),
                                child: const Text('Forgot Password?', style: TextStyle(fontSize: 13)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: GradientButton(label: 'Sign In', isLoading: auth.isLoading, onPressed: () => _login(auth)),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Don't have an account? ", style: Theme.of(context).textTheme.bodySmall),
                                TextButton(onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.register), child: const Text('Register')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Back to Bulletin'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _login(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    auth.clearError();
    final success = await auth.signIn(_emailC.text, _passC.text);
    if (success && mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.staffDashboard);
    }
  }

  void _forgotPassword(BuildContext context, AuthProvider auth) {
    final emailC = TextEditingController(text: _emailC.text);
    showDialog(context: context, builder: (dialogCtx) => AlertDialog(
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.lock_reset, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        const Text('Reset Password'),
      ]),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your email address and we\'ll send you a password reset link to your Gmail.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailC,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.mail_outline, size: 20),
              hintText: 'example@gmail.com',
            ),
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            if (emailC.text.trim().isEmpty || !emailC.text.contains('@')) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter a valid email address.'),
                  backgroundColor: AppTheme.tertiary,
                ),
              );
              return;
            }
            auth.clearError();
            final success = await auth.resetPassword(emailC.text.trim());
            if (dialogCtx.mounted) {
              Navigator.pop(dialogCtx);
            }
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Password reset email sent to ${emailC.text.trim()}. Check your Gmail inbox.')),
                  ]),
                  backgroundColor: AppTheme.secondary,
                  duration: const Duration(seconds: 5),
                ),
              );
            } else if (!success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(auth.errorMessage ?? 'Failed to send reset email. Please check the email address.'),
                  backgroundColor: AppTheme.tertiary,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          },
          icon: const Icon(Icons.send, size: 16),
          label: const Text('Send Reset Link'),
        ),
      ],
    ));
  }
}
