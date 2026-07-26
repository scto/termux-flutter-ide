import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers.dart';
import 'git_service.dart';

/// Represents a Git branch
class GitBranch {
  final String name;
  final bool isActive;
  final bool isRemote;

  const GitBranch({
    required this.name,
    this.isActive = false,
    this.isRemote = false,
  });
}

/// State for branch management
class BranchState {
  final List<GitBranch> localBranches;
  final List<GitBranch> remoteBranches;
  final String? currentBranch;
  final bool isLoading;
  final String? error;

  const BranchState({
    this.localBranches = const [],
    this.remoteBranches = const [],
    this.currentBranch,
    this.isLoading = false,
    this.error,
  });

  BranchState copyWith({
    List<GitBranch>? localBranches,
    List<GitBranch>? remoteBranches,
    String? currentBranch,
    bool? isLoading,
    String? error,
  }) {
    return BranchState(
      localBranches: localBranches ?? this.localBranches,
      remoteBranches: remoteBranches ?? this.remoteBranches,
      currentBranch: currentBranch ?? this.currentBranch,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  List<GitBranch> get allBranches => [...localBranches, ...remoteBranches];
}

/// Notifier for branch state management
class BranchNotifier extends AsyncNotifier<BranchState> {
  @override
  Future<BranchState> build() async {
    final projectPath = ref.watch(projectPathProvider);
    if (projectPath == null) {
      return const BranchState(error: 'No project open');
    }

    try {
      final gitService = ref.watch(gitServiceProvider);

      final isRepo = await gitService.isGitRepository(projectPath);
      if (!isRepo) {
        return const BranchState(error: 'Not a Git repository');
      }

      final currentBranch = await gitService.getCurrentBranch(projectPath);

      final localBranchNames = await gitService.listBranches(projectPath);
      final localBranches = localBranchNames.map((name) {
        return GitBranch(
          name: name,
          isActive: name == currentBranch,
          isRemote: false,
        );
      }).toList();

      final remoteBranchNames =
          await gitService.listRemoteBranches(projectPath);
      final remoteBranches = remoteBranchNames.map((name) {
        return GitBranch(
          name: name,
          isActive: false,
          isRemote: true,
        );
      }).toList();

      return BranchState(
        localBranches: localBranches,
        remoteBranches: remoteBranches,
        currentBranch: currentBranch,
        isLoading: false,
      );
    } catch (e) {
      return BranchState(error: e.toString());
    }
  }

  /// Load branches for the current project
  Future<void> loadBranches() async {
    ref.invalidateSelf();
  }

  /// Checkout to a branch
  Future<bool> checkout(String branchName) async {
    final projectPath = ref.read(projectPathProvider);
    if (projectPath == null) return false;

    final gitService = ref.read(gitServiceProvider);
    final result = await gitService.checkout(projectPath, branchName);

    if (result.success) {
      ref.invalidateSelf();
      return true;
    }
    return false;
  }

  /// Create a new branch and checkout
  Future<bool> createBranch(String branchName) async {
    final projectPath = ref.read(projectPathProvider);
    if (projectPath == null) return false;

    final gitService = ref.read(gitServiceProvider);
    final result = await gitService.createBranch(projectPath, branchName);

    if (result.success) {
      ref.invalidateSelf();
      return true;
    }
    return false;
  }

  /// Delete a branch
  Future<bool> deleteBranch(String branchName, {bool force = false}) async {
    final projectPath = ref.read(projectPathProvider);
    if (projectPath == null) return false;

    final gitService = ref.read(gitServiceProvider);
    final result =
        await gitService.deleteBranch(projectPath, branchName, force: force);

    if (result.success) {
      ref.invalidateSelf();
      return true;
    }
    return false;
  }
}

/// Provider for branch management
final branchProvider = AsyncNotifierProvider<BranchNotifier, BranchState>(
  BranchNotifier.new,
);
