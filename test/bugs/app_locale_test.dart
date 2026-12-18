import 'package:chatview/chatview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The package strings follow the app's locale when a matching locale was
/// added, until the host picks one with `PackageStrings.setLocale`.
void main() {
  const spanish = ChatViewLocale(
    today: 'Hoy',
    yesterday: 'Ayer',
    repliedToYou: '',
    repliedBy: '',
    more: '',
    unsend: '',
    reply: '',
    replyTo: '',
    message: 'Mensaje',
    reactionPopupTitle: '',
    photo: '',
    send: '',
    you: '',
    report: '',
    noMessage: '',
    somethingWentWrong: '',
    reload: '',
    search: '',
    now: '',
    minAgo: '',
    voice: '',
    typing: '',
    isVerb: '',
    areVerb: '',
    other: '',
    others: '',
    mute: '',
    unmute: '',
    pin: '',
    unpin: '',
    deleteChat: '',
    noChats: '',
    noSearchResults: '',
  );

  // The app stays English, which its Material localizations support; only
  // the chat's Localizations switch, like a screen in another language.
  Widget app(Locale locale) => MaterialApp(
    home: Builder(
      builder: (context) => Localizations.override(
        context: context,
        locale: locale,
        child: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [],
              scrollController: ScrollController(),
              currentUser: const ChatUser(id: '1', name: 'me'),
              otherUsers: const [],
            ),
            chatViewState: ChatViewState.noData,
            // TextField needs MaterialLocalizations, which have no es here.
            featureActiveConfig: const FeatureActiveConfig(
              enableTextField: false,
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('ChatView uses the added locale matching the app locale', (
    tester,
  ) async {
    PackageStrings.addLocaleObject('es', spanish);
    addTearDown(() => PackageStrings.followAppLocale(const Locale('en')));

    await tester.pumpWidget(app(const Locale('es')));
    expect(PackageStrings.currentLocale, same(spanish));

    await tester.pumpWidget(app(const Locale('en')));
    expect(PackageStrings.currentLocale, same(ChatViewLocale.en));

    // No added locale for French: the current one stays.
    await tester.pumpWidget(app(const Locale('fr')));
    expect(PackageStrings.currentLocale, same(ChatViewLocale.en));
  });
}
