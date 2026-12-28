/*
 * Copyright (c) 2022 Simform Solutions
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */
import 'package:flutter/widgets.dart'
    show BorderRadius, Color, Curve, Curves, Radius;

const String imageUrlRegExpression =
    r'(http(s?):)([/|.|\w|\s|-])*\.(?:jpg|gif|png|jpeg)';
const String dateFormat = 'yyyy-MM-dd';
const String couldNotLaunch = 'Could not launch';
const String heart = '\u{2764}';
const String faceWithTears = '\u{1F602}';
const String disappointedFace = '\u{1F625}';
const String angryFace = '\u{1F621}';
const String astonishedFace = '\u{1F632}';
const String thumbsUp = '\u{1F44D}';

/// The height the built-in text field keeps on a short screen: one line beside
/// the send button.
const double minTextFieldHeight = 48;

/// The height kept for a custom text field on a short screen. It is more than
/// [minTextFieldHeight], as a custom one usually has padding around it.
const double minCustomTextFieldHeight = 72;

/// A custom preview above the built-in text field may always be this tall, even
/// if a short screen has less room and it has to scroll.
const double minCustomPreviewMaxHeight = 160;

const double bottomPadding1 = 10;
const double bottomPadding2 = 22;
const double bottomPadding3 = 12;
const double bottomPadding4 = 6;
const double leftPadding = 9;
const double maxWidth = 350;
const int opacity = 18;
const double verticalPadding = 4;
const double leftPadding2 = 5;
const double horizontalPadding = 6;
const double replyBorderRadius1 = 30;
const double replyBorderRadius2 = 18;
const double imageBubbleBorderRadius = 14;
const double messageGroupCornerRadiusFactor = 0.3;
const double messageGroupDefaultSpacing = 2;
const double avatarDefaultPaddingLeft = 6;
const double avatarDefaultPaddingRight = 4;
const double leftPadding3 = 12;
const BorderRadius textFieldBorderRadius = BorderRadius.all(
  Radius.circular(27),
);
const String defaultChatSeparatorDatePattern = 'MMM dd, yyyy';
const Color primaryColor = Color(0xffEE5366);
const String defaultDateFormat = 'dd/MM/yyyy';
const double userAvatarRadius = 24;
const double loadMoreCircularProgressIndicatorSize = 36;

/// Logical pixels the messages slide left to reveal their time.
///
/// This is a fixed 120px, not a fraction (0.2) of the list width, so the
/// reveal feels the same on phones, tablets and the web.
///
/// The time label fades in over the same distance, and the drag stops here.
///
/// Example: after a 60px drag the messages have moved 60px and the label is
/// at 50% opacity. At 120px the label is fully visible.
const double timeRevealDistance = 120;

/// How long the messages take to slide back after the finger lifts.
const Duration timeRevealSnapBackDuration = Duration(milliseconds: 200);

const String httpScheme = 'http';
const String httpsScheme = 'https';

/// Diameter of the sending-status indicator circle.
const double slideOutDotSize = 6;

/// Default color of the sending-status indicator (dot / text / clock-tick)
/// when no explicit color is provided.
const Color sendingIndicatorDefaultColor = Color(0xFF666f79);

/// Duration of the sending-to-sent indicator animation.
const Duration sendingAnimationDuration = Duration(milliseconds: 400);

/// Curve of the sending-to-sent indicator animation.
const Curve sendingAnimationCurve = Curves.easeOut;

/// Size of the clock/tick icon for the WhatsApp-style sending indicator.
const double clockToTickIconSize = 14;

/// Horizontal padding around the clock/tick icon.
const double clockToTickIconPadding = 2;

/// Duration of the "Seen" receipt reveal (fade + slide + expand) shown below
/// the last outgoing bubble once it is read.
const Duration seenAppearanceAnimationDuration = Duration(milliseconds: 300);

/// Curve of the "Seen" receipt reveal animation.
const Curve seenAppearanceAnimationCurve = Curves.easeOutCubic;

/// Regular expression to identify URLs in a text.
const String urlRegex =
    r'((https?://)?(www\.)?[a-zA-Z0-9@:%._\+~#=]{2,256}\.[a-z]{2,6}\b'
    r'([-a-zA-Z0-9@:%_\+.~#?&//=]*))';

const suggestionListAnimationDuration = Duration(milliseconds: 200);

/// Duration for the text field send/action button and leading icon
/// switch animations.
const textFieldActionAnimationDuration = Duration(milliseconds: 200);
