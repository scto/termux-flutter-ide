import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class EditorRequest {}

class JumpToLineRequest extends EditorRequest {
  final String filePath;
  final int lineNumber;
  final int? column;

  JumpToLineRequest(this.filePath, this.lineNumber, {this.column});
}

class FormatRequest extends EditorRequest {
  final String filePath;
  FormatRequest(this.filePath);
}

class FindReplaceRequest extends EditorRequest {
  final bool showReplace;
  FindReplaceRequest({this.showReplace = false});
}

class EditorRequestNotifier extends Notifier<EditorRequest?> {
  @override
  EditorRequest? build() {
    return null;
  }

  void request(EditorRequest req) {
    state = req;
  }

  void jumpToLine(String filePath, int lineNumber, [int? column]) {
    state = JumpToLineRequest(filePath, lineNumber, column: column);
  }

  void openFindReplace({bool showReplace = false}) {
    state = FindReplaceRequest(showReplace: showReplace);
  }
}

final editorRequestProvider =
    NotifierProvider<EditorRequestNotifier, EditorRequest?>(
  EditorRequestNotifier.new,
);
