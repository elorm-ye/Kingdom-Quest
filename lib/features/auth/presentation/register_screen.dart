import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_pop_scope.dart';
import '../../../shared/widgets/shadcn_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  String _gender = 'preferNotToSay';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref
        .read(authNotifierProvider.notifier)
        .signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          displayName: _nameCtrl.text.trim(),
          gender: _gender,
        );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account created! Check your email to confirm your account, then sign in.',
          ),
          duration: Duration(seconds: 5),
        ),
      );
      context.go('/login');
    } else {
      final msg =
          ref.read(authNotifierProvider.notifier).errorMessage ??
          'Registration failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return AppPopScope(
      fallbackRoute: '/login',
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallbackRoute: '/login'),
          title: const Text('Create Account'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Join Kingdom Quest',
                  style: textTheme.displayLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'A safe, sacred space for young people',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                // shadcn-style form card
                ShadcnCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  bordered: true,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShadcnFormField(
                          label: 'Full Name',
                          hintText: 'Enter your name',
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          prefixIcon: Icons.person_outline,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ShadcnFormField(
                          label: 'Email',
                          hintText: 'your@email.com',
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ShadcnFormField(
                          label: 'Gender',
                          controller: TextEditingController(text: _gender == 'male' ? 'Brother (Male)' : _gender == 'female' ? 'Sister (Female)' : 'Prefer not to say'),
                          readOnly: true,
                          prefixIcon: Icons.person_outline,
                          onSuffixIconPressed: () => _showGenderPicker(context),
                          suffixIcon: Icons.keyboard_arrow_down,
                          validator: (v) => v == null || v.isEmpty ? 'Select gender' : null,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ShadcnFormField(
                          label: 'Password',
                          hintText: 'Min 6 characters',
                          controller: _passCtrl,
                          obscureText: _obscure,
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: Icons.visibility_outlined,
                          onSuffixIconPressed: () => setState(() => _obscure = !_obscure),
                          validator: (v) =>
                              v != null && v.length >= 6 ? null : 'Min 6 characters',
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ShadcnFormField(
                          label: 'Confirm Password',
                          hintText: 'Re-enter password',
                          controller: _confirmCtrl,
                          obscureText: true,
                          prefixIcon: Icons.lock_outline_rounded,
                          validator: (v) =>
                              v != _passCtrl.text ? 'Passwords do not match' : null,
                        ),
                        const SizedBox(height: AppSpacing.xxxl),
                        SizedBox(
                          width: double.infinity,
                          child: ShadcnButton(
                            variant: ButtonVariant.primary,
                            onPressed: isLoading ? null : _register,
                            loading: isLoading,
                            child: Text(
                              isLoading ? '' : 'Create Account',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (isLoading)
                          SizedBox(
                            height: 20,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Text(
                          'Sign In',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.huge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showGenderPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => ShadcnDialog(
        title: 'Select Gender',
        description: 'Choose how you would like to be addressed.',
        actions: [
          ShadcnDialogAction(
            text: 'Brother (Male)',
            onPressed: () {
              setState(() => _gender = 'male');
              Navigator.of(dialogContext).pop();
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          ShadcnDialogAction(
            text: 'Sister (Female)',
            onPressed: () {
              setState(() => _gender = 'female');
              Navigator.of(dialogContext).pop();
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          ShadcnDialogPrimary(
            text: 'Prefer not to say',
            onPressed: () {
              setState(() => _gender = 'preferNotToSay');
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      ),
    );
  }
}
