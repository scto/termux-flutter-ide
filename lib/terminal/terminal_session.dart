import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xterm/xterm.dart';
import '../termux/termux_bridge.dart';
import 'native_terminal_service.dart';

enum SessionState { connecting, connected, disconnected, failed }

class TerminalSession {
  final String id;
  final String name;
  final String? initialDirectory;
  final Terminal terminal;
  bool isConnected = false;
  SessionState state = SessionState.disconnected;
  String? lastError;

  String? nativeSessionId;
  NativeTerminalService? nativeService;
  final List<StreamSubscription> _subscriptions = [];

  String _receivedBuffer = '';
  final List<String> _logHistory = [];
  String? _filter;
  final String _partialLine = '';
  final List<String> _pendingCommands = [];

  // Data stream for log interception
  final _dataController = StreamController<String>.broadcast();
  Stream<String> get dataStream => _dataController.stream;

  // Reference to TermuxBridge for command execution fallback
  TermuxBridge? bridge;

  // Input buffer for command line (legacy bridge fallback)
  String _inputBuffer = '';
  bool _isProcessingInput = false;

  Future<void> write(String data) async {
    if (nativeSessionId != null && nativeService != null) {
      await nativeService!.writeToSession(nativeSessionId!, data);
      return;
    }

    if (state != SessionState.connected || bridge == null) {
      _pendingCommands.add(data);
      terminal.write('\x1B[1;30m[IDE] Command queued: $data\x1B[0m\r\n');
      return;
    }

    if (_isProcessingInput) {
      await Future.delayed(const Duration(milliseconds: 50));
      return write(data);
    }

    _isProcessingInput = true;

    try {
      for (int i = 0; i < data.length; i++) {
        final char = data[i];
        final codeUnit = char.codeUnitAt(0);

        if (char == '\r' || char == '\n') {
          if (i + 1 < data.length &&
              (data[i + 1] == '\r' || data[i + 1] == '\n') &&
              data[i] != data[i + 1]) {
            i++;
          }

          terminal.write('\r\n');
          final cmd = _inputBuffer.trim();
          _inputBuffer = '';

          if (cmd.isNotEmpty) {
            await _executeCommand(cmd);
            _showPrompt();
          } else {
            _showPrompt();
          }
        } else if (codeUnit == 127 || codeUnit == 8) {
          if (_inputBuffer.isNotEmpty) {
            _inputBuffer = _inputBuffer.substring(0, _inputBuffer.length - 1);
            terminal.write('\b \b');
          }
        } else if (codeUnit == 9) {
          _inputBuffer += '    ';
          terminal.write('    ');
        } else if (codeUnit >= 32) {
          _inputBuffer += char;
          terminal.write(char);
        }
      }
    } finally {
      _isProcessingInput = false;
    }
  }

  void _showPrompt() {
    terminal.write('\$ ');
  }

  Future<void> _executeCommand(String command) async {
    if (bridge == null) return;

    try {
      var workingDir = initialDirectory;

      await for (final output in bridge!
          .executeCommandStream(command, workingDirectory: workingDir)) {
        onDataReceived(output);
      }
    } catch (e) {
      onDataReceived('Error: $e\r\n');
    }
  }

  void _flushPending() {
    if (_pendingCommands.isNotEmpty) {
      for (final cmd in _pendingCommands) {
        write(cmd);
      }
      _pendingCommands.clear();
    }
  }

  void setFilter(String query) {
    if (_filter == query) return;
    _filter = query;
    _refreshTerminal();
  }

  void _refreshTerminal() {
    terminal.buffer.clear();
    terminal.setCursor(0, 0);

    for (final line in _logHistory) {
      if (_matchesFilter(line)) {
        terminal.write('$line\r\n');
      }
    }
    if (_partialLine.isNotEmpty && _matchesFilter(_partialLine)) {
      terminal.write(_partialLine);
    }
  }

  bool _matchesFilter(String line) {
    if (_filter == null || _filter!.isEmpty) return true;

    final isNegative = _filter!.startsWith('!');
    final query = isNegative ? _filter!.substring(1) : _filter!;

    if (query.isEmpty) return true;

    final matches = line.toLowerCase().contains(query.toLowerCase());
    return isNegative ? !matches : matches;
  }

  /// Custom write that handles logging and filtering
  void onDataReceived(String data) {
    _receivedBuffer += data;
    if (_receivedBuffer.contains('\n')) {
      final lines = _receivedBuffer.split('\n');
      _receivedBuffer = lines.last;
      for (var i = 0; i < lines.length - 1; i++) {
        _logHistory.add(lines[i]);
      }
    }

    if (_filter == null || _filter!.isEmpty) {
      final normalized = data.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n');
      terminal.write(normalized);
    } else {
      _refreshTerminal();
    }

    _dataController.add(data);
  }

  Future<void> resize(int columns, int rows) async {
    if (nativeSessionId != null && nativeService != null) {
      await nativeService!.resizeSession(
        nativeSessionId!,
        columns: columns,
        rows: rows,
      );
    }
  }

  TerminalSession({required this.id, required this.name, this.initialDirectory})
      : terminal = Terminal(maxLines: 10000),
        controller = TerminalController() {
    terminal.onResize = (width, height, pixelWidth, pixelHeight) {
      resize(width, height);
    };
  }

  final TerminalController controller;

  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();

    if (nativeSessionId != null && nativeService != null) {
      nativeService!.closeSession(nativeSessionId!);
      nativeSessionId = null;
    }

    bridge = null;
    isConnected = false;
    state = SessionState.disconnected;
    _dataController.close();
  }
}

class TerminalSessionsState {
  final List<TerminalSession> sessions;
  final String? activeSessionId;

  TerminalSessionsState({this.sessions = const [], this.activeSessionId});

  TerminalSession? get activeSession {
    if (activeSessionId == null) return null;
    return sessions.firstWhere(
      (s) => s.id == activeSessionId,
      orElse: () => sessions.first,
    );
  }

  TerminalSessionsState copyWith({
    List<TerminalSession>? sessions,
    String? activeSessionId,
  }) {
    return TerminalSessionsState(
      sessions: sessions ?? this.sessions,
      activeSessionId: activeSessionId ?? this.activeSessionId,
    );
  }
}

class TerminalSessionNotifier extends Notifier<TerminalSessionsState> {
  @override
  TerminalSessionsState build() {
    return TerminalSessionsState();
  }

  void addSession(TerminalSession session) {
    state = state.copyWith(
      sessions: [...state.sessions, session],
      activeSessionId: session.id,
    );
  }

  Future<String> createSession({
    String? name,
    String? initialDirectory,
    NativeTerminalService? nativeServiceOverride,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final session = TerminalSession(
      id: id,
      name: name ?? 'Session ${state.sessions.length + 1}',
      initialDirectory: initialDirectory,
    );

    addSession(session);

    await connectSession(session, nativeServiceOverride: nativeServiceOverride);
    return id;
  }

  void selectSession(String id) {
    state = state.copyWith(activeSessionId: id);
  }

  Future<void> closeSession(String id) async {
    final sessionIndex = state.sessions.indexWhere((s) => s.id == id);
    if (sessionIndex == -1) return;
    final session = state.sessions[sessionIndex];

    if (session.nativeSessionId != null && session.nativeService != null) {
      final nativeId = session.nativeSessionId!;
      final nativeService = session.nativeService!;
      session.nativeSessionId = null;
      try {
        await nativeService.closeSession(nativeId);
      } catch (e) {
        debugPrint('Error closing native session: $e');
      }
    }

    session.dispose();

    final newSessions = state.sessions.where((s) => s.id != id).toList();
    String? newActiveId = state.activeSessionId;

    if (newActiveId == id) {
      newActiveId = newSessions.isNotEmpty ? newSessions.last.id : null;
    }

    state = state.copyWith(sessions: newSessions, activeSessionId: newActiveId);
  }

  Future<void> connectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    session.state = SessionState.connecting;
    state = state.copyWith();

    final NativeTerminalService nativeService =
        nativeServiceOverride ?? ref.read(nativeTerminalServiceProvider);

    try {
      final sessionId = await nativeService.createSession(
        cwd: session.initialDirectory,
      );
      session.nativeSessionId = sessionId;
      session.nativeService = nativeService;
      await nativeService.initializeSession(sessionId, columns: 80, rows: 24);

      final outputSub = nativeService.onOutput.listen((event) {
        if (event.sessionId == sessionId) {
          session.onDataReceived(event.output);
        }
      });
      session._subscriptions.add(outputSub);

      final finishSub = nativeService.onSessionFinished.listen((event) {
        if (event.sessionId == sessionId) {
          session.isConnected = false;
          session.state = SessionState.disconnected;
          state = state.copyWith();
        }
      });
      session._subscriptions.add(finishSub);

      session.terminal.onOutput = (data) {
        session.write(data);
      };

      session._flushPending();

      session.isConnected = true;
      session.state = SessionState.connected;
      state = state.copyWith();
    } catch (e) {
      // Fallback to TermuxBridge if native PTY fails
      try {
        final bridge = TermuxBridge();
        session.bridge = bridge;
        session.onDataReceived(
            '\x1B[32m✔ Connected to Termux (via Bridge fallback)\x1B[0m\r\n');

        session.terminal.onOutput = (data) {
          session.write(data);
        };

        session._flushPending();

        session.isConnected = true;
        session.state = SessionState.connected;
        state = state.copyWith();
      } catch (bridgeErr) {
        session.terminal.write('\x1B[31mTerminal Connection Error: $e\x1B[0m\r\n');
        session.state = SessionState.failed;
        session.lastError = e.toString();
        state = state.copyWith();
      }
    }
  }

  Future<void> reconnectSession(
    TerminalSession session, {
    NativeTerminalService? nativeServiceOverride,
  }) async {
    if (session.nativeSessionId != null && session.nativeService != null) {
      try {
        await session.nativeService!.closeSession(session.nativeSessionId!);
      } catch (_) {}
      session.nativeSessionId = null;
    }
    for (final sub in session._subscriptions) {
      sub.cancel();
    }
    session._subscriptions.clear();
    session.isConnected = false;
    session.state = SessionState.disconnected;
    session.lastError = null;
    state = state.copyWith();

    await connectSession(session, nativeServiceOverride: nativeServiceOverride);
  }

  Future<void> closeAllSessions() async {
    for (final session in state.sessions) {
      if (session.nativeSessionId != null && session.nativeService != null) {
        try {
          await session.nativeService!.closeSession(session.nativeSessionId!);
        } catch (_) {}
      }
      session.dispose();
    }
    state = TerminalSessionsState();
  }
}

final terminalSessionsProvider =
    NotifierProvider<TerminalSessionNotifier, TerminalSessionsState>(
  TerminalSessionNotifier.new,
);
