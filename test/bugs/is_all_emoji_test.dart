import 'package:chatview/src/extensions/extensions.dart';
import 'package:flutter_test/flutter_test.dart';

/// `isAllEmoji` must stop at the first character that is not an emoji, and
/// must treat emojis made of several code points as emojis.
void main() {
  group('isAllEmoji', () {
    test('plain text is not all emoji', () {
      expect('hello'.isAllEmoji, isFalse);
    });

    test('non-Latin text is not all emoji', () {
      expect('你好'.isAllEmoji, isFalse);
      expect('مرحبا'.isAllEmoji, isFalse);
      expect('1'.isAllEmoji, isFalse);
      expect('1️⃣'.isAllEmoji, isTrue); // keycap
    });

    test('single code point emojis are all emoji', () {
      expect('😀😀'.isAllEmoji, isTrue);
    });

    test('text mixed with an emoji is not all emoji', () {
      expect('a😀'.isAllEmoji, isFalse);
      expect('😀a'.isAllEmoji, isFalse);
    });

    test('empty text is not all emoji', () {
      expect(''.isAllEmoji, isFalse);
      expect(''.isOutsideBubbleEmoji(null), isFalse);
    });

    test('emojis made of several code points are all emoji', () {
      expect('❤️'.isAllEmoji, isTrue); // heart + variation selector
      expect('🇮🇳'.isAllEmoji, isTrue); // flag
      expect('👨‍👩‍👧'.isAllEmoji, isTrue); // zero width joiner family
    });

    test('a very long text answers from its first character', () {
      final text = 'x' * 20000;
      final sw = Stopwatch()..start();
      for (var i = 0; i < 1000; i++) {
        expect(text.isAllEmoji, isFalse);
      }
      // 1000 calls over 20,000 characters: walking each one would take
      // seconds, stopping at the first takes milliseconds.
      expect(sw.elapsedMilliseconds, lessThan(500));
    });
  });

  group('isOutsideBubbleEmoji', () {
    test('respects the maximum number of emojis', () {
      expect('😀😀'.isOutsideBubbleEmoji(null), isTrue);
      expect('😀😀'.isOutsideBubbleEmoji(2), isTrue);
      expect('😀😀😀'.isOutsideBubbleEmoji(2), isFalse);
    });

    test('text is never outside the bubble', () {
      expect('hello'.isOutsideBubbleEmoji(null), isFalse);
      expect('hello'.isOutsideBubbleEmoji(3), isFalse);
    });
  });
}
