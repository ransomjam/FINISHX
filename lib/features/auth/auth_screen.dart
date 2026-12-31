import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/wizard_draft_provider.dart';
import '../../core/config/api_config.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../domain/enums/app_enums.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.isSignInIntent = false});

  final bool isSignInIntent;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showEmailForm = false;
  bool _isSignInMode = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  AuthProviderType? _loadingProvider;

  @override
  void initState() {
    super.initState();
    _isSignInMode = widget.isSignInIntent;
    _showEmailForm = widget.isSignInIntent;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _authenticateWithProvider(
    AuthProviderType provider, {
    required String name,
    required String email,
    String? password,
    String? googleIdToken,
    String? avatarUrl,
  }) async {
    setState(() {
      _isSubmitting = true;
      _loadingProvider = provider;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(
            provider: provider,
            displayName: name,
            email: email,
            password: password,
            googleIdToken: googleIdToken,
            avatarUrl: avatarUrl,
            isSignIn: _isSignInMode,
          );
      await ref.read(journeyWorkspaceProvider.notifier).reconcileTimeline();

      if (!mounted) return;
      final workspace = ref.read(journeyWorkspaceProvider);
      final archives = ref.read(archiveQueueControllerProvider).archives;
      if (workspace.hasOpenJourney || archives.isNotEmpty) {
        context.go('/home');
      } else {
        ref.read(journeyWizardProvider.notifier).reset(isQueueMode: false);
        context.go('/wizard');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: FinishXColors.mutedBrick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _loadingProvider = null;
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isSubmitting = true;
      _loadingProvider = AuthProviderType.google;
    });
    try {
      final googleSignIn = GoogleSignIn(
        scopes: const ['email', 'profile'],
        serverClientId: ApiConfig.googleServerClientId.isNotEmpty
            ? ApiConfig.googleServerClientId
            : null,
      );
      // Allow picking a different Google account cleanly on every sign-in
      await googleSignIn.signOut().catchError((_) => null);
      final account = await googleSignIn.signIn();
      if (account == null) {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
            _loadingProvider = null;
          });
        }
        return;
      }
      final auth = await account.authentication;
      await _authenticateWithProvider(
        AuthProviderType.google,
        name: account.displayName ?? account.email.split('@').first,
        email: account.email,
        googleIdToken: auth.idToken,
        avatarUrl: account.photoUrl,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _loadingProvider = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Google Sign-In failed. Ensure Android SHA-1 & Google Sign-In are enabled in Firebase Console. ($e)',
          ),
          backgroundColor: FinishXColors.mutedBrick,
        ),
      );
    }
  }

  Future<void> _promptProviderIdentityAndSignIn(
    AuthProviderType provider,
  ) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final result = await showDialog<({String name, String email})>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Continue with ${provider.label}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'Your name',
              ),
            ),
            const SizedBox(height: FinishXSpacing.sm),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 42)),
            onPressed: () {
              final n = nameCtrl.text.trim();
              final e = emailCtrl.text.trim();
              if (n.isEmpty || !e.contains('@')) return;
              Navigator.of(ctx).pop((name: n, email: e));
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      await _authenticateWithProvider(
        provider,
        name: result.name,
        email: result.email,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/welcome');
              }
            },
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: FinishXSpacing.xl),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: FinishXSpacing.md),
                Text(
                  widget.isSignInIntent
                      ? 'Welcome back'
                      : 'Create your account',
                  textAlign: TextAlign.center,
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: FinishXColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isSignInIntent
                      ? 'Sign in to access your ongoing commitment.'
                      : 'Join FinishX and start your next journey.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: FinishXColors.textSecondary,
                  ),
                ),
                const SizedBox(height: FinishXSpacing.xl),

                // Continue with Google (White pill)
                AbsorbPointer(
                  absorbing: _isSubmitting,
                  child: Column(
                    children: [
                      _MockupAuthProviderButton(
                        label: _loadingProvider == AuthProviderType.google
                            ? 'Signing in with Google...'
                            : 'Continue with Google',
                        isWhite: true,
                        isLoading: _loadingProvider == AuthProviderType.google,
                        iconWidget: const _GoogleGIcon(),
                        onPressed: _signInWithGoogle,
                      ),
                      const SizedBox(height: 14),

                      // Continue with Apple (White pill)
                      _MockupAuthProviderButton(
                        label: _loadingProvider == AuthProviderType.apple
                            ? 'Signing in with Apple...'
                            : 'Continue with Apple',
                        isWhite: true,
                        isLoading: _loadingProvider == AuthProviderType.apple,
                        iconWidget: const Icon(
                          Icons.apple_rounded,
                          size: 22,
                          color: Colors.black,
                        ),
                        onPressed: () => _promptProviderIdentityAndSignIn(
                          AuthProviderType.apple,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Continue with Email (Dark outlined pill)
                      _MockupAuthProviderButton(
                        label: 'Continue with Email',
                        isWhite: false,
                        isLoading: false,
                        iconWidget: const Icon(
                          Icons.mail_outline_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                        onPressed: () =>
                            setState(() => _showEmailForm = !_showEmailForm),
                      ),
                    ],
                  ),
                ),

                if (_showEmailForm) ...[
                  const SizedBox(height: FinishXSpacing.lg),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (!_isSignInMode) ...[
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              hintText: 'Your name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (val) {
                              if (!_isSignInMode &&
                                  (val == null || val.trim().length < 2)) {
                                return 'Please enter your name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: FinishXSpacing.sm),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            hintText: 'alex@example.com',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                          validator: (val) {
                            final v = val?.trim() ?? '';
                            if (v.isEmpty || !v.contains('@')) {
                              return 'Please enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: FinishXSpacing.sm),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: _isSignInMode
                                ? 'Enter your password'
                                : 'At least 8 characters',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                          validator: (val) {
                            final v = val ?? '';
                            if (_isSignInMode) {
                              if (v.isEmpty) {
                                return 'Please enter your password.';
                              }
                            } else if (v.length < 8) {
                              return 'Password must be at least 8 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: FinishXSpacing.md),
                        FinishXPrimaryButton(
                          label: _loadingProvider == AuthProviderType.email
                              ? (_isSignInMode
                                    ? 'Signing in...'
                                    : 'Creating account...')
                              : (_isSignInMode ? 'Sign In' : 'Create Account'),
                          isLoading: _loadingProvider == AuthProviderType.email,
                          useMintFill: true,
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  if (_formKey.currentState?.validate() ==
                                      true) {
                                    _authenticateWithProvider(
                                      AuthProviderType.email,
                                      name: _nameController.text,
                                      email: _emailController.text,
                                      password: _passwordController.text,
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: FinishXSpacing.xl),
                Text(
                  'or',
                  style: textTheme.bodySmall?.copyWith(
                    color: FinishXColors.textMuted,
                  ),
                ),
                const SizedBox(height: FinishXSpacing.md),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isSignInMode = !_isSignInMode;
                      _showEmailForm = true;
                    });
                  },
                  child: RichText(
                    text: TextSpan(
                      style: textTheme.bodyMedium?.copyWith(
                        color: FinishXColors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: _isSignInMode
                              ? "Don't have an account? "
                              : 'Already have an account? ',
                        ),
                        TextSpan(
                          text: _isSignInMode ? 'Create Account' : 'Sign In',
                          style: const TextStyle(
                            color: FinishXColors.kineticMint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: FinishXSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MockupAuthProviderButton extends StatelessWidget {
  const _MockupAuthProviderButton({
    required this.label,
    required this.isWhite,
    required this.iconWidget,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final bool isWhite;
  final Widget iconWidget;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final bg = isWhite ? Colors.white : FinishXColors.cardSurface;
    final fg = isWhite ? Colors.black : Colors.white;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg,
        disabledForegroundColor: fg,
        side: isWhite
            ? null
            : const BorderSide(color: FinishXColors.cardBorder, width: 1.2),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinishXSpacing.radiusPill),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: isWhite
                    ? FinishXColors.forestInk
                    : FinishXColors.kineticMint,
              ),
            )
          else
            iconWidget,
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Official 4-color Google "G" sign-in mark.
class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.21;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red top arc (-142 deg to -42 deg)
    canvas.drawArc(
      rect,
      -142 * math.pi / 180,
      100 * math.pi / 180,
      false,
      arcPaint(const Color(0xFFEA4335)),
    );
    // Yellow left arc (142 deg to 218 deg)
    canvas.drawArc(
      rect,
      142 * math.pi / 180,
      78 * math.pi / 180,
      false,
      arcPaint(const Color(0xFFFBBC05)),
    );
    // Green bottom arc (40 deg to 144 deg)
    canvas.drawArc(
      rect,
      40 * math.pi / 180,
      104 * math.pi / 180,
      false,
      arcPaint(const Color(0xFF34A853)),
    );
    // Blue right-bottom arc (-8 deg to 42 deg)
    canvas.drawArc(
      rect,
      -8 * math.pi / 180,
      50 * math.pi / 180,
      false,
      arcPaint(const Color(0xFF4285F4)),
    );

    // Blue horizontal crossbar of the "G"
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - strokeWidth * 0.05,
        center.dy - strokeWidth / 2,
        radius + strokeWidth * 0.52,
        strokeWidth,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
