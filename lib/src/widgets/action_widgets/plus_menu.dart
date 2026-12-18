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

import 'package:chatview_utils/chatview_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/config_models/chat_view/message_input/overlay_action_widget.dart';

/// The row of options shown above the plus icon.
class PlusMenu extends StatelessWidget {
  const PlusMenu({
    super.key,
    required this.left,
    required this.bottom,
    required this.width,
    required this.opacity,
    required this.position,
    required this.isLeading,
    required this.backgroundColor,
    required this.options,
    required this.replyMessage,
    required this.onDismiss,
  });

  final double left;
  final double bottom;
  final double width;
  final Animation<double> opacity;
  final Animation<Offset> position;
  final bool isLeading;
  final Color backgroundColor;
  final List<OverlayActionWidget> options;
  final ReplyMessage? replyMessage;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss, // Dismiss overlay on outside tap
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned(
              left: left,
              bottom: bottom,
              width: width,
              child: FadeTransition(
                opacity: opacity,
                child: SlideTransition(
                  position: position,
                  child: Container(
                    // Overlay container with animation, shadow,
                    // and rounded corners
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((0.08 * 255).round()),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: 48,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        // The root overlay has no Scaffold to remove the screen's
                        // safe-area insets, which a horizontal list adds itself.
                        padding: EdgeInsets.zero,
                        reverse: !isLeading, // Reverse for trailing
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final option = options[index];
                          return IconButton(
                            icon: option.icon,
                            tooltip: option.label,
                            onPressed: () {
                              onDismiss();
                              option.onTap.call(replyMessage);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
