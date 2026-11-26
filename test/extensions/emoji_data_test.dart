import 'package:chatview/src/extensions/extensions.dart';
import 'package:chatview/src/utils/emoji_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// Covers the const emoji set behind `String.isAllEmoji`: the helpers, the
/// text shapes the chat bubble sees, and the outside-the-bubble limit.
void main() {
  group('EmojiData.stripVariationSelector', () {
    test('removes U+FE0F', () {
      expect(EmojiData.stripVariationSelector('❤️'), '❤');
    });

    test('removes every U+FE0F, wherever it is', () {
      expect(EmojiData.stripVariationSelector('️a️b️'), 'ab');
    });

    test('leaves other text and the zero width joiner alone', () {
      expect(EmojiData.stripVariationSelector('hello'), 'hello');
      expect(EmojiData.stripVariationSelector('👨‍👩'), '👨‍👩');
      expect(EmojiData.stripVariationSelector(''), '');
    });
  });

  group('EmojiData.isKnown', () {
    test('finds common emojis across categories', () {
      for (final e in ['😀', '😂', '👍', '🔥', '🎉', '🍕', '🚗', '🐶', '💯']) {
        expect(EmojiData.isKnown(e), isTrue, reason: e);
      }
    });

    test('the variation selector does not change the answer', () {
      expect(EmojiData.isKnown('❤'), isTrue);
      expect(EmojiData.isKnown('❤️'), isTrue);
      expect(EmojiData.isKnown('☺'), isTrue);
      expect(EmojiData.isKnown('☺️'), isTrue);
    });

    test('knows flags, keycaps and joined sequences', () {
      expect(EmojiData.isKnown('🇮🇳'), isTrue);
      expect(EmojiData.isKnown('🇺🇸'), isTrue);
      expect(EmojiData.isKnown('1️⃣'), isTrue);
      expect(EmojiData.isKnown('#️⃣'), isTrue);
      expect(EmojiData.isKnown('👨‍👩‍👧'), isTrue);
    });

    test('rejects letters, digits, punctuation and spaces', () {
      for (final t in ['a', 'Z', '1', '0', '!', '.', ' ', '\n', '\t', '#']) {
        expect(EmojiData.isKnown(t), isFalse, reason: t.codeUnits.toString());
      }
    });

    test('rejects text in other scripts', () {
      for (final t in ['你', '好', 'م', 'ह', 'я', 'α', 'א', 'ก', '한', 'é']) {
        expect(EmojiData.isKnown(t), isFalse, reason: t);
      }
    });

    test('rejects the empty string and a lone variation selector', () {
      expect(EmojiData.isKnown(''), isFalse);
      expect(EmojiData.isKnown('️'), isFalse);
    });

    test('rejects an emoji followed by extra text', () {
      expect(EmojiData.isKnown('😀a'), isFalse);
      // Two emojis are not one glyph.
      expect(EmojiData.isKnown('😀😀'), isFalse);
    });
  });

  group('isAllEmoji', () {
    test('true for emoji-only text of every shape', () {
      const cases = {
        'one emoji': '😀',
        'repeated emojis': '😀😂👍🔥',
        'with variation selector': '❤️',
        'bare symbol': '❤',
        'flag': '🇮🇳',
        'two flags': '🇮🇳🇺🇸',
        'keycap': '1️⃣',
        'family (zero width joiner)': '👨‍👩‍👧',
        'mixed shapes': '😀❤️🇮🇳👨‍👩‍👧1️⃣',
        'copyright sign': '©️',
      };
      cases.forEach((name, text) {
        expect(text.isAllEmoji, isTrue, reason: name);
      });
    });

    test('false for English text', () {
      for (final t in ['hello', 'Hello World', 'a', 'OK', 'ok!', '']) {
        expect(t.isAllEmoji, isFalse, reason: t);
      }
    });

    test('false for non-Latin scripts', () {
      const samples = {
        'Chinese': '你好',
        'Japanese': 'こんにちは',
        'Korean': '안녕하세요',
        'Arabic': 'مرحبا',
        'Hebrew': 'שלום',
        'Hindi': 'नमस्ते',
        'Gujarati': 'નમસ્તે',
        'Thai': 'สวัสดี',
        'Russian': 'привет',
        'Greek': 'γειά',
        'Accented Latin': 'café',
      };
      samples.forEach((name, text) {
        expect(text.isAllEmoji, isFalse, reason: name);
      });
    });

    test('false for non-Latin text with an emoji in it', () {
      expect('你好😀'.isAllEmoji, isFalse);
      expect('😀你好'.isAllEmoji, isFalse);
      expect('مرحبا ❤️'.isAllEmoji, isFalse);
    });

    test('false for digits, punctuation and symbols that are not emoji', () {
      for (final t in ['1', '123', '#', '*', '!', '...', '?!', '+', '₹']) {
        expect(t.isAllEmoji, isFalse, reason: t);
      }
    });

    test('false when whitespace is present, even between emojis', () {
      expect('😀 😀'.isAllEmoji, isFalse);
      expect('😀\n😀'.isAllEmoji, isFalse);
      expect('😀\t'.isAllEmoji, isFalse);
      expect(' '.isAllEmoji, isFalse);
    });

    test('false when an emoji is mixed with text anywhere', () {
      expect('a😀'.isAllEmoji, isFalse);
      expect('😀a'.isAllEmoji, isFalse);
      expect('😀a😀'.isAllEmoji, isFalse);
      expect('😀😀😀!'.isAllEmoji, isFalse);
    });

    test('a bare zero width joiner or selector is not an emoji', () {
      expect('‍'.isAllEmoji, isFalse);
      expect('️'.isAllEmoji, isFalse);
    });

    test('a long emoji-only message is all emoji', () {
      expect(('😀' * 5000).isAllEmoji, isTrue);
    });

    test('a long message ending in text is not all emoji', () {
      expect(('😀' * 5000 + 'x').isAllEmoji, isFalse);
    });

    test('first call with non-Latin text is quick (no data decode)', () {
      // The shared set is a compile-time constant, so the first message with
      // no Latin letters must not stall on loading emoji data.
      final sw = Stopwatch()..start();
      expect('你好'.isAllEmoji, isFalse);
      expect(sw.elapsedMilliseconds, lessThan(250));
    });

    test('long non-Latin text answers from its first character', () {
      final text = '你' * 20000;
      final sw = Stopwatch()..start();
      for (var i = 0; i < 1000; i++) {
        expect(text.isAllEmoji, isFalse);
      }
      expect(sw.elapsedMilliseconds, lessThan(500));
    });
  });

  group('isOutsideBubbleEmoji', () {
    test('no limit when null', () {
      expect(('😀' * 50).isOutsideBubbleEmoji(null), isTrue);
    });

    test('allowed up to the limit, not past it', () {
      expect('😀😀'.isOutsideBubbleEmoji(2), isTrue);
      expect('😀😀😀'.isOutsideBubbleEmoji(2), isFalse);
      expect('😀'.isOutsideBubbleEmoji(1), isTrue);
      expect('😀😀'.isOutsideBubbleEmoji(1), isFalse);
    });

    test('counts what the user sees, not code units', () {
      expect('👨‍👩‍👧'.isOutsideBubbleEmoji(1), isTrue); // one family
      expect('🇮🇳'.isOutsideBubbleEmoji(1), isTrue); // one flag
      expect('1️⃣'.isOutsideBubbleEmoji(1), isTrue); // one keycap
      expect('❤️'.isOutsideBubbleEmoji(1), isTrue); // one heart
      expect('❤️❤️'.isOutsideBubbleEmoji(1), isFalse);
    });

    test('a limit of zero allows no emoji', () {
      expect('😀'.isOutsideBubbleEmoji(0), isFalse);
    });

    test('text is never outside the bubble, whatever the limit', () {
      expect('hello'.isOutsideBubbleEmoji(null), isFalse);
      expect('hello'.isOutsideBubbleEmoji(100), isFalse);
      expect('你好'.isOutsideBubbleEmoji(null), isFalse);
      expect('😀 😀'.isOutsideBubbleEmoji(null), isFalse);
      expect('😀a'.isOutsideBubbleEmoji(10), isFalse);
    });
  });
}
