import 'package:flutter/foundation.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:termux_flutter_ide/settings/settings_providers.dart';
import 'termux_bridge.dart';
import 'ssh_key_manager.dart';

/// SSH connection credentials
class SSHCredentials {
  final List<SSHKeyPair> keyPairs;
  final String password;

  SSHCredentials({
    required this.keyPairs,
    required this.password,
  });

  bool get hasKeys => keyPairs.isNotEmpty;
}

/// Unified SSH connection factory
///
/// Responsible for:
/// - resolving the Termux username
/// - managing credentials (key + password)
/// - creating a configured SSHClient
///
/// This removes duplicated logic between SSHService and TerminalSession
class SSHConnectionFactory {
  final TermuxBridge _bridge;
  final SSHKeyManager _keyManager;

  /// Shared password constant
  static const defaultPassword = 'termux';

  /// Cached username
  String? _cachedUsername;

  SSHConnectionFactory(this._bridge, this._keyManager);

  /// Resolves the Termux UID and converts it to a username
  ///
  /// Priority:
  /// 1. Username set manually by the user
  /// 2. Computed from the Termux UID (u0_a{uid-10000})
  /// 3. Default u0_a251
  Future<String> resolveUsername() async {
    // Use the cache to avoid resolving repeatedly
    if (_cachedUsername != null) return _cachedUsername!;

    // 1. Check the username set manually by the user
    String? username;
    try {
      final prefs = await SharedPreferences.getInstance();
      username = prefs.getString(kTermuxUsernameKey);
      if (username != null && username.isNotEmpty) {
        debugPrint('SSHConnectionFactory: Using stored username: $username');
        _cachedUsername = username;
        return username;
      }
    } catch (e) {
      debugPrint('SSHConnectionFactory: Failed to read stored username: $e');
    }

    // 2. Compute from the UID
    username = 'u0_a251'; // Default
    try {
      debugPrint('SSHConnectionFactory: Resolving Termux username via UID...');
      final uid = await _bridge.getTermuxUid();
      if (uid != null && uid >= 10000) {
        username = 'u0_a${uid - 10000}';
        debugPrint(
            'SSHConnectionFactory: Calculated username from UID ($uid) -> $username');
      } else {
        debugPrint(
            'SSHConnectionFactory: getTermuxUid returned null, using fallback: $username');
      }
    } catch (e) {
      debugPrint(
          'SSHConnectionFactory: Failed to get UID: $e, using fallback: $username');
    }

    _cachedUsername = username;
    return username!;
  }

  /// Returns the credentials (key + password)
  Future<SSHCredentials> getCredentials() async {
    final keyPairs = await _keyManager.getKeyPairs();
    return SSHCredentials(
      keyPairs: keyPairs,
      password: defaultPassword,
    );
  }

  /// Creates a configured SSHClient
  ///
  /// Handles automatically:
  /// - username resolution
  /// - key authentication (preferred)
  /// - password authentication (fallback)
  /// - keyboard-interactive authentication
  Future<SSHClient> createClient(SSHSocket socket) async {
    final username = await resolveUsername();
    final credentials = await getCredentials();

    if (credentials.hasKeys) {
      debugPrint('SSHConnectionFactory: Using key-based authentication (primary)');
    } else {
      debugPrint('SSHConnectionFactory: No SSH key found, using password auth only');
    }

    return SSHClient(
      socket,
      username: username,
      identities: credentials.keyPairs,
      // Keep connection alive during long-running commands (e.g., Flutter installation)
      keepAliveInterval: const Duration(seconds: 10),
      onPasswordRequest: () => credentials.password,
      onUserInfoRequest: (request) async {
        debugPrint(
            'SSHConnectionFactory: Handling keyboard-interactive (prompts: ${request.prompts.length})');
        return request.prompts.map((_) => credentials.password).toList();
      },
    );
  }

  /// Clears the cached username (after the user changes the setting)
  void clearCache() {
    _cachedUsername = null;
  }
}
