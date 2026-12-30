import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termux_flutter_ide/l10n/l10n.dart';

/// AI Service Provider
final aiServiceProvider = Provider((ref) => AIService());

/// AI Chat History Provider
final chatHistoryProvider = NotifierProvider<ChatHistoryNotifier, List<ChatMessage>>(
  ChatHistoryNotifier.new,
);

/// AI Panel Visibility Notifier
class AIPanelVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  
  void toggle() => state = !state;
  
  set visible(bool value) => state = value;
}

/// AI Panel Visibility Provider
final aiPanelVisibleProvider = NotifierProvider<AIPanelVisibilityNotifier, bool>(
  AIPanelVisibilityNotifier.new,
);

class AIService {
  Future<String> sendMessage(String message) async {
    // Simulate AI response latency
    await Future.delayed(const Duration(seconds: 1));
    return l10n.thisIsASimulatedAiResponse(message);
  }
}

class ChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.content,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatHistoryNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() => [
    ChatMessage(
      content: l10n.hiIMYourAiCoding,
      isUser: false,
    ),
  ];

  void addUserMessage(String content) {
    state = [...state, ChatMessage(content: content, isUser: true)];
  }

  void addAIMessage(String content) {
    state = [...state, ChatMessage(content: content, isUser: false)];
  }
  
  void clear() {
    state = [];
  }
}

/// Send-message action
final sendMessageProvider = FutureProvider.family<void, String>((ref, message) async {
  final history = ref.read(chatHistoryProvider.notifier);
  final service = ref.read(aiServiceProvider);
  
  // Add the user message
  history.addUserMessage(message);
  
  try {
    // Get the AI response
    final response = await service.sendMessage(message);
    history.addAIMessage(response);
  } catch (e) {
    history.addAIMessage(l10n.anErrorOccurred(e));
  }
});
