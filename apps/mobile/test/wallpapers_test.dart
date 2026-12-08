import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/wallpapers/wallpaper_preview_screen.dart';
import 'package:jcf_mobile/features/wallpapers/wallpapers_repository.dart';
import 'package:jcf_mobile/features/wallpapers/wallpapers_screen.dart';

import 'support/phase5_harness.dart';

void main() {
  group('5.25 Wallpapers & media kit', () {
    testWidgets('a grid of wallpapers with category chips', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const WallpapersScreen(), member: null));
      await tester.pumpAndSettle();

      expect(find.text('Wallpapers & media'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('wallpaper-category-all')),
        findsOneWidget,
      );
      expect(find.text('Cosmic'), findsWidgets);
      expect(find.text('Nature'), findsOneWidget);
      for (final id in [1, 2, 3]) {
        expect(find.byKey(ValueKey('wallpaper-$id')), findsOneWidget);
      }
      expect(
        find.text(
          'Media kit: logos, centre banners and social templates for sharing '
          'JCF events — for members.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('wallpaper-category-nature')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('wallpaper-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('wallpaper-1')), findsNothing);
    });

    testWidgets('a guest is asked to sign in for the media kit (D-126)', (
      tester,
    ) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const WallpapersScreen(), member: null));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Media kit'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('media-kit-sign-in')), findsOneWidget);
      expect(find.text('Sign in to open the media kit'), findsOneWidget);
    });

    testWidgets('signed in but not a member: members only', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      h.wallpapers.mediaKitDenied = true;
      await tester.pumpWidget(h.build(const WallpapersScreen(mediaKit: true)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('media-kit-members-only')),
        findsOneWidget,
      );
    });

    testWidgets('a member opens media-kit files', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const WallpapersScreen(mediaKit: true)));
      await tester.pumpAndSettle();
      expect(find.text('JCF logo'), findsOneWidget);
      expect(find.text('Logo · 2 MB'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('media-kit-1')));
      await tester.pumpAndSettle();
      expect(h.gallery.opened, ['https://cdn.example/logo.zip']);
    });
  });

  group('5.26 Wallpaper preview', () {
    testWidgets('sizes, Save to Photos and Share', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      await tester.pumpWidget(h.build(const WallpapersScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallpaper-1')));
      await tester.pumpAndSettle();

      expect(find.byType(WallpaperPreviewScreen), findsOneWidget);
      expect(find.text('Cosmic · 1 of 3'), findsOneWidget);
      expect(
        find.text("Set it as your wallpaper from your phone's Photos app."),
        findsOneWidget,
      );
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('Tablet'), findsOneWidget);
      expect(find.text('Desktop'), findsOneWidget);

      await tester.tap(find.text('Tablet'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallpaper-save')));
      await tester.pumpAndSettle();
      expect(h.gallery.saved.single.$1, 'https://cdn.example/w1-tablet.jpg');
      expect(h.gallery.saved.single.$2, 'jcf-wallpaper-1-tablet');
      expect(find.text('Saved to your photos'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('wallpaper-share')));
      await tester.pumpAndSettle();
      expect(h.gallery.shared, ['https://cdn.example/w1-tablet.jpg']);

      // Swipe to the next: one size only, so no size choice.
      await tester.drag(
        find.byKey(const ValueKey('wallpaper-pages')),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cosmic · 2 of 3'), findsOneWidget);
      expect(find.byKey(const ValueKey('wallpaper-sizes')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('wallpaper-close')));
      await tester.pumpAndSettle();
      expect(find.byType(WallpaperPreviewScreen), findsNothing);
    });

    testWidgets('a refused photo permission says so', (tester) async {
      phone(tester);
      final h = Phase5Harness();
      h.gallery.result = GallerySaveResult.denied;
      await tester.pumpWidget(h.build(const WallpapersScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallpaper-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallpaper-save')));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Saved to your photos'), findsNothing);
    });
  });

  group('small screen at 1.6× text', () {
    testWidgets('grid, media kit and preview', (tester) async {
      phone(tester, width: 320, height: 568);
      final h = Phase5Harness();
      await tester.pumpWidget(
        h.build(const WallpapersScreen(), textScale: 1.6),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Media kit'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Wallpapers'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallpaper-1')));
      await tester.pumpAndSettle();
      expect(find.byType(WallpaperPreviewScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
