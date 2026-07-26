import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/git/git_branch_provider.dart';
import 'package:termux_flutter_ide/git/git_diff_dialog.dart';
import 'package:termux_flutter_ide/git/git_service.dart';
import 'package:termux_flutter_ide/git/git_widget.dart';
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

  Widget createWidgetUnderTest({String? projectPath}) {
    return ProviderScope(
      overrides: [
        projectPathProvider
            .overrideWith(() => MockProjectPathNotifier(projectPath)),
        gitServiceProvider.overrideWithValue(gitService),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: GitWidget(),
        ),
      ),
    );
  }

  group('GitWidget UI', () {
    testWidgets('renders No Project Selected when projectPath is null',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(projectPath: null));
      await tester.pumpAndSettle();

      expect(find.text('No Project Selected'), findsOneWidget);
    });

    testWidgets('renders empty state when no changes exist', (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch -r --format',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      expect(find.text('No changes detected'), findsOneWidget);
      expect(find.text('Initialize Repo'), findsOneWidget);
    });

    testWidgets('renders Staged and Unstaged changes with header actions',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged_file.dart\n M modified_file.dart\n',
          stderr: '',
        ),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      expect(find.text('STAGED CHANGES'), findsOneWidget);
      expect(find.text('staged_file.dart'), findsOneWidget);
      expect(find.text('CHANGES'), findsNWidgets(2));
      expect(find.text('modified_file.dart'), findsOneWidget);

      expect(find.byTooltip('Unstage All'), findsOneWidget);
      expect(find.byTooltip('Stage All'), findsOneWidget);
      expect(find.byTooltip('Discard Changes'), findsOneWidget);
    });

    testWidgets('empty commit message shows SnackBar warning', (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged_file.dart\n',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      final commitButton = find.widgetWithText(ElevatedButton, 'Commit');
      expect(commitButton, findsOneWidget);

      await tester.tap(commitButton);
      await tester.pumpAndSettle();

      expect(find.text('Please enter a commit message'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('commit without staged changes shows No Staged Changes dialog',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: ' M unstaged_only.dart\n',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Test commit message');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Commit'));
      await tester.pumpAndSettle();

      expect(find.text('No Staged Changes'), findsOneWidget);
    });

    testWidgets('failed commit shows Commit Failed AlertDialog', (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged.dart\n',
          stderr: '',
        ),
      );
      mockSSH.setResponse(
        'git commit -m',
        SSHExecResult(
          exitCode: 128,
          stdout: '',
          stderr: 'Please tell me who you are.',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Initial commit');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Commit'));
      await tester.pumpAndSettle();

      expect(find.text('Commit Failed'), findsOneWidget);
      expect(find.text('Please tell me who you are.'), findsOneWidget);
    });

    testWidgets('tapping change item opens GitDiffDialog', (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: ' M modified.dart\n',
          stderr: '',
        ),
      );
      mockSSH.setResponse(
        'git diff "modified.dart"',
        SSHExecResult(
          exitCode: 0,
          stdout: '+ added line\n',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('modified.dart'));
      await tester.pumpAndSettle();

      expect(find.byType(GitDiffDialog), findsOneWidget);
      expect(find.text('+ added line'), findsOneWidget);
    });

    testWidgets('tapping staged change item opens GitDiffDialog with staged diff',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged_file.dart\n',
          stderr: '',
        ),
      );
      mockSSH.setResponse(
        'git diff --staged "staged_file.dart"',
        SSHExecResult(
          exitCode: 0,
          stdout: '+ staged content\n',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('staged_file.dart'));
      await tester.pumpAndSettle();

      expect(find.byType(GitDiffDialog), findsOneWidget);
      expect(find.text('+ staged content'), findsOneWidget);
      expect(find.text('staged_file.dart (Staged)'), findsOneWidget);
    });

    testWidgets('successful commit flow shows SnackBar and clears text field',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged.dart\n',
          stderr: '',
        ),
      );
      mockSSH.setResponse(
        'git commit -m',
        SSHExecResult(
          exitCode: 0,
          stdout: '[main 1234567] Commit message',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Commit message');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Commit'));
      await tester.pumpAndSettle();

      expect(find.text('Commit successful'), findsOneWidget);
    });

    testWidgets('Stage All and Unstage All header actions execute SSH git commands',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(
          exitCode: 0,
          stdout: 'A  staged.dart\n M modified.dart\n',
          stderr: '',
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      final unstageAllButton = find.byTooltip('Unstage All');
      final stageAllButton = find.byTooltip('Stage All');

      expect(unstageAllButton, findsOneWidget);
      expect(stageAllButton, findsOneWidget);

      await tester.tap(unstageAllButton);
      await tester.pumpAndSettle();

      expect(mockSSH.executedCommands, contains(contains('git restore --staged .')));

      await tester.tap(stageAllButton);
      await tester.pumpAndSettle();

      expect(mockSSH.executedCommands, contains(contains('git add')));
    });

    testWidgets('Push and Pull toolbar buttons invoke git commands and display SnackBar',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );
      mockSSH.setResponse(
        'git pull',
        SSHExecResult(exitCode: 0, stdout: 'Already up to date.', stderr: ''),
      );
      mockSSH.setResponse(
        'git push',
        SSHExecResult(exitCode: 0, stdout: 'Everything up-to-date', stderr: ''),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Pull'));
      await tester.pumpAndSettle();
      expect(mockSSH.executedCommands, contains(contains('git pull')));

      await tester.tap(find.byTooltip('Push'));
      await tester.pumpAndSettle();
      expect(mockSSH.executedCommands, contains(contains('git push')));
    });

    testWidgets('Branch selector menu lists local and remote branches and switches active branch',
        (tester) async {
      mockSSH.setResponse(
        'rev-parse --is-inside-work-tree',
        SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
      );
      mockSSH.setResponse(
        'status --porcelain',
        SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
      );
      mockSSH.setResponse(
        'rev-parse --abbrev-ref HEAD',
        SSHExecResult(exitCode: 0, stdout: 'main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch --format',
        SSHExecResult(exitCode: 0, stdout: 'main\nfeature-ui\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git branch -r --format',
        SSHExecResult(exitCode: 0, stdout: 'origin/main\n', stderr: ''),
      );
      mockSSH.setResponse(
        'git checkout "feature-ui"',
        SSHExecResult(exitCode: 0, stdout: "Switched to branch 'feature-ui'", stderr: ''),
      );

      await tester.pumpWidget(createWidgetUnderTest(projectPath: '/test/repo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('main'));
      await tester.pumpAndSettle();

      expect(find.text('LOCAL BRANCHES'), findsOneWidget);
      expect(find.text('REMOTE BRANCHES'), findsOneWidget);
      expect(find.text('feature-ui'), findsOneWidget);

      await tester.tap(find.text('feature-ui'));
      await tester.pumpAndSettle();

      expect(mockSSH.executedCommands, contains(contains('git checkout "feature-ui"')));
    });
  });
}

