import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/git/git_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

class MockSSHService implements SSHService {
  final Map<String, SSHExecResult> _responses = {};
  final List<String> executedCommands = [];
  bool _connected = true;

  void setResponse(String pattern, SSHExecResult result) {
    _responses[pattern] = result;
  }

  void clearCommands() {
    executedCommands.clear();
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

void main() {
  late MockSSHService mockSSH;
  late GitService gitService;

  setUp(() {
    mockSSH = MockSSHService();
    gitService = GitService(mockSSH);
  });

  group('Focus 1: diffStaged vs diff command generation', () {
    test('diff with isStaged: false generates git diff command without --staged', () async {
      mockSSH.setResponse(
        'git diff "lib/main.dart"',
        SSHExecResult(exitCode: 0, stdout: '--- a/lib/main.dart\n+++ b/lib/main.dart\n', stderr: ''),
      );

      final result = await gitService.diff('/my/project', 'lib/main.dart', isStaged: false);

      expect(result, contains('--- a/lib/main.dart'));
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git diff "lib/main.dart"'));
    });

    test('diff with isStaged: true generates git diff --staged command', () async {
      mockSSH.setResponse(
        'git diff --staged "lib/main.dart"',
        SSHExecResult(exitCode: 0, stdout: '--- a/lib/main.dart (staged)\n', stderr: ''),
      );

      final result = await gitService.diff('/my/project', 'lib/main.dart', isStaged: true);

      expect(result, contains('staged'));
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git diff --staged "lib/main.dart"'));
    });

    test('diffStaged helper method delegates to diff with isStaged: true', () async {
      mockSSH.setResponse(
        'git diff --staged "lib/src/feature.dart"',
        SSHExecResult(exitCode: 0, stdout: '+staged_change', stderr: ''),
      );

      final result = await gitService.diffStaged('/my/project', 'lib/src/feature.dart');

      expect(result, equals('+staged_change'));
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git diff --staged "lib/src/feature.dart"'));
    });

    test('diff handles complex paths with spaces and subdirectories', () async {
      mockSSH.setResponse(
        'git diff "path with spaces/my file.dart"',
        SSHExecResult(exitCode: 0, stdout: 'diff output', stderr: ''),
      );
      mockSSH.setResponse(
        'git diff --staged "path with spaces/my file.dart"',
        SSHExecResult(exitCode: 0, stdout: 'staged diff output', stderr: ''),
      );

      final unstaged = await gitService.diff('/app', 'path with spaces/my file.dart');
      expect(unstaged, equals('diff output'));
      expect(mockSSH.executedCommands.last, equals('cd "/app" && git diff "path with spaces/my file.dart"'));

      final staged = await gitService.diffStaged('/app', 'path with spaces/my file.dart');
      expect(staged, equals('staged diff output'));
      expect(mockSSH.executedCommands.last, equals('cd "/app" && git diff --staged "path with spaces/my file.dart"'));
    });
  });

  group('Focus 2: Porcelain output parsing with complex paths', () {
    test('parses simple modified, added, deleted, untracked statuses', () {
      const output = ' M lib/modified.dart\n'
          'A  lib/staged_add.dart\n'
          ' D lib/deleted.dart\n'
          '?? lib/untracked.txt\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(4));

      expect(changes[0].path, equals('lib/modified.dart'));
      expect(changes[0].isStaged, isFalse);
      expect(changes[0].hasUnstagedChanges, isTrue);
      expect(changes[0].isModified, isTrue);

      expect(changes[1].path, equals('lib/staged_add.dart'));
      expect(changes[1].isStaged, isTrue);
      expect(changes[1].hasUnstagedChanges, isFalse);

      expect(changes[2].path, equals('lib/deleted.dart'));
      expect(changes[2].isStaged, isFalse);
      expect(changes[2].hasUnstagedChanges, isTrue);

      expect(changes[3].path, equals('lib/untracked.txt'));
      expect(changes[3].isUntracked, isTrue);
      expect(changes[3].isStaged, isFalse);
      expect(changes[3].hasUnstagedChanges, isTrue);
    });

    test('parses quoted file paths with spaces', () {
      const output = ' M "lib/src/my file with spaces.dart"\n'
          'A  "assets/images/my banner.png"\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(2));

      expect(changes[0].path, equals('lib/src/my file with spaces.dart'));
      expect(changes[0].stagedStatus, equals(' '));
      expect(changes[0].unstagedStatus, equals('M'));

      expect(changes[1].path, equals('assets/images/my banner.png'));
      expect(changes[1].stagedStatus, equals('A'));
      expect(changes[1].unstagedStatus, equals(' '));
    });

    test('parses unquoted file renames (old -> new)', () {
      const output = 'R  lib/old_name.dart -> lib/new_name.dart\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(1));

      final change = changes[0];
      expect(change.isRenamed, isTrue);
      expect(change.isStaged, isTrue);
      expect(change.path, equals('lib/new_name.dart'));
      expect(change.oldPath, equals('lib/old_name.dart'));
    });

    test('parses quoted file renames ("old path" -> "new path")', () {
      const output = 'R  "lib/old path/file.dart" -> "lib/new path/file.dart"\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(1));

      final change = changes[0];
      expect(change.isRenamed, isTrue);
      expect(change.path, equals('lib/new path/file.dart'));
      expect(change.oldPath, equals('lib/old path/file.dart'));
    });

    test('parses dual-state files (MM, AM, RM, AD, MD)', () {
      const output = 'MM lib/both_modified.dart\n'
          'AM lib/added_and_modified.dart\n'
          'RM old.dart -> new.dart\n'
          'AD lib/added_then_deleted.dart\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(4));

      // MM
      expect(changes[0].path, equals('lib/both_modified.dart'));
      expect(changes[0].stagedStatus, equals('M'));
      expect(changes[0].unstagedStatus, equals('M'));
      expect(changes[0].isStaged, isTrue);
      expect(changes[0].hasUnstagedChanges, isTrue);

      // AM
      expect(changes[1].path, equals('lib/added_and_modified.dart'));
      expect(changes[1].stagedStatus, equals('A'));
      expect(changes[1].unstagedStatus, equals('M'));
      expect(changes[1].isStaged, isTrue);
      expect(changes[1].hasUnstagedChanges, isTrue);

      // RM
      expect(changes[2].path, equals('new.dart'));
      expect(changes[2].oldPath, equals('old.dart'));
      expect(changes[2].stagedStatus, equals('R'));
      expect(changes[2].unstagedStatus, equals('M'));
      expect(changes[2].isStaged, isTrue);
      expect(changes[2].hasUnstagedChanges, isTrue);
      expect(changes[2].isRenamed, isTrue);

      // AD
      expect(changes[3].path, equals('lib/added_then_deleted.dart'));
      expect(changes[3].stagedStatus, equals('A'));
      expect(changes[3].unstagedStatus, equals('D'));
      expect(changes[3].isStaged, isTrue);
      expect(changes[3].hasUnstagedChanges, isTrue);
    });

    test('parses unmerged / conflict status lines (UU, AA, DD)', () {
      const output = 'UU lib/conflict.dart\n'
          'AA lib/both_added.dart\n'
          'DD lib/both_deleted.dart\n';

      final changes = parseGitStatus(output);
      expect(changes.length, equals(3));

      expect(changes[0].stagedStatus, equals('U'));
      expect(changes[0].unstagedStatus, equals('U'));
      expect(changes[0].isStaged, isTrue);
      expect(changes[0].hasUnstagedChanges, isTrue);

      expect(changes[1].stagedStatus, equals('A'));
      expect(changes[1].unstagedStatus, equals('A'));

      expect(changes[2].stagedStatus, equals('D'));
      expect(changes[2].unstagedStatus, equals('D'));
    });
  });

  group('Focus 3: Bulk staging, unstaging, and file discarding', () {
    test('stageAll executes git add -A', () async {
      final success = await gitService.stageAll('/my/project');

      expect(success, isTrue);
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git add -A'));
    });

    test('unstageAll executes git restore --staged .', () async {
      final success = await gitService.unstageAll('/my/project');

      expect(success, isTrue);
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git restore --staged .'));
    });

    test('discardFileChanges executes git restore on success', () async {
      mockSSH.setResponse(
        'git restore "lib/file.dart"',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );

      final success = await gitService.discardFileChanges('/my/project', 'lib/file.dart');

      expect(success, isTrue);
      expect(mockSSH.executedCommands.last, equals('cd "/my/project" && git restore "lib/file.dart"'));
    });

    test('discardFileChanges executes fallback command when git restore fails', () async {
      mockSSH.setResponse(
        'git restore "lib/file.dart"',
        SSHExecResult(exitCode: 1, stdout: '', stderr: 'error: unknown option `restore`'),
      );
      mockSSH.setResponse(
        'git checkout -- "lib/file.dart"',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );

      final success = await gitService.discardFileChanges('/my/project', 'lib/file.dart');

      expect(success, isTrue);
      expect(mockSSH.executedCommands.length, equals(2));
      expect(mockSSH.executedCommands[0], equals('cd "/my/project" && git restore "lib/file.dart"'));
      expect(mockSSH.executedCommands[1], equals('cd "/my/project" && (git checkout -- "lib/file.dart" || rm -rf "lib/file.dart")'));
    });

    test('GitFilesNotifier notifier integration executes operations and updates state', () async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(exitCode: 0, stdout: ' M lib/main.dart\n', stderr: ''),
      );

      final container = ProviderContainer(
        overrides: [
          gitServiceProvider.overrideWithValue(gitService),
        ],
      );
      addTearDown(container.dispose);

      container.read(projectPathProvider.notifier).set('/test/repo');

      final initialList = await container.read(gitFilesNotifierProvider.future);
      expect(initialList.length, equals(1));
      expect(initialList[0].path, equals('lib/main.dart'));

      final notifier = container.read(gitFilesNotifierProvider.notifier);

      final stageAllSuccess = await notifier.stageAll();
      expect(stageAllSuccess, isTrue);
      expect(mockSSH.executedCommands, contains('cd "/test/repo" && git add -A'));

      final unstageAllSuccess = await notifier.unstageAll();
      expect(unstageAllSuccess, isTrue);
      expect(mockSSH.executedCommands, contains('cd "/test/repo" && git restore --staged .'));

      final stageFileSuccess = await notifier.stageFile('lib/main.dart');
      expect(stageFileSuccess, isTrue);
      expect(mockSSH.executedCommands, contains('cd "/test/repo" && git add "lib/main.dart"'));

      final unstageFileSuccess = await notifier.unstageFile('lib/main.dart');
      expect(unstageFileSuccess, isTrue);
      expect(mockSSH.executedCommands, contains('cd "/test/repo" && git restore --staged "lib/main.dart"'));

      final discardSuccess = await notifier.discardFileChanges('lib/main.dart');
      expect(discardSuccess, isTrue);
      expect(mockSSH.executedCommands, contains('cd "/test/repo" && git restore "lib/main.dart"'));
    });
  });

  group('Focus 4: Commit validation logic', () {
    test('validates empty commit message', () {
      final changes = [
        GitFileChange(path: 'lib/main.dart', stagedStatus: 'M', unstagedStatus: ' '),
      ];

      final error = GitCommitValidator.validate(message: '', changes: changes);
      expect(error, equals('Please enter a commit message'));
    });

    test('validates whitespace-only commit message', () {
      final changes = [
        GitFileChange(path: 'lib/main.dart', stagedStatus: 'A', unstagedStatus: ' '),
      ];

      final error = GitCommitValidator.validate(
        message: '   \n\t  ',
        changes: changes,
      );
      expect(error, equals('Please enter a commit message'));
    });

    test('validates 0 staged files with empty changes list', () {
      final error = GitCommitValidator.validate(
        message: 'Initial commit',
        changes: [],
      );
      expect(error, contains('no staged changes to commit'));
    });

    test('validates 0 staged files when changes list contains only unstaged files', () {
      final changes = [
        GitFileChange(path: 'lib/modified.dart', stagedStatus: ' ', unstagedStatus: 'M'),
        GitFileChange(path: 'lib/untracked.txt', stagedStatus: '?', unstagedStatus: '?'),
      ];

      final error = GitCommitValidator.validate(
        message: 'Fix issue',
        changes: changes,
      );
      expect(error, contains('no staged changes to commit'));
    });

    test('returns null when commit message is valid and at least 1 file is staged', () {
      final changes = [
        GitFileChange(path: 'lib/untracked.txt', stagedStatus: '?', unstagedStatus: '?'),
        GitFileChange(path: 'lib/staged.dart', stagedStatus: 'M', unstagedStatus: ' '),
      ];

      final result = GitCommitValidator.validate(
        message: 'feat: add git integration',
        changes: changes,
      );
      expect(result, isNull);
    });

    test('returns null for dual-state staged files (MM, AM)', () {
      final changes = [
        GitFileChange(path: 'lib/both.dart', stagedStatus: 'M', unstagedStatus: 'M'),
      ];

      final result = GitCommitValidator.validate(
        message: 'feat: partial changes',
        changes: changes,
      );
      expect(result, isNull);
    });
  });
}
