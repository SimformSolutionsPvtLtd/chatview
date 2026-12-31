import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/configurations_inherited_widgets.dart';
import 'package:chatview/src/widgets/message_input/emoji_picker_widget.dart';
import 'package:chatview/src/widgets/reactions/emoji_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _statusBar = 24.0;

/// The emoji picker sheet must move above the keyboard, or the keyboard covers
/// the emoji search field.
void main() {
  Future<void> openSheet(
    WidgetTester tester, {
    required Widget button,
    required Size screen,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = screen
      ..padding = const FakeViewPadding(top: _statusBar)
      ..viewPadding = const FakeViewPadding(top: _statusBar);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: button)));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
  }

  Future<void> openSearch(WidgetTester tester, double keyboard) async {
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    await tester.pumpAndSettle();
  }

  Widget pickerButton({Config? config}) => Builder(
    builder: (context) => EmojiPickerActionButton(
      context: context,
      icon: const Icon(Icons.add),
      emojiPickerSheetConfig: config,
      onPressed: (_, _) {},
    ),
  );

  testWidgets('the navigation bar does not cover the emoji search', (
    tester,
  ) async {
    const navigationBar = 48.0;
    await openSheet(
      tester,
      button: pickerButton(),
      screen: const Size(360, 800),
    );
    await openSearch(tester, 336);
    // The keyboard is hidden while the search stays open.
    tester.view
      ..viewInsets = FakeViewPadding.zero
      ..padding = const FakeViewPadding(top: _statusBar, bottom: navigationBar);
    await tester.pumpAndSettle();

    final field = tester.getRect(find.byType(TextField));
    expect(field.bottom, lessThanOrEqualTo(800 - navigationBar));
  });

  testWidgets('the sheet fits a search opened from the category bar', (
    tester,
  ) async {
    await openSheet(
      tester,
      button: pickerButton(
        config: const Config(
          categoryViewConfig: CategoryViewConfig(
            extraTab: CategoryExtraTab.SEARCH,
            recentTabBehavior: RecentTabBehavior.NONE,
          ),
          bottomActionBarConfig: BottomActionBarConfig(enabled: false),
        ),
      ),
      screen: const Size(360, 800),
    );
    await openSearch(tester, 336);

    final field = tester.getRect(find.byType(TextField));
    expect(field.bottom, closeTo(800 - 336, 1));
  });

  testWidgets('the emoji search fits large text in landscape', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openSheet(
      tester,
      button: pickerButton(),
      screen: const Size(800, 360),
    );
    await openSearch(tester, 200);

    expect(tester.takeException(), isNull);
  });

  final buttons = <String, Widget>{
    'text field button': pickerButton(),
    'reaction row': ConfigurationsInheritedWidget(
      chatBackgroundConfig: const ChatBackgroundConfig(),
      child: EmojiRow(onEmojiTap: (_) {}),
    ),
  };

  const screens = {
    'portrait': (size: Size(360, 800), keyboard: 336.0),
    // Too short for the whole search view.
    'landscape': (size: Size(800, 360), keyboard: 200.0),
  };

  screens.forEach((orientation, screen) {
    buttons.forEach((name, button) {
      testWidgets(
        '$orientation $name: the keyboard does not cover the emoji search',
        (tester) async {
          await openSheet(tester, button: button, screen: screen.size);
          await openSearch(tester, screen.keyboard);

          final field = tester.getRect(find.byType(TextField));
          expect(
            field.bottom,
            lessThan(screen.size.height - screen.keyboard + 0.01),
          );
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('$orientation $name: the sheet fits the emoji search', (
        tester,
      ) async {
        await openSheet(tester, button: button, screen: screen.size);
        final before = tester.getRect(find.byType(EmojiPickerWidget));
        await openSearch(tester, screen.keyboard);

        // No empty area below the search field.
        final field = tester.getRect(find.byType(TextField));
        final sheetBottom = screen.size.height - screen.keyboard;
        expect(field.bottom, closeTo(sheetBottom, 1));
        // The handle, one row of results and the search field.
        final sheet = tester.getRect(find.byType(EmojiPickerWidget));
        expect(sheetBottom - sheet.top, lessThan(200));

        // Going back to the emojis restores the full height.
        await tester.tap(find.byIcon(Icons.arrow_back));
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(EmojiPickerWidget)), before);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$orientation $name: the sheet stays below the status bar', (
        tester,
      ) async {
        await openSheet(tester, button: button, screen: screen.size);
        await openSearch(tester, screen.keyboard);

        final sheet = tester.getRect(find.byType(EmojiPickerWidget));
        expect(sheet.top, greaterThanOrEqualTo(_statusBar));
      });

      testWidgets(
        '$orientation $name: the search stays compact without the keyboard',
        (tester) async {
          await openSheet(tester, button: button, screen: screen.size);
          await openSearch(tester, screen.keyboard);
          tester.view.viewInsets = FakeViewPadding.zero;
          await tester.pumpAndSettle();

          final sheet = tester.getRect(find.byType(EmojiPickerWidget));
          expect(sheet.bottom, screen.size.height);
          expect(sheet.height, lessThan(200));
        },
      );
    });
  });
}
