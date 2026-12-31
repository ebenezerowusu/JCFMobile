import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import 'package:jcf_mobile/features/inspiration/inspiration_detail_repository.dart'
    show InspirationNotFound;
import 'package:jcf_mobile/features/inspiration/share_card/share_card_canvas.dart';
import 'package:jcf_mobile/features/inspiration/share_card/share_card_models.dart';
import 'package:jcf_mobile/features/inspiration/share_card/share_card_renderer.dart';
import 'package:jcf_mobile/features/inspiration/share_card/share_card_screen.dart';
import 'package:jcf_mobile/l10n/app_localizations.dart';

const _cosmic = ShareCardTemplate(
  id: 'cosmic',
  name: 'Cosmic',
  recommendedTextColor: ShareCardTextColorMode.light,
  formats: [ShareCardFormat.square, ShareCardFormat.story],
  enabled: true,
);
const _dawn = ShareCardTemplate(
  id: 'dawn',
  name: 'Dawn',
  recommendedTextColor: ShareCardTextColorMode.light,
  formats: [ShareCardFormat.square],
  enabled: true,
);
const _light = ShareCardTemplate(
  id: 'light',
  name: 'Light',
  recommendedTextColor: ShareCardTextColorMode.dark,
  formats: [ShareCardFormat.square],
  enabled: true,
);

ShareCardData data({
  String? author = 'Dr. Baffour Jan',
  String? source = 'Awareness',
  String excerpt = 'Freedom begins when awareness becomes your way of living.',
  bool sharingAllowed = true,
  String website = 'www.jancosmicfoundation.org',
  List<ShareCardTemplate> templates = const [_cosmic, _dawn, _light],
  String? photoUrl,
  String defaultTemplateId = 'cosmic',
}) => ShareCardData(
  inspirationId: 'insp-1',
  slug: 'freedom-begins-with-awareness',
  shareExcerpt: excerpt,
  canonicalUrl:
      'https://www.jancosmicfoundation.org/inspirations/freedom-begins-with-awareness',
  sharingAllowed: sharingAllowed,
  defaultTemplateId: defaultTemplateId,
  templates: templates,
  websiteLabel: website,
  author: author,
  source: source,
  photoUrl: photoUrl,
);

const _photo = ShareCardTemplate(
  id: photoTemplateId,
  name: 'Photo',
  recommendedTextColor: ShareCardTextColorMode.dark,
  formats: [ShareCardFormat.square, ShareCardFormat.story],
  enabled: true,
);

ShareCardData photoData() => data(
  templates: const [_photo, _cosmic, _dawn, _light],
  photoUrl: 'https://media.example.org/inspirations/teacher.jpg',
  defaultTemplateId: photoTemplateId,
);

void usePhone(WidgetTester tester, {double width = 390, double height = 3000}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Widget harness(
  ShareCardData? value, {
  Object? error,
  Locale locale = const Locale('en'),
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
}) {
  final router = GoRouter(
    initialLocation: '/inspirations/freedom-begins-with-awareness/share-card',
    routes: [
      GoRoute(
        path: '/inspirations/:identifier/share-card',
        builder: (_, state) =>
            ShareCardScreen(identifier: state.pathParameters['identifier']!),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Placeholder()),
    ],
  );

  return ProviderScope(
    overrides: [
      shareCardDataProvider.overrideWith((ref, arg) async {
        if (error != null) throw error;
        if (value == null) return Completer<ShareCardData>().future;
        return value;
      }),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('uploaded artwork', () {
    ShareCardData fromServer(List<Map<String, dynamic>> templates) =>
        ShareCardData.fromJson({
          'id': 'insp-1',
          'slug': 'who-am-i',
          'share_excerpt': 'Be here.',
          'default_template_id': 'cosmic',
          'templates': templates,
        });

    test('a design staff added is offered in the formats it has art for', () {
      final d = fromServer([
        {
          'id': 'harmattan',
          'name': 'Harmattan',
          'recommended_text_color': 'dark',
          'formats': ['square', 'story'],
          'square_image_url': 'https://media.example.org/h-square.jpg',
          'story_image_url': null,
        },
        {
          'id': 'no-art',
          'name': 'No art',
          'formats': ['square'],
        },
      ]);
      expect(d.templates.map((t) => t.id), ['harmattan']);
      final harmattan = d.templates.single;
      expect(harmattan.formats, [ShareCardFormat.square]);
      expect(harmattan.isBuiltIn, isFalse);
      final bg = harmattan.backgroundFor(ShareCardFormat.square);
      expect(bg, isA<NetworkImage>());
      expect(
        (bg! as NetworkImage).url,
        'https://media.example.org/h-square.jpg',
      );
      expect(harmattan.backgroundFor(ShareCardFormat.story), isNull);
    });

    test('uploaded art replaces a built-in design\'s own, per format', () {
      final cosmic = fromServer([
        {
          'id': 'cosmic',
          'name': 'Cosmic',
          'formats': ['square', 'story'],
          'square_image_url': 'https://media.example.org/c.jpg',
        },
      ]).templates.single;
      expect(cosmic.backgroundFor(ShareCardFormat.square), isA<NetworkImage>());
      expect(cosmic.backgroundFor(ShareCardFormat.story), isA<AssetImage>());
      // A story for a square-only built-in comes only from an upload.
      final dawn = fromServer([
        {
          'id': 'dawn',
          'name': 'Dawn',
          'formats': ['square', 'story'],
          'story_image_url': 'https://media.example.org/d-story.jpg',
        },
      ]).templates.single;
      expect(dawn.formats, [ShareCardFormat.square, ShareCardFormat.story]);
      expect(dawn.backgroundFor(ShareCardFormat.story), isA<NetworkImage>());
      expect(dawn.backgroundFor(ShareCardFormat.square), isA<AssetImage>());
    });

    testWidgets('the composer names a staff design as staff named it', (
      tester,
    ) async {
      usePhone(tester);
      const harmattan = ShareCardTemplate(
        id: 'harmattan',
        name: 'Harmattan',
        recommendedTextColor: ShareCardTextColorMode.dark,
        formats: [ShareCardFormat.square],
        enabled: true,
        uploaded: {ShareCardFormat.square: 'https://media.example.org/h.jpg'},
      );
      await tester.pumpWidget(
        harness(data(templates: const [_cosmic, harmattan])),
      );
      await tester.pumpAndSettle();
      expect(find.text('Harmattan'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('template-harmattan')));
      await tester.pumpAndSettle();
      final canvasImage = find.descendant(
        of: find.byType(ShareCardCanvas),
        matching: find.byWidgetPredicate(
          (w) => w is Image && w.image is NetworkImage,
        ),
      );
      expect(canvasImage, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('more than five styles scroll instead of squeezing', (
      tester,
    ) async {
      usePhone(tester);
      final extra = [
        for (final id in ['a', 'b', 'c', 'd'])
          ShareCardTemplate(
            id: 'extra-$id',
            name: 'Extra $id',
            recommendedTextColor: ShareCardTextColorMode.light,
            formats: const [ShareCardFormat.square],
            enabled: true,
            uploaded: const {ShareCardFormat.square: 'https://e.org/x.jpg'},
          ),
      ];
      await tester.pumpWidget(
        harness(data(templates: [_cosmic, _dawn, ...extra])),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('share-card-styles-scroll')),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('template-extra-a'))).width,
        76,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('photo design', () {
    Map<String, dynamic> json({String? photo}) => {
      'id': 'insp-1',
      'slug': 'who-am-i',
      'share_excerpt': 'The mind begins the journey by asking, “Who am I?”',
      'author': 'Dr. Baffour Jan',
      'canonical_url':
          'https://www.jancosmicfoundation.org/inspirations/who-am-i',
      'website_label': 'jancosmicfoundation.org',
      'sharing_allowed': true,
      'default_template_id': photo == null ? 'cosmic' : 'photo',
      'templates': [
        if (photo != null)
          {
            'id': 'photo',
            'name': 'Photo',
            'recommended_text_color': 'dark',
            'formats': ['square', 'story'],
          },
        {
          'id': 'cosmic',
          'name': 'Cosmic',
          'recommended_text_color': 'light',
          'formats': ['square', 'story'],
        },
      ],
      'photo_url': photo,
    };

    test('with a photo it is offered first and chosen first', () {
      final d = ShareCardData.fromJson(
        json(photo: 'https://media.example.org/teacher.jpg'),
      );
      expect(d.photoUrl, 'https://media.example.org/teacher.jpg');
      expect(d.templates.map((t) => t.id), ['photo', 'cosmic']);
      final config = ShareCardConfiguration.defaults(d);
      expect(config.templateId, 'photo');
      expect(config.textColor, ShareCardTextColorMode.dark);
      expect(d.templateById('photo').supports(ShareCardFormat.story), isTrue);
    });

    test('without a photo the design is never offered', () {
      final row = json();
      (row['templates'] as List).insert(0, {
        'id': 'photo',
        'name': 'Photo',
        'recommended_text_color': 'dark',
        'formats': ['square'],
      });
      row['default_template_id'] = 'photo';
      final d = ShareCardData.fromJson(row);
      expect(d.photoUrl, isNull);
      expect(d.templates.map((t) => t.id), ['cosmic']);
      expect(ShareCardConfiguration.defaults(d).templateId, 'cosmic');
    });

    for (final format in ShareCardFormat.values) {
      testWidgets('draws the photo above the words (${format.name})', (
        tester,
      ) async {
        usePhone(tester);
        final d = photoData();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ShareCardCanvas(
                  data: d,
                  config: ShareCardConfiguration.defaults(
                    d,
                  ).copyWith(format: format),
                  scale: 0.3,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        // No quote marks around the words; the name in capitals below.
        final words = find.text(
          'Freedom begins when awareness becomes your way of living.',
        );
        expect(words, findsOneWidget);
        expect(find.text('DR. BAFFOUR JAN'), findsOneWidget);
        expect(find.textContaining('— '), findsNothing);
        expect(
          find.text('Jan Cosmic Foundation  ·  www.jancosmicfoundation.org'),
          findsOneWidget,
        );
        final photo = find.byWidgetPredicate(
          (w) => w is Image && w.image is NetworkImage,
        );
        expect(photo, findsOneWidget);
        expect(
          tester.getRect(photo).bottom,
          lessThan(tester.getRect(words).top),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a long excerpt still fits beside the photo', (tester) async {
      usePhone(tester);
      final d = data(
        excerpt: 'Stillness is not the absence of movement. ' * 6,
        templates: const [_photo],
        photoUrl: 'https://media.example.org/p.jpg',
        defaultTemplateId: photoTemplateId,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: ShareCardCanvas(
              data: d,
              config: ShareCardConfiguration.defaults(
                d,
              ).copyWith(textSize: ShareCardTextSize.large),
              scale: 0.3,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the composer starts on Photo and hides the text colour', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(photoData()));
      await tester.pumpAndSettle();
      expect(find.text('Photo'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('template-photo'))),
        isSemantics(isSelected: true),
      );
      await tester.ensureVisible(
        find.byKey(
          const ValueKey('share-card-more-options'),
          skipOffstage: false,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('share-card-more-options')));
      await tester.pumpAndSettle();
      expect(find.text('Text Color'), findsNothing);

      // Another style brings the colour choice back.
      await tester.tap(find.byKey(const ValueKey('template-cosmic')));
      await tester.pumpAndSettle();
      expect(find.text('Text Color'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('template registry', () {
    test('assets resolve per format and are never stretched', () {
      expect(
        _cosmic.assetFor(ShareCardFormat.square),
        endsWith('daily_inspiration_share_card_cosmic_square.webp'),
      );
      expect(
        _cosmic.assetFor(ShareCardFormat.story),
        endsWith('daily_inspiration_share_card_cosmic_story.webp'),
      );
      // Dawn has no story artwork, so it offers none rather than stretching.
      expect(_dawn.assetFor(ShareCardFormat.story), isNull);
      expect(_dawn.supports(ShareCardFormat.story), isFalse);
    });

    test('formats keep their export sizes and ratios', () {
      expect(ShareCardFormat.square.exportSize, const Size(1080, 1080));
      expect(ShareCardFormat.story.exportSize, const Size(1080, 1920));
      expect(ShareCardFormat.square.aspectRatio, 1);
      expect(ShareCardFormat.story.aspectRatio, 9 / 16);
    });

    test('defaults follow the template recommendation', () {
      final config = ShareCardConfiguration.defaults(data());
      expect(config.format, ShareCardFormat.square);
      expect(config.templateId, 'cosmic');
      expect(config.alignment, ShareCardTextAlignment.center);
      expect(config.textColor, ShareCardTextColorMode.light);
      expect(config.textSize, ShareCardTextSize.medium);
      expect(config.showLogo, isTrue);
      expect(config.matchesDefaults(data()), isTrue);
    });

    test('no source means the source switch starts off', () {
      final config = ShareCardConfiguration.defaults(
        data(author: null, source: null),
      );
      expect(config.showSource, isFalse);
    });

    test('text sizes grow with the format', () {
      for (final format in ShareCardFormat.values) {
        expect(
          ShareCardTextSize.small.quoteSize(format),
          lessThan(ShareCardTextSize.medium.quoteSize(format)),
        );
        expect(
          ShareCardTextSize.medium.quoteSize(format),
          lessThan(ShareCardTextSize.large.quoteSize(format)),
        );
      }
    });

    test('the export filename is sanitised and carries the format', () {
      final name = shareCardFileName(data(), ShareCardFormat.story);
      expect(name, startsWith('jcf_daily_inspiration_'));
      expect(name, contains('_story_'));
      expect(name, endsWith('.png'));
      expect(RegExp(r'^[A-Za-z0-9_.\-]+$').hasMatch(name), isTrue);
    });

    test('the gallery name has no extension, as the gallery adds one', () {
      final name = shareCardFileName(
        data(),
        ShareCardFormat.square,
        extension: false,
      );
      expect(name, startsWith('jcf_daily_inspiration_'));
      expect(name, isNot(contains('.')));
    });
  });

  group('canvas', () {
    testWidgets('renders excerpt, source and branding', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: Center(
              child: ShareCardCanvas(
                data: data(),
                config: ShareCardConfiguration.defaults(data()),
                scale: 0.3,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Freedom begins when awareness'),
        findsOneWidget,
      );
      expect(find.text('Jan Cosmic Foundation'), findsOneWidget);
      expect(find.text('— Dr. Baffour Jan'), findsOneWidget);
      expect(find.text('www.jancosmicfoundation.org'), findsOneWidget);
    });

    testWidgets('hidden logo, source and website leave the card clean', (
      tester,
    ) async {
      usePhone(tester);
      final d = data();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: Center(
              child: ShareCardCanvas(
                data: d,
                config: ShareCardConfiguration.defaults(d).copyWith(
                  showLogo: false,
                  showSource: false,
                  showWebsite: false,
                ),
                scale: 0.3,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('— Dr. Baffour Jan'), findsNothing);
      expect(find.text('www.jancosmicfoundation.org'), findsNothing);
      // The foundation name stays even without the graphical logo.
      expect(find.text('Jan Cosmic Foundation'), findsOneWidget);
    });

    testWidgets('a long excerpt does not overflow the card', (tester) async {
      usePhone(tester);
      final d = data(excerpt: 'Awareness is the doorway to freedom. ' * 14);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: Center(
              child: ShareCardCanvas(
                data: d,
                config: ShareCardConfiguration.defaults(
                  d,
                ).copyWith(textSize: ShareCardTextSize.large),
                scale: 0.3,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('story format keeps its 9:16 ratio', (tester) async {
      usePhone(tester);
      final d = data();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: Center(
              child: ShareCardCanvas(
                data: d,
                config: ShareCardConfiguration.defaults(
                  d,
                ).copyWith(format: ShareCardFormat.story),
                scale: 0.2,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(ShareCardCanvas));
      expect(size.width / size.height, closeTo(9 / 16, 0.01));
    });

    testWidgets('renders right-to-left without overflow', (tester) async {
      usePhone(tester);
      final d = data();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: ShareCardCanvas(
                  data: d,
                  config: ShareCardConfiguration.defaults(
                    d,
                  ).copyWith(alignment: ShareCardTextAlignment.start),
                  scale: 0.3,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('composer', () {
    Future<void> openMore(WidgetTester tester) async {
      await tester.ensureVisible(
        find.byKey(
          const ValueKey('share-card-more-options'),
          skipOffstage: false,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('share-card-more-options')));
      await tester.pumpAndSettle();
    }

    JcfSwitch switchIn(WidgetTester tester, String key) =>
        tester.widget<JcfSwitch>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(JcfSwitch),
          ),
        );

    testWidgets('shows the design controls with defaults applied', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();

      expect(find.text('Share card'), findsOneWidget);
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      expect(find.byType(JcfSegmented<ShareCardFormat>), findsOneWidget);
      expect(find.text('Square'), findsOneWidget);
      expect(find.text('Story'), findsOneWidget);
      expect(find.text('Style'), findsOneWidget);
      expect(find.text('Show logo & website'), findsOneWidget);
      expect(switchIn(tester, 'share-card-branding').value, isTrue);
      expect(find.text('Save image'), findsOneWidget);
      expect(find.byType(ShareCardCanvas), findsOneWidget);
    });

    testWidgets('style swatches are equal 54-high tiles with one ring', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();
      final sizes = [
        for (final id in ['cosmic', 'dawn', 'light'])
          tester.getSize(find.byKey(ValueKey('template-$id'))),
      ];
      expect(sizes.map((s) => s.width).toSet().length, 1);
      final selected = tester.getSemantics(
        find.byKey(const ValueKey('template-cosmic')),
      );
      expect(selected, isSemantics(isSelected: true));
    });

    testWidgets('the extras stay collapsed under More options (D-101)', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();
      expect(find.text('More options'), findsOneWidget);
      expect(find.text('Text Alignment'), findsNothing);
      expect(find.text('Show Source'), findsNothing);

      await openMore(tester);
      expect(find.text('Text Alignment'), findsOneWidget);
      expect(find.text('Text Color'), findsOneWidget);
      expect(find.text('Text Size'), findsOneWidget);
      expect(find.text('Show Source'), findsOneWidget);
      expect(find.text('Show Logo'), findsOneWidget);
    });

    testWidgets('the logo & website switch sets both', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show logo & website'));
      await tester.pumpAndSettle();
      final canvas = tester.widget<ShareCardCanvas>(
        find.byType(ShareCardCanvas),
      );
      expect(canvas.config.showLogo, isFalse);
      expect(canvas.config.showWebsite, isFalse);
    });

    testWidgets('Reset is disabled until something changes', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();

      JcfButton reset() => tester.widget<JcfButton>(
        find.byKey(const ValueKey('share-card-reset')),
      );
      expect(reset().onPressed, isNull);

      await openMore(tester);
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(reset().onPressed, isNotNull);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(reset().onPressed, isNull);
    });

    testWidgets('switching to Story drops templates without story artwork', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('template-dawn')), findsOneWidget);

      await tester.tap(find.text('Story'));
      await tester.pumpAndSettle();
      // Only Cosmic has a story background.
      expect(find.byKey(const ValueKey('template-dawn')), findsNothing);
      expect(find.byKey(const ValueKey('template-light')), findsNothing);
      expect(find.byKey(const ValueKey('template-cosmic')), findsOneWidget);
    });

    testWidgets('choosing a template that is story-less falls back on switch', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('template-dawn')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Story'));
      await tester.pumpAndSettle();

      final canvas = tester.widget<ShareCardCanvas>(
        find.byType(ShareCardCanvas),
      );
      expect(canvas.config.format, ShareCardFormat.story);
      // Never left pointing at artwork that does not exist.
      expect(canvas.config.templateId, 'cosmic');
    });

    testWidgets('the Light template switches the text to dark', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('template-light')));
      await tester.pumpAndSettle();
      final canvas = tester.widget<ShareCardCanvas>(
        find.byType(ShareCardCanvas),
      );
      expect(canvas.config.textColor, ShareCardTextColorMode.dark);
    });

    testWidgets('alignment and size controls update the preview', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data()));
      await tester.pumpAndSettle();

      await openMore(tester);
      await tester.tap(find.text('End'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Small'));
      await tester.pumpAndSettle();

      final canvas = tester.widget<ShareCardCanvas>(
        find.byType(ShareCardCanvas),
      );
      expect(canvas.config.alignment, ShareCardTextAlignment.end);
      expect(canvas.config.textSize, ShareCardTextSize.small);
    });

    testWidgets('Show Source is disabled when there is no attribution', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data(author: null, source: null)));
      await tester.pumpAndSettle();
      await openMore(tester);
      final toggle = switchIn(tester, 'share-card-show-source');
      expect(toggle.onChanged, isNull);
      expect(toggle.value, isFalse);
    });

    testWidgets('fits 320×568 at text scale 1.6', (tester) async {
      usePhone(tester, width: 320, height: 568);
      await tester.pumpWidget(harness(data(), textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await openMore(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('prohibited sharing blocks the composer', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data(sharingAllowed: false)));
      await tester.pumpAndSettle();
      expect(find.text('This inspiration cannot be shared.'), findsOneWidget);
      expect(find.byType(ShareCardCanvas), findsNothing);
      // No export actions are offered at all.
      expect(find.text('Save image'), findsNothing);
    });

    testWidgets('a removed inspiration explains itself', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        harness(null, error: const InspirationNotFound()),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('This inspiration is no longer available.'),
        findsOneWidget,
      );
    });

    testWidgets('a network error offers retry', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(null, error: Exception('offline')));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('French locale localizes the composer', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data(), locale: const Locale('fr')));
      await tester.pumpAndSettle();
      expect(find.text('Carte à partager'), findsOneWidget);
      expect(find.text('Afficher le logo et le site'), findsOneWidget);
    });

    testWidgets('renders at large text scale without overflow', (tester) async {
      usePhone(tester, height: 4200);
      await tester.pumpWidget(harness(data(), textScale: 1.6));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders right-to-left without overflow', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(harness(data(), direction: TextDirection.rtl));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
