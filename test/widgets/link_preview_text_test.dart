import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_types/text/link_preview_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Link spans are built once and reused across rebuilds, and rebuilt only when
/// the text, the URLs or the styles change.
void main() {
  const url = 'https://flutter.dev';
  const text = 'see $url now';

  Widget view(
    String message, {
    required ValueSetter<String> onLinkTap,
    TextStyle? linkStyle,
    TextStyle? normalTextStyle,
    List<String> urls = const [url],
  }) =>
      MaterialApp(
        home: Scaffold(
          body: LinkPreviewText(
            textMessage: message,
            extractedUrls: urls,
            onLinkTap: onLinkTap,
            normalTextStyle: normalTextStyle,
            linkPreviewConfig: LinkPreviewConfiguration(linkStyle: linkStyle),
          ),
        ),
      );

  List<InlineSpan> spans(WidgetTester tester) =>
      (tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan).children!;

  GestureRecognizer? linkRecognizer(WidgetTester tester) => spans(tester)
      .cast<TextSpan>()
      .firstWhere((span) => span.text == url)
      .recognizer;

  testWidgets('splits the text around the link', (tester) async {
    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    expect(
      spans(tester).cast<TextSpan>().map((span) => span.text),
      ['see ', url, ' now'],
    );
  });

  testWidgets('a rebuild with a new onLinkTap reuses the spans', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpWidget(view(text, onLinkTap: (_) => taps.add('old')));
    final first = linkRecognizer(tester);

    await tester.pumpWidget(view(text, onLinkTap: (_) => taps.add('new')));
    expect(identical(linkRecognizer(tester), first), isTrue);

    // The reused recognizer still calls the latest callback.
    (linkRecognizer(tester)! as TapGestureRecognizer).onTap!();
    expect(taps, ['new']);
  });

  testWidgets('new text rebuilds the spans', (tester) async {
    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    final first = linkRecognizer(tester);

    await tester.pumpWidget(view('open $url', onLinkTap: (_) {}));
    expect(identical(linkRecognizer(tester), first), isFalse);
    expect(
      spans(tester).cast<TextSpan>().map((span) => span.text),
      ['open ', url],
    );
  });

  testWidgets('a new link style rebuilds the spans', (tester) async {
    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    final first = linkRecognizer(tester);

    const style = TextStyle(color: Colors.red);
    await tester.pumpWidget(view(text, onLinkTap: (_) {}, linkStyle: style));
    expect(identical(linkRecognizer(tester), first), isFalse);
    expect(
      spans(tester).cast<TextSpan>().firstWhere((s) => s.text == url).style,
      style,
    );
  });

  testWidgets('a new URL list rebuilds the spans', (tester) async {
    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    final first = linkRecognizer(tester);

    // Same message, but the URL is no longer detected.
    await tester.pumpWidget(view(text, onLinkTap: (_) {}, urls: const []));
    expect(
      spans(tester).cast<TextSpan>().map((span) => span.text),
      [text],
    );

    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    expect(identical(linkRecognizer(tester), first), isFalse);
  });

  testWidgets('a new normal text style rebuilds the spans', (tester) async {
    await tester.pumpWidget(view(text, onLinkTap: (_) {}));
    final first = linkRecognizer(tester);

    const style = TextStyle(color: Colors.green);
    await tester.pumpWidget(
      view(text, onLinkTap: (_) {}, normalTextStyle: style),
    );
    expect(identical(linkRecognizer(tester), first), isFalse);
    expect(
      spans(tester).cast<TextSpan>().firstWhere((s) => s.text == 'see ').style,
      style,
    );
  });
}
