import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/git/git_widget.dart';
import 'package:termux_flutter_ide/git/git_service.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';

// Mock SSHService
class MockSSHService implements SSHService {
  @override
  bool get isConnected => true;

  @override
  Future<void> connect() async {}

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Mock GitService
class MockGitService extends GitService {
  MockGitService() : super(MockSSHService());

  @override
  Future<bool> isGitRepository(String path) async => true;

  @override
  Future<SSHExecResult> pull(String path) async {
    return SSHExecResult(
        exitCode: 0, stdout: 'Already up to date.', stderr: '');
  }

  @override
  Future<SSHExecResult> push(String path) async {
    return SSHExecResult(exitCode: 0, stdout: '', stderr: 'All checked out');
  }

  @override
  Future<String> getCurrentBranch(String path) async => 'main';

  @override
  Future<List<String>> listBranches(String path) async => ['main', 'dev'];

  @override
  Future<List<String>> listRemoteBranches(String path) async => ['origin/main'];

  @override
  Future<String> getStatus(String path) async => '';
}

// Mock ProjectPathNotifier
class MockProjectPathNotifier extends ProjectPathNotifier {
  @override
  String? build() => '/mock/project';
}

class MockGitFilesNotifier extends GitFilesNotifier {
  final List<GitFileChange> initialChanges;
  MockGitFilesNotifier([this.initialChanges = const []]);

  @override
  Future<List<GitFileChange>> build() async => initialChanges;
}

void main() {
  testWidgets('Git Sync buttons trigger SnackBar feedback', (tester) async {
    final mockGitService = MockGitService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gitServiceProvider.overrideWithValue(mockGitService),
          projectPathProvider.overrideWith(MockProjectPathNotifier.new),
          gitStatusProvider.overrideWith(MockGitFilesNotifier.new),
          gitBranchProvider.overrideWith(
            (ref) => 'main',
          ),
          gitBranchListProvider.overrideWith(
            (ref) => ['main'],
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: GitWidget(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Find Pull button
    final pullFinder = find.byTooltip('Pull');
    expect(pullFinder, findsOneWidget);

    // Tap Pull
    await tester.tap(pullFinder);
    await tester.pumpAndSettle(); // Wait for operation to complete

    // Expect Success message
    expect(find.text('Pulled: Already up to date.'), findsOneWidget);

    // Wait for SnackBar to dismiss to avoid queueing
    await tester.pump(const Duration(seconds: 4));

    // Find Push button
    final pushFinder = find.byTooltip('Push');
    expect(pushFinder, findsOneWidget);

    // Tap Push
    await tester.tap(pushFinder);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
  });
}
