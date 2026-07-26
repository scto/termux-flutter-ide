import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:termux_flutter_ide/editor/diagnostics_provider.dart';
import 'package:termux_flutter_ide/editor/code_editor_widget.dart';
import 'package:termux_flutter_ide/core/providers.dart';
import 'package:termux_flutter_ide/editor/editor_providers.dart';
import 'package:termux_flutter_ide/file_manager/file_operations.dart';
import 'package:termux_flutter_ide/services/lsp_service.dart';
import 'package:termux_flutter_ide/termux/ssh_service.dart';
import 'package:termux_flutter_ide/run/breakpoint_service.dart';
import 'package:termux_flutter_ide/core/snackbar_service.dart';

class MockFileOperations extends Mock implements FileOperations {}
class MockSSHService extends Mock implements SSHService {}
class MockSSHClient extends Mock implements SSHClient {}
class MockSSHSession extends Mock implements SSHSession {}
class MockStreamSink extends Mock implements StreamSink<Uint8List> {}
class MockLspService extends Mock implements LspService {}
class MockSnackBarService extends Mock implements SnackBarService {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(const SnackMessage(message: ''));
  });

  testWidgets('Diagnostic gutter pumps CodeEditorWidget, taps diagnostic marker, and displays modal bottom sheet',
      (WidgetTester tester) async {
    final mockOps = MockFileOperations();
    final mockSSHService = MockSSHService();
    final mockSSHClient = MockSSHClient();
    final mockSSHSession = MockSSHSession();
    final mockStdin = MockStreamSink();
    final mockLsp = MockLspService();
    final mockSnackBar = MockSnackBarService();
    final stdoutController = StreamController<Uint8List>.broadcast();

    const testFile = '/test/lib/main.dart';
    const fileContent = 'void main() {\n  print("hello");\n}';

    when(() => mockOps.readFile(testFile)).thenAnswer((_) async => fileContent);
    when(() => mockOps.writeFile(any(), any())).thenAnswer((_) async => true);
    when(() => mockSSHService.isConnected).thenReturn(true);
    when(() => mockSSHService.client).thenReturn(mockSSHClient);
    when(() => mockSSHClient.execute(any())).thenAnswer((_) async => mockSSHSession);
    when(() => mockSSHSession.stdout).thenAnswer((_) => stdoutController.stream);
    when(() => mockSSHSession.stdin).thenReturn(mockStdin);
    when(() => mockStdin.add(any())).thenReturn(null);

    when(() => mockLsp.start(rootPath: any(named: 'rootPath'))).thenAnswer((_) async => true);
    when(() => mockLsp.notifyDidOpen(any(), any())).thenAnswer((_) async {});
    when(() => mockLsp.notifyDidChange(any(), any())).thenAnswer((_) async {});
    when(() => mockLsp.responses).thenAnswer((_) => const Stream.empty());
    when(() => mockLsp.isStarted).thenReturn(true);

    when(() => mockSnackBar.show(any())).thenReturn(null);
    when(() => mockSnackBar.success(any())).thenReturn(null);
    when(() => mockSnackBar.error(any())).thenReturn(null);

    final container = ProviderContainer(
      overrides: [
        fileOperationsProvider.overrideWithValue(mockOps),
        sshServiceProvider.overrideWithValue(mockSSHService),
        lspServiceProvider.overrideWithValue(mockLsp),
        snackBarServiceProvider.overrideWithValue(mockSnackBar),
      ],
    );
    addTearDown(() {
      unawaited(stdoutController.close());
      container.dispose();
    });

    container.read(openFilesProvider.notifier).add(testFile);
    container.read(currentFileProvider.notifier).select(testFile);

    container.read(diagnosticsProvider.notifier).updateDiagnostics(
      'file://$testFile',
      [
        const LspDiagnostic(
          range: LspRange(
            startLine: 0,
            startColumn: 0,
            endLine: 0,
            endColumn: 10,
          ),
          severity: DiagnosticSeverity.error,
          message: 'Undefined name foo',
          code: 'undefined_identifier',
          source: 'dart',
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: CodeEditorWidget(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CodeEditorWidget), findsOneWidget);

    final gutterLayerFinder = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_DiagnosticGutterLayer');
    expect(gutterLayerFinder, findsOneWidget);

    final gutterTopLeft = tester.getTopLeft(gutterLayerFinder);
    final line1Location = gutterTopLeft + const Offset(20, 10);
    await tester.tapAt(line1Location);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Diagnostics on Line 1'), findsOneWidget);
    expect(find.text('Undefined name foo'), findsOneWidget);
    expect(find.byIcon(Icons.bug_report), findsOneWidget);

    // Tap outside to dismiss bottom sheet
    await tester.tapAt(const Offset(300, 100));
    await tester.pumpAndSettle();

    // Tap line 2 without diagnostics to verify breakpoint toggling delegation
    final line2Location = gutterTopLeft + const Offset(20, 30);
    await tester.tapAt(line2Location);
    await tester.pumpAndSettle();

    final bpState = container.read(breakpointsProvider);
    expect(bpState.breakpoints.any((b) => b.path == testFile && b.line == 2), isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
