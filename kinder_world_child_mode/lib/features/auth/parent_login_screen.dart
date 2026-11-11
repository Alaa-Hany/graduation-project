import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/auth_error_localizer.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/maintenance_mode_provider.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/core/utils/email_validation.dart';
import 'package:kinder_world/core/widgets/auth_widgets.dart';
import 'package:kinder_world/routing/route_paths.dart';

class ParentLoginScreen extends ConsumerStatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  ConsumerState<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends ConsumerState<ParentLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _formFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final authController = ref.read(authControllerProvider.notifier);
    setState(() => _isLoading = true);

    final success = await authController.loginParent(
      email: _emailController.text.trim().toLowerCase(),
      password: _passwordController.text,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        context.go(Routes.parentDashboard);
      } else {
        final authState = ref.read(authControllerProvider);
        if (authState.requiresEmailVerification &&
            (authState.pendingVerificationEmail?.isNotEmpty ?? false)) {
          context.go(
            Routes.parentVerifyEmail,
            extra: {'email': authState.pendingVerificationEmail},
          );
          return;
        }
        final error = authState.error;
        _showError(error ?? AppLocalizations.of(context)!.loginFailed);
      }
    }
  }

  void _showError(String message) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final isInMaintenance = ref.read(maintenanceModeProvider);
    final displayMessage = isInMaintenance
        ? l10n.maintenanceMode
        : localizeAuthErrorMessage(message, l10n);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(displayMessage)),
          ],
        ),
        backgroundColor: colors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);
    final isLoading = _isLoading || authState.isLoading;
    final auth = context.authTheme;
    final text = context.text;

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: FadeTransition(
            opacity: _formFade,
            child: SlideTransition(
              position: _formSlide,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.sm,
                  AppSpacing.xxl,
                  AppSpacing.xxxl,
                ),
                child: KwMaxWidth(
                  maxWidth: AppBreakpoints.formMaxWidth,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AuthTopBar(
                          onBack: () =>
                              context.appBack(fallback: Routes.selectUserType),
                          icon: Icons.shield_rounded,
                          label: l10n.parentPortal,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                          // Section title
                          Text(
                            l10n.signIn,
                            style: text.headlineMedium?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: auth.textPrimary,
                              letterSpacing: -0.6,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.parentLoginSubtitle,
                            style: text.bodyLarge?.copyWith(
                              fontSize: 16,
                              color: auth.textMuted,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Email field
                          AuthInputField(
                            controller: _emailController,
                            label: l10n.email,
                            hint: l10n.emailHint,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            enableSuggestions: false,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.emailRequired;
                              }
                              if (!isValidEmailFormat(value)) {
                                return l10n.invalidEmail;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password field
                          AuthInputField(
                            controller: _passwordController,
                            label: l10n.password,
                            hint: l10n.passwordHint,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: auth.textHint,
                                size: 20,
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.passwordRequired;
                              }
                              if (value.length < 6) {
                                return l10n.passwordTooShort;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),

                          // Forgot password
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: () =>
                                  context.go('/parent/forgot-password'),
                              style: TextButton.styleFrom(
                                foregroundColor: auth.brand,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 4),
                              ),
                              child: Text(
                                l10n.forgotPassword,
                                style: text.labelMedium?.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: auth.brand,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Login button
                          GradientButton(
                            label: l10n.login,
                            isLoading: isLoading,
                            onPressed: isLoading ? null : _login,
                            gradientColors: [
                              auth.brandDeep,
                              auth.brandLight,
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Divider
                          const AuthDivider(),
                          const SizedBox(height: 24),

                          // Create account button
                          OutlineAuthButton(
                            label: l10n.createAccount,
                            onPressed: () => context.go('/parent/register'),
                            borderColor: auth.brand,
                            textColor: auth.brand,
                          ),
                          const SizedBox(height: 28),

                          // COPPA note
                          Center(
                            child: Text(
                              l10n.coppaGdprNote,
                              style: text.bodySmall?.copyWith(
                                fontSize: 12,
                                color: auth.textHint,
                              ),
                              textAlign: TextAlign.center,
                            ),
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
    );
  }
}
