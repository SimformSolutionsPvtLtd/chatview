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

export 'package:audio_waveforms/audio_waveforms.dart'
    show
        AndroidEncoder,
        AndroidEncoderSettings,
        IosEncoder,
        IosEncoderSetting,
        PlayerWaveStyle,
        RecorderSettings,
        WaveStyle;
export 'package:chatview_utils/chatview_utils.dart'
    hide
        AutoAnimateItemExtractor,
        AutoAnimateSliverListController,
        ChatRoomTypeExtension,
        Defaulted,
        MuteStatusExtension,
        Omit,
        PinStatusExtension,
        UserActiveStatusExtension;
export 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

export 'src/extensions/extensions.dart' show MessageTypes;
export 'src/models/models.dart';
export 'src/utils/chat_view_locale.dart';
export 'src/utils/package_strings.dart';
export 'src/values/enumeration.dart'
    hide
        ChatBodySlot,
        ChatViewStateType,
        MessageListItem,
        MessageStatusExtension;
export 'src/values/typedefs.dart' hide MessageTimeline, SwipeToSeeTimeBuilder;
export 'src/widgets/action_widgets/camera_action_button.dart';
export 'src/widgets/action_widgets/emoji_picker_action_button.dart';
export 'src/widgets/action_widgets/gallery_action_button.dart';
export 'src/widgets/action_widgets/overlay_action_button.dart';
export 'src/widgets/action_widgets/text_field_action_button.dart';
export 'src/widgets/chat_list/chatlist.dart';
export 'src/widgets/chat_view.dart';
export 'src/widgets/common/chat_view_appbar.dart';
export 'src/widgets/message_input/edit_message_view.dart';
