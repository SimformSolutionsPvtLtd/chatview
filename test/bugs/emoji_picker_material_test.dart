import 'package:chatview/src/widgets/message_input/emoji_picker_widget.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework show MaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // emoji_picker_flutter builds framework Material widgets, which throw
  // "No MaterialLocalizations found" under a material_ui MaterialApp unless
  // the picker adds the framework localizations itself.
  testWidgets('the emoji picker finds framework MaterialLocalizations under '
      'material_ui', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EmojiPickerWidget(onSelected: (_) {})),
      ),
    );
    await tester.pump();

    final context = tester.element(find.byType(EmojiPicker));
    expect(
      Localizations.of<framework.MaterialLocalizations>(
        context,
        framework.MaterialLocalizations,
      ),
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
