import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatview/src/widgets/common/profile_image_widget.dart';
import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _default = 'https://example.com/default.png';

Future<void> _mount(
  WidgetTester tester, {
  String? imageUrl,
  ImageType? imageType = ImageType.network,
  String defaultAvatarImage = _default,
}) =>
    tester.pumpWidget(
      MaterialApp(
        home: ProfileImageWidget(
          imageUrl: imageUrl,
          imageType: imageType,
          defaultAvatarImage: defaultAvatarImage,
          networkImageProgressIndicatorBuilder: null,
        ),
      ),
    );

/// A 1x1 transparent PNG.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

ImageProvider _provider(WidgetTester tester) =>
    tester.widget<Image>(find.byType(Image)).image;

String? _networkUrl(WidgetTester tester) => tester
    .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
    .singleOrNull
    ?.imageUrl;

/// A user with no photo shows the default avatar, not an empty box.
void main() {
  testWidgets('no photo shows the default avatar', (tester) async {
    await _mount(tester);
    expect(_networkUrl(tester), _default);
  });

  testWidgets('empty photo shows the default avatar', (tester) async {
    await _mount(tester, imageUrl: '');
    expect(_networkUrl(tester), _default);
  });

  testWidgets(
      'a URL default avatar is a network image, whatever the photo type',
      (tester) async {
    await _mount(tester, imageType: ImageType.asset);
    expect(_networkUrl(tester), _default);

    await _mount(tester, imageType: ImageType.base64);
    expect(_networkUrl(tester), _default);

    await _mount(tester, imageType: null);
    expect(_networkUrl(tester), _default);
  });

  testWidgets('an asset path default avatar loads as an asset', (tester) async {
    await _mount(tester, defaultAvatarImage: 'assets/avatar.png');
    expect(_networkUrl(tester), isNull);
    expect(_provider(tester), isA<AssetImage>());
  });

  testWidgets('a data URI default avatar loads from memory', (tester) async {
    await _mount(tester, defaultAvatarImage: 'data:image/png;base64,$_png');
    expect(_networkUrl(tester), isNull);
    expect(_provider(tester), isA<MemoryImage>());
  });

  testWidgets('an asset photo loads as an asset', (tester) async {
    await _mount(
      tester,
      imageUrl: 'assets/me.png',
      imageType: ImageType.asset,
    );
    expect(_networkUrl(tester), isNull);
    expect(_provider(tester), isA<AssetImage>());
  });

  testWidgets('a base64 photo loads from memory, bare or as a data URI',
      (tester) async {
    await _mount(tester, imageUrl: _png, imageType: ImageType.base64);
    expect(_provider(tester), isA<MemoryImage>());

    await _mount(
      tester,
      imageUrl: 'data:image/png;base64,$_png',
      imageType: ImageType.base64,
    );
    expect(_provider(tester), isA<MemoryImage>());
  });

  testWidgets('a photo is shown instead of the default avatar', (tester) async {
    await _mount(tester, imageUrl: 'https://example.com/me.png');
    expect(_networkUrl(tester), 'https://example.com/me.png');
  });

  testWidgets('shows nothing when there is no photo and no default',
      (tester) async {
    await _mount(tester, defaultAvatarImage: '');
    expect(_networkUrl(tester), isNull);
    expect(find.byType(Image), findsNothing);
  });
}
