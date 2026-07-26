import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/git/git_branch_provider.dart';
import 'package:termux_flutter_ide/git/git_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

class MockSSHService implements SSHService {
  final Map<String, SSHExecResult> responses = {};
  final List<String> executedCommands = [];

  void setResponse(String pattern, SSHExecResult result) {
    responses[pattern] = result;
  }

  @override
  bool get isConnected => true;

  @override
  Future<void> connect() async {}

  @override
  Future<SSHExecResult> executeWithDetails(String command) async {
    executedCommands.add(command);
    final sortedPatterns = responses.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final pattern in sortedPatterns) {
      if (command.contains(pattern)) {
        return responses[pattern]!;
      }
    }
    return SSHExecResult(exitCode: 0, stdout: '', stderr: '');
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockProjectPathNotifier extends ProjectPathNotifier {
  final String? initialPath;
  MockProjectPathNotifier([this.initialPath]);

  @override
  String? build() => initialPath;
}

void main() {
  late MockSSHService mockSSH;
  late GitService gitService;

  setUp(() {
    mockSSH = MockSSHService();
    gitService = GitService(mockSSH);
  });

  group('GitBranch & BranchState', () {
    test('GitBranch holds correct properties', () {
      const b1 = GitBranch(name: 'main', isActive: true, isRemote: false);
      const b2 = GitBranch(name: 'origin/main', isActive: false, isRemote: true);

      expect(b1.name, 'main');
      expect(b1.isActive, isTrue);
      expect(b1.isRemote, isFalse);

      expect(b2.name, 'origin/main');
      expect(b2.isRemote, isTrue);
    });

    test('BranchState allBranches combines local and remote branches', () {
      const b1 = GitBranch(name: 'main');
      const b2 = GitBranch(name: 'origin/main', isRemote: true);
      const state = BranchState(
        localBranches: [b1],
        remoteBranches: [b2],
        currentBranch: 'main',
      );

      expect(state.allBranches.length, 2);
      expect(state.allBranches, contains(b1));
      expect(state.allBranches, contains(b2));
    });
  });

  group('BranchNotifier', () {
    test('build loads local and remote branches for projectPath', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(exitCode: 0, stdout: 'main\nfeature-a\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch -r --format',
        SSHExecResult(exitCode: 0, stdout: 'origin/main\norigin/feature-a\n', stderr: ''),
      );

      final container = ProviderContainer(
        overrides: [
          projectPathProvider
              .overrideWith(() => MockProjectPathNotifier('/test/project')),
          gitServiceProvider.overrideWithValue(gitService),
        ],
      );
      addTearDown(container.dispose);

      final branchState = await container.read(branchProvider.future);

      expect(branchState.currentBranch, 'main');
      expect(branchState.localBranches.map((b) => b.name), containsAll(['main', 'feature-a']));
      expect(branchState.remoteBranches.map((b) => b.name), containsAll(['origin/main', 'origin/feature-a']));
    });

    test('checkout switches branch and refreshes state', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(exitCode: 0, stdout: 'main\ndevelop\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git checkout "develop"',
        SSHExecResult(exitCode: 0, stdout: "Switched to branch 'develop'", stderr: ''),
      );

      final container = ProviderContainer(
        overrides: [
          projectPathProvider
              .overrideWith(() => MockProjectPathNotifier('/test/project')),
          gitServiceProvider.overrideWithValue(gitService),
        ],
      );
      addTearDown(container.dispose);

      await container.read(branchProvider.future);
      final notifier = container.read(branchProvider.notifier);

      final success = await notifier.checkout('develop');
      expect(success, isTrue);
      expect(mockSSH.executedCommands, contains(contains('git checkout "develop"')));
    });
  });
}
