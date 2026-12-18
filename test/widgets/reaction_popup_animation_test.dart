import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/configurations_inherited_widgets.dart';
import 'package:chatview/src/widgets/reactions/reaction_popup.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chat_view_provider_host.dart';

/// A pop-up built already showing must open with the configured
/// `animationDuration`, not the 180ms default.
void main() {
  testWidgets('a pop-up built already showing uses the configured duration', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ChatViewProviderHost(
        child: MaterialApp(
          home: ConfigurationsInheritedWidget(
            chatBackgroundConfig: ChatBackgroundConfiguration(),
            reactionPopupConfig: ReactionPopupConfiguration(
              animationDuration: Duration(seconds: 1),
            ),
            child: Stack(
              children: [ReactionPopup(onTap: _noop, showPopUp: true)],
            ),
          ),
        ),
      ),
    );

    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(ReactionPopup),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;

    // With the 180ms default it would be fully open by now.
    await tester.pump(const Duration(milliseconds: 500));
    expect(scale(), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 600));
    expect(scale(), 1);
  });
}

void _noop() {}
