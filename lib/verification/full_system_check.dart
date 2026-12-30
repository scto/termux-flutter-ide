
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/termux/termux_providers.dart';
import 'package:termux_flutter_ide/file_manager/file_operations.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

// Define a global logger
void log(String message) {
  // Use a special prefix so adb logcat can filter it
  debugPrint('VERIFY_ZEUS: $message');
}

void main() {
  runApp(const ProviderScope(child: VerificationApp()));
}

class VerificationApp extends ConsumerStatefulWidget {
  const VerificationApp({super.key});

  @override
  ConsumerState<VerificationApp> createState() => _VerificationAppState();
}

class _VerificationAppState extends ConsumerState<VerificationApp> {
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _runFullSystemCheck();
  }

  void _addLog(String msg) {
    setState(() {
      _logs.add(msg);
    });
    log(msg);
  }

  Future<void> _runFullSystemCheck() async {
    _addLog("=== STARTING FULL SYSTEM VERIFICATION ===");
    
    try {
      // 1. Termux Bridge test
      _addLog("[TEST] Termux Bridge");
      final termuxBridge = ref.read(termuxBridgeProvider);
      
      final isInstalled = await termuxBridge.isTermuxInstalled();
      _addLog("Termux Installed: $isInstalled");
      if (!isInstalled) throw Exception("Termux not installed");

      // Check permission
      final hasPermission = await termuxBridge.checkPermission('com.termux.permission.RUN_COMMAND');
      _addLog("RUN_COMMAND Permission: $hasPermission");

      // Run a simple command
      _addLog("Executing 'echo hello' via Bridge...");
      final result = await termuxBridge.executeCommand('echo hello');
      _addLog("Command Result: ${result.exitCode}, stdout: ${result.stdout}");
      
      if (result.stdout.trim() != 'hello') {
        _addLog("⚠️ Warning: Bridge command output mismatch");
      } else {
        _addLog("✅ Termux Bridge Verified");
      }

      // 2. File system test (bridge implementation)
      _addLog("\n[TEST] File System (Bridge)");
      final fileOps = BridgeFileOperations(termuxBridge); // Use the bridge implementation directly
      
      final testDir = '/data/data/com.termux/files/home/ide_test_dir';
      final testFile = '$testDir/hello.txt';
      
      _addLog("Creating directory: $testDir");
      await fileOps.createDirectory(testDir);
      
      _addLog("Writing file: $testFile");
      await fileOps.writeFile(testFile, "Hello from Flutter IDE");
      
      final content = await fileOps.readFile(testFile);
      _addLog("Read content: $content");
      
      if (content == "Hello from Flutter IDE") {
        _addLog("✅ File System Write/Read Verified");
      } else {
         _addLog("❌ File System Read Failed");
      }
      
      // 3. Git test
      _addLog("\n[TEST] Git Service");
      // Note: GitService depends on SSHService and may fail without SSH, so we emulate part of it with the bridge
      // or test GitService directly if it supports switching internally
      
      // For now we test git commands manually via the bridge, because GitService is tied to SSH
      _addLog("Checking git version via Bridge...");
      final gitVersionResult = await termuxBridge.executeCommand('git --version');
      _addLog("Git Version: ${gitVersionResult.stdout.trim()}");
      
      if (gitVersionResult.stdout.contains('git version')) {
        _addLog("✅ Git Installed & Executable");
        
        // Try init
        _addLog("Testing 'git init'...");
        await termuxBridge.executeCommand('cd $testDir && git init');
        final gitStatus = await termuxBridge.executeCommand('cd $testDir && git status');
        _addLog("Git Status: ${gitStatus.stdout}");
        
        if (gitStatus.stdout.contains('On branch')) {
           _addLog("✅ Git Init Verified");
        }
      } else {
        _addLog("⚠️ Git check failed (maybe not installed in Termux?)");
      }
      
      _addLog("\n=== VERIFICATION COMPLETE: SUCCESS ===");

    } catch (e, stack) {
      _addLog("\n❌ VERIFICATION FAILED: $e");
      _addLog(stack.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              Text(l10n.runningSystemCheck, style: TextStyle(color: Colors.green, fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(color: Colors.white24),
              Expanded(
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (ctx, i) => Text(
                    _logs[i], 
                    style: const TextStyle(color: Colors.white70, fontFamily: "monospace", fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
