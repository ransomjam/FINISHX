import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../application/providers/wizard_draft_provider.dart';
import '../../core/config/api_config.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/widgets/course_thumbnail_image.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../data/datasources/course_catalogue_data.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/finishx_course.dart';
import '../courses/widgets/course_picker_sheet.dart';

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
  FinishXCourse? _selectedStarterCourse;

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
    setState(() => _isSubmitting = true);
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

      final starterCourse = _selectedStarterCourse;
      if (starterCourse != null) {
        await ref
            .read(coursesControllerProvider.notifier)
            .setFollowing(starterCourse, isFollowing: true);
      }

      if (!mounted) return;
      final workspace = ref.read(journeyWorkspaceProvider);
      final archives = ref.read(archiveQueueControllerProvider).archives;
      if (workspace.hasOpenJourney || archives.isNotEmpty) {
        context.go('/home');
      } else {
        ref
            .read(journeyWizardProvider.notifier)
            .reset(isQueueMode: false, preselectedCourse: starterCourse);
        if (starterCourse != null) {
          context.go(
            '/wizard?courseId=${Uri.encodeComponent(starterCourse.id)}',
          );
        } else {
          context.go('/wizard');
        }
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isSubmitting = true);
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
        if (mounted) setState(() => _isSubmitting = false);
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
      setState(() => _isSubmitting = false);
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
    final starterPreviews = kFinishXCourseCatalogue
        .where((c) => c.isFeatured)
        .take(8)
        .toList();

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
                const SizedBox(height: FinishXSpacing.lg),

                // Optional Starter Course Picker during Sign Up
                if (!widget.isSignInIntent) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132A24),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _selectedStarterCourse != null
                            ? FinishXColors.kineticMint.withValues(alpha: 0.55)
                            : FinishXColors.cardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Start with a Course (Optional)',
                                style: TextStyle(
                                  fontFamily: FinishXTypography.headingFont,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final picked =
                                    await CoursePickerBottomSheet.show(
                                      context,
                                      selectedCourseId:
                                          _selectedStarterCourse?.id,
                                    );
                                if (picked != null && mounted) {
                                  setState(
                                    () => _selectedStarterCourse = picked,
                                  );
                                }
                              },
                              child: const Text(
                                'Browse 150 →',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _selectedStarterCourse != null
                              ? 'Selected: ${_selectedStarterCourse!.title}'
                              : 'Pick a curated course to pre-load weekly milestones & group prompts, or skip.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _selectedStarterCourse != null
                                ? FinishXColors.kineticMint
                                : FinishXColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 124,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: starterPreviews.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final course = starterPreviews[index];
                              final selected =
                                  _selectedStarterCourse?.id == course.id;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedStarterCourse = selected
                                        ? null
                                        : course;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 148,
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? FinishXColors.kineticMint.withValues(
                                            alpha: 0.15,
                                          )
                                        : const Color(0xFF0D211C),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: selected
                                          ? FinishXColors.kineticMint
                                          : FinishXColors.cardBorder,
                                      width: selected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CourseThumbnailImage(
                                        course: course,
                                        height: 58,
                                        borderRadius: 9,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        course.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily:
                                              FinishXTypography.headingFont,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          height: 1.2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const Spacer(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              course.shortProvider,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 9.5,
                                                color: Color(0xFFA8C1B8),
                                              ),
                                            ),
                                          ),
                                          if (selected)
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              size: 14,
                                              color: FinishXColors.kineticMint,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FinishXSpacing.lg),
                ],

                // Continue with Google (White pill)
                _MockupAuthProviderButton(
                  label: 'Continue with Google',
                  isWhite: true,
                  iconWidget: const _GoogleGIcon(),
                  onPressed: _isSubmitting ? null : _signInWithGoogle,
                ),
                const SizedBox(height: 14),

                // Continue with Apple (White pill)
                _MockupAuthProviderButton(
                  label: 'Continue with Apple',
                  isWhite: true,
                  iconWidget: const Icon(
                    Icons.apple_rounded,
                    size: 22,
                    color: Colors.black,
                  ),
                  onPressed: _isSubmitting
                      ? null
                      : () => _promptProviderIdentityAndSignIn(
                          AuthProviderType.apple,
                        ),
                ),
                const SizedBox(height: 14),

                // Continue with Email (Dark outlined pill)
                _MockupAuthProviderButton(
                  label: 'Continue with Email',
                  isWhite: false,
                  iconWidget: const Icon(
                    Icons.mail_outline_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                  onPressed: _isSubmitting
                      ? null
                      : () => setState(() => _showEmailForm = !_showEmailForm),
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
                          label: _isSignInMode ? 'Sign In' : 'Create Account',
                          isLoading: _isSubmitting,
                          useMintFill: true,
                          onPressed: () {
                            if (_formKey.currentState?.validate() == true) {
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
  });

  final String label;
  final bool isWhite;
  final Widget iconWidget;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isWhite ? Colors.white : FinishXColors.cardSurface,
        foregroundColor: isWhite ? Colors.black : Colors.white,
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
          iconWidget,
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isWhite ? Colors.black : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w900,
          fontSize: 16,
          height: 1.0,
        ),
      ),
    );
  }
}
