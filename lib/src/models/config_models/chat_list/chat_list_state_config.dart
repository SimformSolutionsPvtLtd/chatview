import '../common/state_widget_config.dart';
import '../common/state_config_base.dart';

final class ChatListStateConfig extends StateConfigBase {
  const ChatListStateConfig({
    this.noChatsWidgetConfig = const StateWidgetConfig(),
    this.noSearchChatsWidgetConfig = const StateWidgetConfig(),
    super.errorWidgetConfig = const StateWidgetConfig(),
    super.loadingWidgetConfig = const StateWidgetConfig(),
    super.onReloadButtonTap,
  });

  /// Provides configuration of error state's widget.
  final StateWidgetConfig noSearchChatsWidgetConfig;

  /// Provides configuration of no message state's widget.
  final StateWidgetConfig noChatsWidgetConfig;
}
