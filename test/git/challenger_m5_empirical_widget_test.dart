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

  group('Challenger M5 Empirical Widget Tests - GitWidget', () {
    // 1. Branch dropdown menu interaction and branch switching callback
    group('1. Branch Dropdown & Branch Switching', () {
      testWidgets('displays branch dropdown and switches branch on selection',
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
          SSHExecResult(
              exitCode: 0, stdout: 'main\nfeature/experiment\n', stderr: ''),
        );
        mockSSH.setResponse(
          'git branch -r --format',
          SSHExecResult(
              exitCode: 0,
              stdout: 'origin/main\norigin/feature/experiment\n',
              stderr: ''),
        );
        mockSSH.setResponse(
          'git checkout "feature/experiment"',
          SSHExecResult(
              exitCode: 0,
              stdout: "Switched to branch 'feature/experiment'",
              stderr: ''),
        );

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        // Check current branch text is displayed in dropdown trigger
        expect(find.text('main'), findsOneWidget);

        // Tap branch dropdown
        await tester.tap(find.text('main'));
        await tester.pumpAndSettle();

        // Verify dropdown headers and options
        expect(find.text('LOCAL BRANCHES'), findsOneWidget);
        expect(find.text('REMOTE BRANCHES'), findsOneWidget);
        expect(find.text('feature/experiment'), findsOneWidget);
        expect(find.text('origin/feature/experiment'), findsOneWidget);

        // Select 'feature/experiment'
        await tester.tap(find.text('feature/experiment'));
        await tester.pumpAndSettle();

        // Verify SSH checkout command was executed
        expect(
          mockSSH.executedCommands,
          contains(contains('git checkout "feature/experiment"')),
        );
        expect(find.text('Now on feature/experiment'), findsOneWidget);
      });
    });

    // 2. Stage All (+) and Unstage All (-) button taps
    group('2. Stage All and Unstage All Header Actions', () {
      testWidgets('Stage All (+) button stages all changes via git add',
          (tester) async {
        mockSSH.setResponse(
          'rev-parse --is-inside-work-tree',
          SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
        );
        mockSSH.setResponse(
          'status --porcelain',
          SSHExecResult(
            exitCode: 0,
            stdout: ' M lib/main.dart\n?? test/new_test.dart\n',
            stderr: '',
          ),
        );
        mockSSH.setResponse(
          'git add',
          SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
        );

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        final stageAllBtn = find.byTooltip('Stage All');
        expect(stageAllBtn, findsOneWidget);

        await tester.tap(stageAllBtn);
        await tester.pumpAndSettle();

        expect(
          mockSSH.executedCommands,
          contains(contains('git add')),
        );
      });

      testWidgets(
          'Unstage All (-) button unstages all staged changes via git restore --staged .',
          (tester) async {
        mockSSH.setResponse(
          'rev-parse --is-inside-work-tree',
          SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
        );
        mockSSH.setResponse(
          'status --porcelain',
          SSHExecResult(
            exitCode: 0,
            stdout: 'A  staged_one.dart\nM  staged_two.dart\n',
            stderr: '',
          ),
        );
        mockSSH.setResponse(
          'git restore --staged .',
          SSHExecResult(exitCode: 0, stdout: '', stderr: ''),
        );

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        final unstageAllBtn = find.byTooltip('Unstage All');
        expect(unstageAllBtn, findsOneWidget);

        await tester.tap(unstageAllBtn);
        await tester.pumpAndSettle();

        expect(
          mockSSH.executedCommands,
          contains(contains('git restore --staged .')),
        );
      });
    });

    // 3. Commit button validation
    group('3. Commit Button Validation', () {
      testWidgets('attempting commit with empty text shows SnackBar',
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

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        // Commit text field is empty
        final commitBtn = find.widgetWithText(ElevatedButton, 'Commit');
        expect(commitBtn, findsOneWidget);

        await tester.tap(commitBtn);
        await tester.pumpAndSettle();

        // Verify SnackBar with validation error message
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('Please enter a commit message'), findsOneWidget);
      });

      testWidgets(
          'attempting commit with empty staged list shows AlertDialog',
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

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        // Type a non-empty commit message
        await tester.enterText(
            find.byType(TextField), 'Feat: Add new feature');
        await tester.pumpAndSettle();

        final commitBtn = find.widgetWithText(ElevatedButton, 'Commit');
        await tester.tap(commitBtn);
        await tester.pumpAndSettle();

        // Verify AlertDialog titled "No Staged Changes"
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('No Staged Changes'), findsOneWidget);
        expect(
            find.text(
                'There are no staged changes to commit. Please stage changes first.'),
            findsOneWidget);
      });
    });

    // 4. Staged vs unstaged file item diff dialog triggers
    group('4. Diff Dialog Triggers for Staged vs Unstaged Files', () {
      testWidgets(
          'tapping unstaged file item opens GitDiffDialog with unstaged diff command',
          (tester) async {
        mockSSH.setResponse(
          'rev-parse --is-inside-work-tree',
          SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
        );
        mockSSH.setResponse(
          'status --porcelain',
          SSHExecResult(
            exitCode: 0,
            stdout: ' M lib/unstaged.dart\n',
            stderr: '',
          ),
        );
        mockSSH.setResponse(
          'git diff "lib/unstaged.dart"',
          SSHExecResult(
            exitCode: 0,
            stdout:
                '--- a/lib/unstaged.dart\n+++ b/lib/unstaged.dart\n+void main() {}\n',
            stderr: '',
          ),
        );

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        expect(find.text('lib/unstaged.dart'), findsOneWidget);

        await tester.tap(find.text('lib/unstaged.dart'));
        await tester.pumpAndSettle();

        // Verify GitDiffDialog opens
        expect(find.byType(GitDiffDialog), findsOneWidget);
        expect(
            find.text('lib/unstaged.dart'), findsNWidgets(2)); // list item + dialog title
        expect(find.text('+void main() {}'), findsOneWidget);
        expect(
          mockSSH.executedCommands,
          contains(contains('git diff "lib/unstaged.dart"')),
        );
      });

      testWidgets(
          'tapping staged file item (isStaged == true) opens GitDiffDialog with staged diff command',
          (tester) async {
        mockSSH.setResponse(
          'rev-parse --is-inside-work-tree',
          SSHExecResult(exitCode: 0, stdout: 'true\n', stderr: ''),
        );
        mockSSH.setResponse(
          'status --porcelain',
          SSHExecResult(
            exitCode: 0,
            stdout: 'A  lib/staged.dart\n',
            stderr: '',
          ),
        );
        mockSSH.setResponse(
          'git diff --staged "lib/staged.dart"',
          SSHExecResult(
            exitCode: 0,
            stdout:
                '--- /dev/null\n+++ b/lib/staged.dart\n+class StagedWidget {}\n',
            stderr: '',
          ),
        );

        await tester
            .pumpWidget(createWidgetUnderTest(projectPath: '/test/project'));
        await tester.pumpAndSettle();

        expect(find.text('lib/staged.dart'), findsOneWidget);

        await tester.tap(find.text('lib/staged.dart'));
        await tester.pumpAndSettle();

        // Verify GitDiffDialog opens with staged diff
        expect(find.byType(GitDiffDialog), findsOneWidget);
        expect(find.text('lib/staged.dart (Staged)'), findsOneWidget);
        expect(find.text('+class StagedWidget {}'), findsOneWidget);
        expect(
          mockSSH.executedCommands,
          contains(contains('git diff --staged "lib/staged.dart"')),
        );
      });
    });
  });
}
