import 'package:chatview/chatview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The package strings follow the app's locale when a matching locale was
/// added, until the host picks one with `PackageStrings.setLocale`.
void main() {
  // A locale whose only real string is `today`, enough to tell them apart.
  ChatViewLocale named(String today) => ChatViewLocale(
    today: today,
    yesterday: '',
    repliedToYou: '',
    repliedBy: '',
    more: '',
    unsend: '',
    reply: '',
    replyTo: '',
    message: '',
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

  final spanish = named('Hoy');

  // PackageStrings is static, so every test starts from English and following
  // the app's locale, whatever ran before it.
  setUp(PackageStrings.reset);
  tearDown(PackageStrings.reset);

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

    await tester.pumpWidget(app(const Locale('es')));
    expect(PackageStrings.currentLocale, same(spanish));

    await tester.pumpWidget(app(const Locale('en')));
    expect(PackageStrings.currentLocale, same(ChatViewLocale.en));

    // No added locale for French: back to English, not the last match.
    await tester.pumpWidget(app(const Locale('es')));
    expect(PackageStrings.currentLocale, same(spanish));
    await tester.pumpWidget(app(const Locale('fr')));
    expect(PackageStrings.currentLocale, same(ChatViewLocale.en));
  });

  test('a region locale falls back to its language', () {
    final portuguese = named('Hoje');
    PackageStrings.addLocaleObject('pt', portuguese);

    PackageStrings.followAppLocale(const Locale('pt', 'BR'));
    expect(PackageStrings.currentLocale, same(portuguese));

    // An added region locale wins over its language.
    final brazilian = named('Hoje (BR)');
    PackageStrings.addLocaleObject('pt-BR', brazilian);
    PackageStrings.followAppLocale(const Locale('pt', 'BR'));
    expect(PackageStrings.currentLocale, same(brazilian));
  });

  test('setLocale stops following the app locale', () {
    PackageStrings.addLocaleObject('es', spanish);

    PackageStrings.setLocale('en');
    PackageStrings.followAppLocale(const Locale('es'));

    expect(PackageStrings.currentLocale, same(ChatViewLocale.en));
  });
}
