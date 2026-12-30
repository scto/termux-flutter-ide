import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import '../theme/app_theme.dart';
import 'git_service.dart';
import 'git_branch_provider.dart';
import 'git_history_widget.dart';
import 'git_diff_dialog.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

class GitWidget extends ConsumerStatefulWidget {
  const GitWidget({super.key});

  @override
  ConsumerState<GitWidget> createState() => _GitWidgetState();
}

class _GitWidgetState extends ConsumerState<GitWidget> {
  final _commitController = TextEditingController();
  bool _isCommitting = false;

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(gitStatusProvider);
    final projectPath = ref.watch(projectPathProvider);

    final branchAsync = ref.watch(gitBranchProvider);

    if (projectPath == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_off, size: 48, color: AppTheme.textDisabled),
            SizedBox(height: 16),
            Text(
              l10n.noProjectSelected,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            SizedBox(height: 8),
            Text(
              l10n.openAProjectToSeeGit,
              style: TextStyle(color: AppTheme.textDisabled, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final currentDir = projectPath;

    return DefaultTabController(
      length: 2,
      child: Material(
        color: AppTheme.surface,
        child: Column(
          children: [
            // Git Actions Toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: AppTheme.surface,
              child: Row(
                children: [
                  const Icon(Icons.call_split, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final branchStateAsync = ref.watch(branchProvider);
                        final currentBranch =
                            branchStateAsync.asData?.value.currentBranch ??
                                branchAsync.asData?.value ??
                                '';

                        return PopupMenuButton<String>(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  currentBranch.isEmpty ? '...' : currentBranch,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down, size: 16),
                            ],
                          ),
                          onSelected: (branch) async {
                            if (branch == '__new__') {
                              _showNewBranchDialog(currentDir);
                            } else {
                              await _checkout(currentDir, branch);
                            }
                          },
                          itemBuilder: (context) {
                            final branchState = branchStateAsync.asData?.value;
                            final localBranches = branchState?.localBranches ?? [];
                            final remoteBranches =
                                branchState?.remoteBranches ?? [];

                            final items = <PopupMenuEntry<String>>[];

                            if (localBranches.isNotEmpty) {
                              items.add(PopupMenuItem<String>(
                                enabled: false,
                                height: 24,
                                child: Text(
                                  l10n.localBranches,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDisabled,
                                  ),
                                ),
                              ));
                              for (final b in localBranches) {
                                items.add(PopupMenuItem<String>(
                                  value: b.name,
                                  child: Row(
                                    children: [
                                      if (b.name == currentBranch)
                                        const Icon(Icons.check,
                                            size: 14, color: Colors.green)
                                      else
                                        const SizedBox(width: 14),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          b.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ));
                              }
                            }

                            if (remoteBranches.isNotEmpty) {
                              if (items.isNotEmpty) {
                                items.add(const PopupMenuDivider());
                              }
                              items.add(PopupMenuItem<String>(
                                enabled: false,
                                height: 24,
                                child: Text(
                                  l10n.remoteBranches,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDisabled,
                                  ),
                                ),
                              ));
                              for (final b in remoteBranches) {
                                items.add(PopupMenuItem<String>(
                                  value: b.name,
                                  child: Row(
                                    children: [
                                      const Icon(Icons.cloud_queue,
                                          size: 14,
                                          color: AppTheme.textSecondary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          b.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ));
                              }
                            }

                            if (items.isNotEmpty) {
                              items.add(const PopupMenuDivider());
                            }
                            items.add(PopupMenuItem<String>(
                              value: '__new__',
                              child: Row(
                                children: [
                                  Icon(Icons.add,
                                      size: 14, color: Color(0xFF89B4FA)),
                                  SizedBox(width: 8),
                                  Text(l10n.newBranch),
                                ],
                              ),
                            ));

                            return items;
                          },
                        );
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.sync, size: 16),
                    tooltip: l10n.pull,
                    onPressed: () => _pull(currentDir),
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                    tooltip: l10n.push,
                    onPressed: () => _push(currentDir),
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 16),
                    tooltip: l10n.refresh,
                    onPressed: () {
                      ref.invalidate(gitStatusProvider);
                      ref.invalidate(gitBranchProvider);
                      ref.invalidate(gitBranchListProvider);
                      ref.invalidate(branchProvider);
                      ref.invalidate(gitHistoryProvider);
                    },
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Tabs
            TabBar(
              tabs: [
                Tab(text: l10n.changes),
                Tab(text: l10n.history),
              ],
              labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              indicatorColor: AppTheme.secondary,
              labelColor: AppTheme.secondary,
              unselectedLabelColor: AppTheme.textDisabled,
            ),
            const Divider(height: 1),
            // Content
            Expanded(
              child: TabBarView(
                children: [
                  // Changes Tab
                  Column(
                    children: [
                      Expanded(
                        child: statusAsync.when(
                          data: (changes) {
                            if (changes.isEmpty) {
                              return _buildEmptyState(currentDir);
                            }
                            return _buildChangesList(
                                context, changes, currentDir);
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, stack) => Center(child: Text(l10n.error(e))),
                        ),
                      ),
                      if (statusAsync.hasValue && statusAsync.value!.isNotEmpty)
                        _buildCommitBox(currentDir),
                    ],
                  ),
                  // History Tab
                  const GitHistoryWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pull(String path) async {
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(SnackBar(content: Text(l10n.pulling)));
    try {
      final result = await ref.read(gitServiceProvider).pull(path);
      scaffold.hideCurrentSnackBar();
      if (result.success) {
        scaffold
            .showSnackBar(SnackBar(content: Text(l10n.pulled(result.stdout))));
      } else {
        scaffold.showSnackBar(
            SnackBar(content: Text(l10n.pullFailed(result.stderr))));
      }
      ref.invalidate(gitStatusProvider);
      ref.invalidate(gitHistoryProvider);
    } catch (e) {
      scaffold.showSnackBar(SnackBar(content: Text(l10n.error(e))));
    }
  }

  Future<void> _push(String path) async {
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(SnackBar(content: Text(l10n.pushing)));
    try {
      final result = await ref.read(gitServiceProvider).push(path);
      scaffold.hideCurrentSnackBar();
      if (result.success) {
        scaffold.showSnackBar(SnackBar(content: Text(l10n.pushSuccessful)));
      } else {
        scaffold.showSnackBar(
            SnackBar(content: Text(l10n.pushFailed(result.stderr))));
      }
    } catch (e) {
      scaffold.showSnackBar(SnackBar(content: Text(l10n.error(e))));
    }
  }

  Future<void> _checkout(String path, String branch) async {
    final scaffold = ScaffoldMessenger.of(context);
    scaffold.showSnackBar(SnackBar(content: Text(l10n.switchingTo(branch))));
    try {
      final result = await ref.read(gitServiceProvider).checkout(path, branch);
      scaffold.hideCurrentSnackBar();
      if (result.success) {
        scaffold.showSnackBar(SnackBar(content: Text(l10n.nowOn(branch))));
      } else {
        scaffold.showSnackBar(
            SnackBar(content: Text(l10n.checkoutFailed(result.stderr))));
      }
      ref.invalidate(gitBranchProvider);
      ref.invalidate(gitBranchListProvider);
      ref.invalidate(branchProvider);
      ref.invalidate(gitStatusProvider);
    } catch (e) {
      scaffold.showSnackBar(SnackBar(content: Text(l10n.error(e))));
    }
  }

  void _showNewBranchDialog(String path) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.createNewBranch),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l10n.branchName,
            hintText: l10n.eGFeatureNewFeature,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(context);

              final scaffold = ScaffoldMessenger.of(this.context);
              scaffold.showSnackBar(
                  SnackBar(content: Text(l10n.creatingBranch(name))));

              try {
                final result =
                    await ref.read(gitServiceProvider).createBranch(path, name);
                scaffold.hideCurrentSnackBar();
                if (result.success) {
                  scaffold.showSnackBar(
                      SnackBar(content: Text(l10n.nowOnBranch(name))));
                } else {
                  scaffold.showSnackBar(SnackBar(
                      content: Text(l10n.createFailed(result.stderr))));
                }
                ref.invalidate(gitBranchProvider);
                ref.invalidate(gitBranchListProvider);
                ref.invalidate(branchProvider);
              } catch (e) {
                scaffold.showSnackBar(SnackBar(content: Text(l10n.error(e))));
              }
            },
            child: Text(l10n.create),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String currentDir) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 48, color: Colors.green),
          const SizedBox(height: 16),
          Text(
            l10n.noChangesDetected,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(l10n.initializeRepo),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(l10n.initGitRepo),
                  content: Text(
                    l10n.initializeANewGitRepositoryIn,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(l10n.yes),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(gitServiceProvider).init(currentDir);
                ref.invalidate(gitStatusProvider);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChangesList(
    BuildContext context,
    List<GitFileChange> changes,
    String currentDir,
  ) {
    final staged = changes.where((c) => c.isStaged).toList();
    final unstaged = changes.where((c) => c.hasUnstagedChanges).toList();

    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        if (staged.isNotEmpty) ...[
          _buildSectionHeader(
            'STAGED CHANGES',
            staged.length,
            onAction: () async {
              await ref.read(gitFilesNotifierProvider.notifier).unstageAll();
            },
            actionIcon: Icons.remove,
            actionTooltip: 'Unstage All',
          ),
          ...staged.map(
              (c) => _buildChangeItem(c, currentDir, isStagedSection: true)),
        ],
        if (staged.isNotEmpty && unstaged.isNotEmpty)
          const SizedBox(height: 16),
        if (unstaged.isNotEmpty) ...[
          _buildSectionHeader(
            'CHANGES',
            unstaged.length,
            onAction: () async {
              await ref.read(gitFilesNotifierProvider.notifier).stageAll();
            },
            actionIcon: Icons.add,
            actionTooltip: 'Stage All',
          ),
          ...unstaged.map(
              (c) => _buildChangeItem(c, currentDir, isStagedSection: false)),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(
    String title,
    int count, {
    VoidCallback? onAction,
    IconData? actionIcon,
    String? actionTooltip,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
          const Spacer(),
          if (onAction != null && actionIcon != null)
            IconButton(
              icon: Icon(actionIcon, size: 16, color: AppTheme.textSecondary),
              tooltip: actionTooltip,
              onPressed: onAction,
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              padding: EdgeInsets.zero,
            ),
        ],
      ),
    );
  }

  Widget _buildChangeItem(
    GitFileChange change,
    String currentDir, {
    required bool isStagedSection,
  }) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: _getStatusIcon(change, isStagedSection: isStagedSection),
      title: Text(
        change.path,
        style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
      ),
      subtitle: Text(
        isStagedSection
            ? 'Staged'
            : (change.isUntracked ? 'Untracked' : 'Modified'),
        style: const TextStyle(fontSize: 12, color: AppTheme.textDisabled),
      ),
      onTap: () => showGitDiff(context, currentDir, change.path,
          isStaged: isStagedSection),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isStagedSection)
            IconButton(
              icon: const Icon(
                Icons.undo,
                size: 18,
                color: AppTheme.textSecondary,
              ),
              tooltip: l10n.discardChanges,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(l10n.discardChanges),
                    content: Text(
                        l10n.areYouSureYouWantTo2(change.path)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error),
                        child: Text(l10n.discard),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref
                      .read(gitFilesNotifierProvider.notifier)
                      .discardFileChanges(change.path);
                }
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          IconButton(
            icon: Icon(
              isStagedSection
                  ? Icons.remove_circle_outline
                  : Icons.add_circle_outline,
              size: 20,
              color: isStagedSection ? AppTheme.error : AppTheme.secondary,
            ),
            tooltip: isStagedSection ? 'Unstage' : 'Stage',
            onPressed: () async {
              final notifier = ref.read(gitFilesNotifierProvider.notifier);
              if (isStagedSection) {
                await notifier.unstageFile(change.path);
              } else {
                await notifier.stageFile(change.path);
              }
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Icon _getStatusIcon(GitFileChange change, {bool isStagedSection = false}) {
    if (isStagedSection) {
      return const Icon(Icons.check, color: Colors.blue, size: 12);
    }
    if (change.isUntracked) {
      return const Icon(Icons.adjust, color: Colors.green, size: 12);
    }
    if (change.isModified) {
      return const Icon(Icons.mode_edit, color: Colors.amber, size: 12);
    }
    return const Icon(Icons.circle, color: Colors.grey, size: 12);
  }

  Widget _buildCommitBox(String currentDir) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppTheme.background, // Themed Surface
        border: Border(top: BorderSide(color: AppTheme.surfaceVariant)),
      ),
      child: Column(
        children: [
          TextField(
            controller: _commitController,
            decoration: InputDecoration(
              hintText: l10n.messageCtrlEnterToCommit,
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true,
            ),
            maxLines: 2,
            minLines: 1,
            onSubmitted: (_) => _commit(currentDir),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: _isCommitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check, size: 16),
              label: Text(l10n.commit),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondary, // Blue
                foregroundColor: Colors.black,
              ),
              onPressed: _isCommitting ? null : () => _commit(currentDir),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _commit(String currentDir) async {
    final rawMessage = _commitController.text;
    final scaffold = ScaffoldMessenger.of(context);

    final statusAsync = ref.read(gitStatusProvider);
    final changes = statusAsync.asData?.value ?? [];

    final validationError = GitCommitValidator.validate(
      message: rawMessage,
      changes: changes,
    );

    if (validationError != null) {
      if (rawMessage.trim().isEmpty) {
        scaffold.showSnackBar(
          SnackBar(content: Text(validationError)),
        );
      } else {
        showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l10n.noStagedChanges),
            content: Text(validationError),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return;
    }

    final message = rawMessage.trim();
    setState(() => _isCommitting = true);

    try {
      final result =
          await ref.read(gitServiceProvider).commit(currentDir, message);
      if (result.success) {
        _commitController.clear();
        ref.invalidate(gitStatusProvider);
        ref.invalidate(gitHistoryProvider);
        if (mounted) {
          scaffold.showSnackBar(
            SnackBar(content: Text(l10n.commitSuccessful)),
          );
        }
      } else {
        if (mounted) {
          showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(l10n.commitFailed),
              content: Text(result.stderr.isNotEmpty
                  ? result.stderr
                  : 'Unknown error during commit.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        scaffold.showSnackBar(
          SnackBar(content: Text(l10n.commitError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isCommitting = false);
    }
  }
}

