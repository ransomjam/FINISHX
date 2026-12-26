import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../application/providers/app_providers.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_user_avatar.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isUpdatingPhoto = false;

  Future<void> _pickProfilePhoto(ImageSource source) async {
    setState(() => _isUpdatingPhoto = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      await ref.read(authControllerProvider.notifier).updateAvatar(dataUri);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile photo updated')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not update photo: $e')));
      }
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

  Future<void> _showPhotoOptions(bool hasPhoto) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: FinishXColors.cardBorder,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: FinishXColors.kineticMint,
              ),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickProfilePhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: FinishXColors.kineticMint,
              ),
              title: const Text(
                'Take a Photo',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickProfilePhoto(ImageSource.camera);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: FinishXColors.mutedBrick,
                ),
                title: const Text(
                  'Remove Photo',
                  style: TextStyle(color: FinishXColors.mutedBrick),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await ref
                      .read(authControllerProvider.notifier)
                      .updateAvatar(null, clearAvatar: true);
                },
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _editName(String currentName) async {
    final ctrl = TextEditingController(text: currentName);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit display name'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 42)),
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      await ref
          .read(authControllerProvider.notifier)
          .updateDisplayName(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final sync = ref.watch(syncControllerProvider);
    final queueCount = ref.watch(archiveQueueControllerProvider).queue.length;
    final user = auth.user;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: const Text(
          'Profile & Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: FinishXSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user != null)
                  FinishXCard(
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _isUpdatingPhoto
                              ? null
                              : () => _showPhotoOptions(
                                  user.avatarUrl != null &&
                                      user.avatarUrl!.isNotEmpty,
                                ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: FinishXColors.kineticMint,
                                    width: 1.8,
                                  ),
                                ),
                                child: FinishXUserAvatar(
                                  initials: user.initials,
                                  avatarUrl: user.avatarUrl,
                                  radius: 28,
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: FinishXColors.kineticMint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _isUpdatingPhoto
                                      ? const Padding(
                                          padding: EdgeInsets.all(5),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF061C19),
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 13,
                                          color: Color(0xFF061C19),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: FinishXSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                user.email,
                                style: textTheme.bodySmall?.copyWith(
                                  color: FinishXColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              GestureDetector(
                                onTap: _isUpdatingPhoto
                                    ? null
                                    : () => _showPhotoOptions(
                                        user.avatarUrl != null &&
                                            user.avatarUrl!.isNotEmpty,
                                      ),
                                child: const Text(
                                  'Change photo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: FinishXColors.kineticMint,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit name',
                          onPressed: () => _editName(user.name),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: FinishXColors.kineticMint,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: FinishXSpacing.lg),
                FinishXCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.layers_outlined,
                          color: FinishXColors.kineticMint,
                        ),
                        title: const Text(
                          'Journey Queue',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          queueCount == 0
                              ? 'No queued journeys'
                              : '$queueCount queued',
                          style: const TextStyle(
                            color: FinishXColors.textSecondary,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: FinishXColors.textSecondary,
                        ),
                        onTap: () => context.push('/queue'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.auto_stories_outlined,
                          color: FinishXColors.kineticMint,
                        ),
                        title: const Text(
                          'Weekly Check-In',
                          style: TextStyle(color: Colors.white),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: FinishXColors.textSecondary,
                        ),
                        onTap: () => context.push('/weekly-checkin'),
                      ),
                      const Divider(height: 1),
                      SwitchListTile.adaptive(
                        activeTrackColor: FinishXColors.forestInk,
                        activeThumbColor: FinishXColors.kineticMint,
                        title: const Text(
                          'Offline Mode',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: sync.isOfflineMode,
                        onChanged: (val) {
                          ref
                              .read(syncControllerProvider.notifier)
                              .toggleOfflineMode(val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FinishXSpacing.xl),
                FinishXSecondaryButton(
                  label: 'Sign Out',
                  isDestructive: true,
                  icon: Icons.logout_rounded,
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go('/welcome');
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
