import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../data/datasources/demo_seed_datasource.dart';

class JourneyUpdateScreen extends ConsumerStatefulWidget {
  const JourneyUpdateScreen({super.key, this.sessionId});

  final String? sessionId;

  @override
  ConsumerState<JourneyUpdateScreen> createState() =>
      _JourneyUpdateScreenState();
}

class _JourneyUpdateScreenState extends ConsumerState<JourneyUpdateScreen> {
  final _textController = TextEditingController();
  bool _isSaving = false;
  String? _selectedGroupId;
  bool _shareToGroup = true;
  bool _initializedGroupSelection = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final groupState = ref.read(groupControllerProvider);
      if (!_initializedGroupSelection && groupState.group != null) {
        setState(() {
          _selectedGroupId = groupState.group!.id;
          _initializedGroupSelection = true;
        });
      }
      ref.read(groupControllerProvider.notifier).loadMyGroups();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _saveUpdate() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      context.go('/home');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref
          .read(journeyWorkspaceProvider.notifier)
          .addJourneyUpdate(
            text: text,
            sessionId: widget.sessionId,
            targetGroupId: _shareToGroup ? _selectedGroupId : null,
            shareToGroup: _shareToGroup && _selectedGroupId != null,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            _shareToGroup && _selectedGroupId != null
                ? 'Journey update posted to your group.'
                : 'Journey update recorded.',
          ),
        ),
      );
      context.go('/home');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final groupState = ref.watch(groupControllerProvider);
    final availableGroups = [
      ...groupState.myGroups,
      if (groupState.group != null &&
          !groupState.myGroups.any((g) => g.id == groupState.group!.id))
        groupState.group!,
    ];

    if (!_initializedGroupSelection && availableGroups.isNotEmpty) {
      _selectedGroupId = groupState.group?.id ?? availableGroups.first.id;
      _initializedGroupSelection = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journey Update'),
        actions: [
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: FinishXSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What progress did you make today?',
                  style: textTheme.displaySmall,
                ),
                const SizedBox(height: FinishXSpacing.xs),
                Text(
                  'Optional — capture a short milestone for your journey log and group feed.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: FinishXColors.carbonSecondary,
                  ),
                ),
                const SizedBox(height: FinishXSpacing.lg),
                TextField(
                  controller: _textController,
                  maxLines: 3,
                  maxLength: 180,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Completed Module 4',
                  ),
                ),
                if (availableGroups.isNotEmpty) ...[
                  const SizedBox(height: FinishXSpacing.md),
                  Text('POST TO GROUP', style: textTheme.labelSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...availableGroups.map((g) {
                        final selected =
                            _shareToGroup && _selectedGroupId == g.id;
                        return ChoiceChip(
                          avatar: Icon(
                            g.isPublic
                                ? Icons.public_rounded
                                : Icons.lock_outline_rounded,
                            size: 15,
                            color: selected
                                ? const Color(0xFF061C19)
                                : FinishXColors.kineticMint,
                          ),
                          label: Text(g.name),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _shareToGroup = true;
                              _selectedGroupId = g.id;
                            });
                          },
                        );
                      }),
                      ChoiceChip(
                        avatar: Icon(
                          Icons.person_outline_rounded,
                          size: 15,
                          color: !_shareToGroup
                              ? const Color(0xFF061C19)
                              : FinishXColors.textSecondary,
                        ),
                        label: const Text('Personal only'),
                        selected: !_shareToGroup,
                        onSelected: (_) {
                          setState(() {
                            _shareToGroup = false;
                          });
                        },
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: FinishXSpacing.md),
                Text('EXAMPLES', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DemoSeedDataSource.updateInspirationExamples
                      .map(
                        (example) => ActionChip(
                          label: Text(example),
                          onPressed: () {
                            _textController.text = example;
                            _textController.selection = TextSelection.collapsed(
                              offset: example.length,
                            );
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: FinishXSpacing.xl),
                FinishXPrimaryButton(
                  label: 'Save Update',
                  isLoading: _isSaving,
                  onPressed: _saveUpdate,
                ),
                const SizedBox(height: 10),
                FinishXSecondaryButton(
                  label: 'Skip for Now',
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
