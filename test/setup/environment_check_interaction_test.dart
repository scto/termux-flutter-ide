import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:termux_flutter_ide/setup/environment_check_step.dart';
import 'package:termux_flutter_ide/termux/termux_bridge.dart';
import 'package:termux_flutter_ide/termux/termux_providers.dart';

import 'environment_check_interaction_test.mocks.dart';

@GenerateMocks([TermuxBridge])
void main() {
  late MockTermuxBridge mockBridge;

  setUp(() {
    mockBridge = MockTermuxBridge();
    // Default mock setup
    when(mockBridge.isTermuxInstalled()).thenAnswer((_) async => true);
    when(mockBridge.checkExternalAppsAllowed())
        .thenAnswer((_) async => ExternalAppsStatus.notAllowed);
    when(mockBridge.canDrawOverlays()).thenAnswer((_) async => true);
    when(mockBridge.checkTermuxPrefix()).thenAnswer((_) async => true);
    when(mockBridge.checkSSHServiceStatus()).thenAnswer((_) async => true);
    when(mockBridge.getTermuxPackageInstaller())
        .thenAnswer((_) async => 'com.termux');
    when(mockBridge.getTermuxPrefix())
        .thenAnswer((_) async => '/data/data/com.termux/files/usr');
    when(mockBridge.checkPermission(any)).thenAnswer((_) async => true);
    when(mockBridge.launchTermux()).thenAnswer((_) async => true);
  });

  testWidgets('Interaction Test: Re-Check triggers new bridge calls',
      (tester) async {
    int checkCount = 0;
    // Overriding the mock to count calls or change behavior
    when(mockBridge.isTermuxInstalled()).thenAnswer((_) async {
      checkCount++;
      return true;
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          termuxBridgeProvider.overrideWithValue(mockBridge),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: EnvironmentCheckStep(
              onAllPassed: () {},
              onContinueAnyway: () {},
            ),
          ),
        ),
      ),
    );

    // Initial check triggered by initState
    await tester.pumpAndSettle();
    expect(checkCount, 1);

    // Find and tap "Check again"
    final reCheckButton = find.text('Check again');
    expect(reCheckButton, findsOneWidget);

    await tester.tap(reCheckButton);
    await tester.pump(); // Show spinner
    await tester.pumpAndSettle(); // Finish check

    // Should have incremented checkCount
    expect(checkCount, 2,
        reason: 'Re-Check button should trigger _runChecks again');
    print('VERIFIED: Re-Check button correctly triggers new bridge calls.');
  });

  testWidgets('Interaction Test: SSH service item has Copy button and works',
      (tester) async {
    // Setup: SSH service not running to show the copy button
    when(mockBridge.checkSSHServiceStatus()).thenAnswer((_) async => false);

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          termuxBridgeProvider.overrideWithValue(mockBridge),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: EnvironmentCheckStep(
              onAllPassed: () {},
              onContinueAnyway: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify the "SSH service status" row exists (shows when sshd is not running)
    expect(find.text('SSH service status'), findsOneWidget);

    // Verify copy icon exists (SSH item has onCopy callback)
    final copyButton = find.byIcon(Icons.copy);
    expect(copyButton, findsAtLeastNWidgets(1));

    // Ensure button is visible in list view before tapping
    await tester.ensureVisible(copyButton.first);
    await tester.pumpAndSettle();

    // Setup mock handler for clipboard if needed
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall methodCall) async {
        if (methodCall.method == 'Clipboard.setData') {
          return null;
        }
        return null;
      },
    );

    // Tap the copy button
    await tester.tap(copyButton.first);
    await tester.pump();
    await tester.pumpAndSettle();

    // Verification: SnackBar should appear (searching for content is often more robust)
    expect(find.textContaining('copied to clipboard'), findsOneWidget);
    print(
        'VERIFIED: Copy button is clickable and shows confirmation SnackBar.');
  });
}
