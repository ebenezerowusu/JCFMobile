import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jcf_ui/jcf_ui.dart';

Widget host(Widget child,
        {TextDirection direction = TextDirection.ltr,
        double textScale = 1.0}) =>
    MaterialApp(
      theme: JcfTheme.light(),
      home: Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Padding(padding: const EdgeInsets.all(20), child: child),
          ),
        ),
      ),
    );

void main() {
  group('tokens', () {
    test('match the design canvas', () {
      expect(JcfColors.blue600, const Color(0xFF2E6BF0));
      expect(JcfColors.ink900, const Color(0xFF0B1B4D));
      expect(JcfColors.sky25, const Color(0xFFF7FAFF));
      expect(JcfRadii.md, 16);
      expect(JcfText.h1.fontSize, 28);
      expect(JcfText.h1.fontFamily, 'Plus Jakarta Sans');
      expect(JcfText.body.fontFamily, 'Inter');
    });

    test('legacy names point at canvas values', () {
      expect(JcfColors.skyPrimary, JcfColors.blue600);
      expect(JcfColors.inkOnLight, JcfColors.ink900);
      expect(JcfColors.pageCream, JcfColors.sky25);
    });

    test('the theme uses the canvas background and primary', () {
      final theme = JcfTheme.light();
      expect(theme.scaffoldBackgroundColor, JcfColors.sky25);
      expect(theme.colorScheme.primary, JcfColors.blue600);
    });
  });

  group('JcfButton', () {
    testWidgets('every variant renders and taps', (tester) async {
      for (final variant in JcfButtonVariant.values) {
        var taps = 0;
        await tester.pumpWidget(host(JcfButton(
            label: 'Go $variant', variant: variant, onPressed: () => taps++)));
        await tester.tap(find.text('Go $variant'));
        expect(taps, 1, reason: '$variant');
      }
    });

    testWidgets('loading cannot be tapped and says so', (tester) async {
      var taps = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
          host(JcfButton(label: 'Pay', loading: true, onPressed: () => taps++)));
      await tester.tap(find.byType(JcfButton));
      expect(taps, 0);
      expect(find.bySemanticsLabel('Pay…'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('is at least 48 high, small at least 40 visually',
        (tester) async {
      await tester.pumpWidget(host(Column(children: [
        JcfButton(label: 'Big', onPressed: () {}),
        JcfButton(
            label: 'Small',
            size: JcfButtonSize.small,
            expand: false,
            onPressed: () {}),
      ])));
      expect(tester.getSize(find.byType(JcfButton).first).height,
          greaterThanOrEqualTo(52));
      expect(tester.getSize(find.byType(JcfButton).last).height,
          greaterThanOrEqualTo(40));
    });

    testWidgets('large text does not overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(host(
          JcfButton(
              label: 'Continue with a rather long translated label',
              icon: Icons.lock,
              onPressed: () {}),
          textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('controls', () {
    testWidgets('switch toggles and exposes its state', (tester) async {
      var value = false;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(StatefulBuilder(
        builder: (context, setState) => JcfSwitch(
          value: value,
          semanticsLabel: 'Reminders',
          onChanged: (v) => setState(() => value = v),
        ),
      )));
      await tester.tap(find.byType(JcfSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(
        tester.getSemantics(find.byType(JcfSwitch)),
        matchesSemantics(
            label: 'Reminders',
            isToggled: true,
            hasToggledState: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('switch thumb sits at the end in right-to-left',
        (tester) async {
      await tester.pumpWidget(host(
          JcfSwitch(value: true, onChanged: (_) {}),
          direction: TextDirection.rtl));
      final align = tester.widget<AnimatedAlign>(find.byType(AnimatedAlign));
      expect(align.alignment, AlignmentDirectional.centerEnd);
    });

    testWidgets('segmented reports the tapped value', (tester) async {
      String? chosen;
      await tester.pumpWidget(host(JcfSegmented<String>(
        segments: const [('once', 'One time'), ('month', 'Monthly')],
        selected: 'once',
        onChanged: (v) => chosen = v,
      )));
      await tester.tap(find.text('Monthly'));
      expect(chosen, 'month');
    });

    testWidgets('chip is selectable and has a 48 tap target', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(Align(
          alignment: Alignment.topLeft,
          child: JcfChip(label: 'Farm', selected: true, onTap: () => taps++))));
      await tester.tap(find.text('Farm'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(JcfChip)).height,
          greaterThanOrEqualTo(48));
    });

    testWidgets('text field shows its error below', (tester) async {
      await tester.pumpWidget(host(const JcfTextField(
          label: 'Email', hint: 'you@example.com', errorText: 'Check this')));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Check this'), findsOneWidget);
    });
  });

  group('JcfTabBar', () {
    const items = [
      JcfTabItem(icon: Icons.home_outlined, label: 'Home'),
      JcfTabItem(icon: Icons.menu_book_outlined, label: 'Learn'),
      JcfTabItem(icon: Icons.spa_outlined, label: 'Practice'),
      JcfTabItem(icon: Icons.layers_outlined, label: 'Programs'),
      JcfTabItem(icon: Icons.menu_rounded, label: 'More'),
    ];

    testWidgets('selects a tab and marks the current one', (tester) async {
      int? picked;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        theme: JcfTheme.light(),
        home: Scaffold(
          bottomNavigationBar: JcfTabBar(
              items: items, currentIndex: 0, onSelected: (i) => picked = i),
        ),
      ));
      await tester.tap(find.text('Practice'));
      expect(picked, 2);
      expect(find.bySemanticsLabel(RegExp(r'^Home, Tab 1 of 5')),
          findsOneWidget);
      handle.dispose();
    });

    testWidgets('fits five tabs on a small phone with large text',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: JcfTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: Scaffold(
          bottomNavigationBar:
              JcfTabBar(items: items, currentIndex: 4, onSelected: (_) {}),
        ),
      ));
      expect(tester.takeException(), isNull);
    });
  });

  group('display pieces', () {
    testWidgets('badge, tile, note, card, row and bar render together',
        (tester) async {
      await tester.pumpWidget(host(SingleChildScrollView(
        child: Column(children: [
          const JcfBadge(label: 'Active', tone: JcfTone.green, dot: true),
          const JcfIconTile(icon: Icons.place, tone: JcfTone.teal),
          const JcfNote(icon: Icons.info_outline, child: Text('A note')),
          JcfCard(
            onTap: () {},
            child: const JcfListRow(
                title: 'Accra Centre', subtitle: 'East Legon', showChevron: true),
          ),
          const JcfProgressBar(value: 0.62, semanticsLabel: 'Raised'),
        ]),
      )));
      expect(tester.takeException(), isNull);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Accra Centre'), findsOneWidget);
    });
  });
}
