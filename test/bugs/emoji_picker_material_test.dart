import 'package:chatview/src/widgets/message_input/emoji_picker_widget.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // emoji_picker_flutter 5 builds material_ui widgets, so it needs nothing
  // more than the material_ui MaterialApp and Scaffold above it.
  testWidgets('the emoji picker builds under a material_ui app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: EmojiPickerWidget(onSelected: (_) {})),
      ),
    );
    // The picker loads its emojis before it builds the tabs.
    await tester.pumpAndSettle();

    expect(find.byType(EmojiPicker), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // The search bar stays light in every theme, so its text must stay dark.
  testWidgets('the emoji search text is readable in a dark app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(body: EmojiPickerWidget(onSelected: (_) {})),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    final background = tester
        .widget<EmojiPicker>(find.byType(EmojiPicker))
        .config
        .searchViewConfig
        .backgroundColor;
    double contrast(Color color) {
      final text = Color.alphaBlend(color, background).computeLuminance();
      final luminance = background.computeLuminance();
      final (light, dark) = text > luminance
          ? (text, luminance)
          : (luminance, text);
      return (light + 0.05) / (dark + 0.05);
    }

    final hint = tester.renderObject<RenderParagraph>(find.text('Search'));
    expect(contrast(hint.text.style!.color!), greaterThan(4.5));

    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(contrast(input.style.color!), greaterThan(4.5));
  });
}
