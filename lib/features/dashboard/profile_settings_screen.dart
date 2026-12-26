import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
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
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: FinishXColors.cardSurfaceLight,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: FinishXColors.kineticMint,
                            ),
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
