import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/reactions/reaction_popup_background.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pop-up is given a tight width; both styles must still follow
/// `ReactionPopupConfiguration.maxWidth`.
void main() {
  for (final glass in [false, true]) {
    testWidgets('${glass ? 'glass' : 'plain'} pop-up follows maxWidth', (
      tester,
    ) async {
      const row = Key('emoji row');
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 450,
              child: ReactionPopupBackground(
                config: ReactionPopupConfiguration(
                  maxWidth: 200,
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  showGlassMorphismEffect: glass,
                ),
                child: const SizedBox(key: row, width: 500, height: 40),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(row)).width, lessThanOrEqualTo(200));
    });
  }
}
