import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/git/git_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

// MockSSHService for testing GitService directly
class MockSSHService implements SSHService {
  final Map<String, SSHExecResult> _responses = {};
  final List<String> executedCommands = [];
  bool _connected = true;

  void setResponse(String pattern, SSHExecResult result) {
    _responses[pattern] = result;
  }

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect() async {
    _connected = true;
  }

  @override
  Future<SSHExecResult> executeWithDetails(String command) async {
    executedCommands.add(command);
    final sortedPatterns = _responses.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final pattern in sortedPatterns) {
      if (command.contains(pattern)) {
        return _responses[pattern]!;
      }
    }
    return SSHExecResult(
      exitCode: 0,
      stdout: '',
      stderr: '',
    );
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

  group('GitService Methods', () {
    test('isGitRepository returns true for git repos', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );

      final result = await gitService.isGitRepository('/my/project');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git rev-parse'));
    });

    test('isGitRepository returns false for non-git dirs', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(
          exitCode: 128,
          stdout: '',
          stderr: 'fatal: not a git repository',
        ),
      );

      final result = await gitService.isGitRepository('/not/a/repo');

      expect(result, isFalse);
    });

    test('getStatus returns porcelain output', () async {
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: ' M modified.dart\n?? untracked.txt\nA  staged.dart',
          stderr: '',
        ),
      );

      final status = await gitService.getStatus('/my/project');

      expect(status, contains('modified.dart'));
      expect(status, contains('untracked.txt'));
      expect(status, contains('staged.dart'));
    });

    test('stageFile executes git add', () async {
      final result = await gitService.stageFile('/project', 'file.dart');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git add "file.dart"'));
    });

    test('unstageFile executes git restore --staged', () async {
      final result = await gitService.unstageFile('/project', 'file.dart');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git restore --staged "file.dart"'));
    });

    test('stageAll executes git add -A', () async {
      final result = await gitService.stageAll('/project');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git add -A'));
    });

    test('unstageAll executes git restore --staged .', () async {
      final result = await gitService.unstageAll('/project');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git restore --staged .'));
    });

    test('discardFileChanges executes git restore', () async {
      final result = await gitService.discardFileChanges('/project', 'file.dart');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git restore "file.dart"'));
    });

    test('commit escapes message and returns SSHExecResult', () async {
      mockSSH.setResponse(
        'git commit',
        SSHExecResult(exitCode: 0, stdout: '[main abc1234] Fix "bug"', stderr: ''),
      );

      final result = await gitService.commit('/project', 'Fix "bug" in code');

      expect(result.success, isTrue);
      expect(result.stdout, contains('abc1234'));
      final cmd = mockSSH.executedCommands.last;
      expect(cmd, contains('git commit -m'));
      expect(cmd, contains('Fix \\"bug\\" in code'));
    });

    test('push executes git push and auto sets upstream on error', () async {
      mockSSH.setResponse(
        'git push --set-upstream origin "feature-1"',
        SSHExecResult(exitCode: 0, stdout: 'Branch feature-1 set up to track origin/feature-1', stderr: ''),
      );
      mockSSH.setResponse(
        'git push',
        SSHExecResult(
          exitCode: 128,
          stdout: '',
          stderr: 'fatal: The current branch feature-1 has no upstream branch.',
        ),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'feature-1\n', stderr: ''),
      );

      final result = await gitService.push('/project');

      expect(result.success, isTrue);
      expect(mockSSH.executedCommands, contains(contains('git push --set-upstream origin "feature-1"')));
    });

    test('diff returns unstaged diff output', () async {
      mockSSH.setResponse(
        'git diff "file.dart"',
        SSHExecResult(
          exitCode: 0,
          stdout: '--- a/file.dart\n+++ b/file.dart\n+print("hello");\n',
          stderr: '',
        ),
      );

      final diff = await gitService.diff('/project', 'file.dart');

      expect(diff, contains('+print("hello");'));
    });

    test('diffStaged executes git diff --staged', () async {
      mockSSH.setResponse(
        'git diff --staged "file.dart"',
        SSHExecResult(
          exitCode: 0,
          stdout: '--- a/file.dart\n+++ b/file.dart\n+print("staged");\n',
          stderr: '',
        ),
      );

      final diff = await gitService.diffStaged('/project', 'file.dart');

      expect(diff, contains('+print("staged");'));
      expect(mockSSH.executedCommands.last, contains('git diff --staged "file.dart"'));
    });

    test('init executes git init', () async {
      final result = await gitService.init('/new/project');

      expect(result, isTrue);
      expect(mockSSH.executedCommands.last, contains('git init'));
    });
  });

  group('GitFileChange Porcelain Parsing', () {
    test('isStaged detects staged files', () {
      final change = GitFileChange(
        path: 'file.dart',
        stagedStatus: 'A',
        unstagedStatus: ' ',
      );

      expect(change.isStaged, isTrue);
      expect(change.hasUnstagedChanges, isFalse);
      expect(change.isModified, isFalse);
      expect(change.isUntracked, isFalse);
    });

    test('isModified detects modified files', () {
      final change = GitFileChange(
        path: 'file.dart',
        stagedStatus: ' ',
        unstagedStatus: 'M',
      );

      expect(change.isStaged, isFalse);
      expect(change.hasUnstagedChanges, isTrue);
      expect(change.isModified, isTrue);
    });

    test('dual-state file (MM) has both staged and unstaged flags', () {
      final change = GitFileChange(
        path: 'file.dart',
        stagedStatus: 'M',
        unstagedStatus: 'M',
      );

      expect(change.isStaged, isTrue);
      expect(change.hasUnstagedChanges, isTrue);
      expect(change.isModified, isTrue);
    });

    test('isUntracked detects untracked files', () {
      final change = GitFileChange(
        path: 'new_file.dart',
        stagedStatus: '?',
        unstagedStatus: '?',
      );

      expect(change.isUntracked, isTrue);
      expect(change.hasUnstagedChanges, isTrue);
      expect(change.isStaged, isFalse);
    });

    test('isRenamed detects renamed files', () {
      final change = GitFileChange(
        path: 'new_name.dart',
        oldPath: 'old_name.dart',
        stagedStatus: 'R',
        unstagedStatus: ' ',
      );

      expect(change.isRenamed, isTrue);
      expect(change.isStaged, isTrue);
      expect(change.path, 'new_name.dart');
      expect(change.oldPath, 'old_name.dart');
    });

    test('parseGitStatus parses quoted renames and quoted paths correctly', () {
      const output = 'R  "old path/file.dart" -> "new path/file.dart"\n'
          ' M "single/quoted path.dart"\n'
          'R  old.dart -> new.dart';
      final changes = parseGitStatus(output);
      expect(changes.length, 3);

      expect(changes[0].isRenamed, isTrue);
      expect(changes[0].oldPath, 'old path/file.dart');
      expect(changes[0].path, 'new path/file.dart');

      expect(changes[1].path, 'single/quoted path.dart');

      expect(changes[2].isRenamed, isTrue);
      expect(changes[2].oldPath, 'old.dart');
      expect(changes[2].path, 'new.dart');
    });
  });

  group('Branch Operations', () {
    test('listBranches returns list of local branch names', () async {
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(
          exitCode: 0,
          stdout: 'main\nfeature/login\nbugfix/issue-123\n',
          stderr: '',
        ),
      );

      final branches = await gitService.listBranches('/project');

      expect(branches.length, 3);
      expect(branches, contains('main'));
      expect(branches, contains('feature/login'));
    });

    test('listRemoteBranches returns list of remote branch names', () async {
      mockSSH.setResponse(
        'git branch -r --format',
        SSHExecResult(
          exitCode: 0,
          stdout: 'origin/main\norigin/feature/api\n',
          stderr: '',
        ),
      );

      final remoteBranches = await gitService.listRemoteBranches('/project');

      expect(remoteBranches.length, 2);
      expect(remoteBranches, contains('origin/main'));
      expect(remoteBranches, contains('origin/feature/api'));
    });

    test('checkout executes git checkout command', () async {
      mockSSH.setResponse(
        'git checkout "feature/login"',
        SSHExecResult(exitCode: 0, stdout: "Switched to branch 'feature/login'", stderr: ''),
      );

      final result = await gitService.checkout('/project', 'feature/login');

      expect(result.success, isTrue);
      expect(mockSSH.executedCommands.last, contains('git checkout "feature/login"'));
    });

    test('createBranch executes git checkout -b command', () async {
      mockSSH.setResponse(
        'git checkout -b "new-feature"',
        SSHExecResult(exitCode: 0, stdout: "Switched to a new branch 'new-feature'", stderr: ''),
      );

      final result = await gitService.createBranch('/project', 'new-feature');

      expect(result.success, isTrue);
      expect(mockSSH.executedCommands.last, contains('git checkout -b "new-feature"'));
    });

    test('deleteBranch executes git branch -d command', () async {
      mockSSH.setResponse(
        'git branch -d "old-feature"',
        SSHExecResult(exitCode: 0, stdout: "Deleted branch old-feature.", stderr: ''),
      );

      final result = await gitService.deleteBranch('/project', 'old-feature');

      expect(result.success, isTrue);
      expect(mockSSH.executedCommands.last, contains('git branch -d "old-feature"'));
    });
  });

  group('GitService.diff with isStaged parameter', () {
    test('diff with isStaged = false runs git diff', () async {
      mockSSH.setResponse(
        'git diff "file.dart"',
        SSHExecResult(exitCode: 0, stdout: '-old\n+new\n', stderr: ''),
      );

      final result = await gitService.diff('/project', 'file.dart', isStaged: false);

      expect(result, contains('+new'));
      expect(mockSSH.executedCommands.last, contains('git diff "file.dart"'));
    });

    test('diff with isStaged = true runs git diff --staged', () async {
      mockSSH.setResponse(
        'git diff --staged "file.dart"',
        SSHExecResult(exitCode: 0, stdout: '-staged_old\n+staged_new\n', stderr: ''),
      );

      final result = await gitService.diff('/project', 'file.dart', isStaged: true);

      expect(result, contains('+staged_new'));
      expect(mockSSH.executedCommands.last, contains('git diff --staged "file.dart"'));
    });
  });

  group('GitCommitValidator', () {
    test('validate returns error when commit message is empty or whitespace', () {
      final changes = [
        GitFileChange(path: 'f1.dart', stagedStatus: 'A', unstagedStatus: ' '),
      ];

      expect(
        GitCommitValidator.validate(message: '', changes: changes),
        equals('Please enter a commit message'),
      );
      expect(
        GitCommitValidator.validate(message: '   \n ', changes: changes),
        equals('Please enter a commit message'),
      );
    });

    test('validate returns error when no files are staged', () {
      final changes = [
        GitFileChange(path: 'f1.dart', stagedStatus: ' ', unstagedStatus: 'M'),
      ];

      expect(
        GitCommitValidator.validate(message: 'Valid commit', changes: changes),
        contains('no staged changes to commit'),
      );
    });

    test('validate returns null when message is non-empty and at least 1 file is staged', () {
      final changes = [
        GitFileChange(path: 'f1.dart', stagedStatus: 'M', unstagedStatus: ' '),
      ];

      expect(
        GitCommitValidator.validate(message: 'Valid commit message', changes: changes),
        isNull,
      );
    });
  });

  group('GitFilesNotifier', () {
    test('stageAll and unstageAll execute commands and refresh notifier', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(exitCode: 0, stdout: ' M file.dart\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git add',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );
      mockSSH.setResponse(
        'git restore --staged',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );

      final container = ProviderContainer(
        overrides: [
          projectPathProvider
              .overrideWith(() => MockProjectPathNotifier('/test/repo')),
          gitServiceProvider.overrideWithValue(gitService),
        ],
      );
      addTearDown(container.dispose);

      await container.read(gitFilesNotifierProvider.future);
      final notifier = container.read(gitFilesNotifierProvider.notifier);

      final stageOk = await notifier.stageAll();
      expect(stageOk, isTrue);

      final unstageOk = await notifier.unstageAll();
      expect(unstageOk, isTrue);

      final stageFileOk = await notifier.stageFile('file.dart');
      expect(stageFileOk, isTrue);

      final unstageFileOk = await notifier.unstageFile('file.dart');
      expect(unstageFileOk, isTrue);
    });
  });
}
