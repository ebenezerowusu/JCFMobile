import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/brand.dart';
import '../../l10n/app_localizations.dart';
import 'programs_repository.dart';
import 'registration_models.dart';
import 'registration_services.dart';
import 'registration_widgets.dart';

/// QR programme ID cards (design 7.23): one per person, swipeable, read
/// offline from the device and bright enough to scan at the gate. Each QR
/// holds the person's code (JCF-2026-00142-2). The booker holds every card
/// (D-199).
class RegistrationCardsScreen extends ConsumerStatefulWidget {
  const RegistrationCardsScreen({
    super.key,
    required this.reference,
    this.person,
  });

  final String reference;

  /// The participant position to open on (1-based).
  final int? person;

  @override
  ConsumerState<RegistrationCardsScreen> createState() =>
      _RegistrationCardsScreenState();
}

enum _Source { loading, network, cache, failed }

class _RegistrationCardsScreenState
    extends ConsumerState<RegistrationCardsScreen> {
  late final CardBrightness _brightness = ref.read(cardBrightnessProvider);
  PageController? _pages;
  RegistrationDetail? _detail;
  _Source _source = _Source.loading;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _brightness.raise();
    _load();
  }

  @override
  void dispose() {
    _brightness.restore();
    _pages?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final cache = ref.read(registrationCardCacheProvider);
    // The saved cards first, so the gate never waits on the network.
    try {
      final saved = await cache.read(widget.reference);
      if (saved != null && mounted) {
        _show(RegistrationDetail.fromJson(saved), _Source.cache);
      }
    } catch (_) {}
    try {
      final fresh = await ref
          .read(programsRepositoryProvider)
          .registration(widget.reference);
      if (fresh.isConfirmed) {
        try {
          await cache.write(widget.reference, fresh.json);
        } catch (_) {}
      }
      if (mounted) _show(fresh, _Source.network);
    } catch (_) {
      if (mounted && _detail == null) setState(() => _source = _Source.failed);
    }
  }

  void _show(RegistrationDetail detail, _Source source) {
    if (_pages == null) {
      final start = widget.person == null
          ? 0
          : detail.participants
                .indexWhere((p) => p.position == widget.person)
                .clamp(0, detail.participants.length);
      _index = start;
      _pages = PageController(initialPage: start);
    }
    setState(() {
      _detail = detail;
      _source = source;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final detail = _detail;
    final people = detail?.participants ?? const <RegistrationParticipant>[];
    final showCards = detail != null && detail.isConfirmed && people.isNotEmpty;

    return Scaffold(
      backgroundColor: JcfColors.ink900,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  JcfIconButton(
                    icon: Icons.close_rounded,
                    tooltip: t.closeLabel,
                    onDark: true,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(registrationRoute(widget.reference)),
                  ),
                  Expanded(
                    child: Text(
                      showCards
                          ? t.regCardOf(_index + 1, people.length)
                          : t.regQrCards,
                      textAlign: TextAlign.center,
                      style: JcfText.body.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: JcfSpacing.minTap),
                ],
              ),
            ),
            Expanded(
              child: switch (_source) {
                _Source.loading when detail == null => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                _Source.failed => _Message(
                  icon: Icons.wifi_off_rounded,
                  text: t.regCardsOfflineNone,
                ),
                _ when !showCards => _Message(
                  icon: Icons.qr_code_2_rounded,
                  text: t.regCardsNotYet,
                ),
                _ => PageView.builder(
                  key: const ValueKey('cards'),
                  controller: _pages,
                  itemCount: people.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                    child: _IdCard(detail: detail, person: people[i]),
                  ),
                ),
              },
            ),
            if (showCards && people.length > 1)
              _Dots(count: people.length, index: _index),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Text(
                _source == _Source.cache
                    ? t.regCardsShowingSaved
                    : t.regCardsFooter,
                textAlign: TextAlign.center,
                style: JcfText.meta.copyWith(color: JcfColors.sky300),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdCard extends StatelessWidget {
  const _IdCard({required this.detail, required this.person});

  final RegistrationDetail detail;
  final RegistrationParticipant person;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = detail.program;
    final meta = [
      person.code,
      if (p.startsOn != null) shortDay(context, p.startsOn!),
    ].join(' · ');
    return Container(
      key: ValueKey('card-${person.code}'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 60,
            offset: Offset(0, 30),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [JcfColors.cosmic900, JcfColors.cosmic600],
              ),
            ),
            child: Row(
              children: [
                const ExcludeSemantics(child: JcfLogo(size: 40, onDark: true)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.regIdCardEyebrow,
                        style: JcfText.eyebrow.copyWith(
                          color: JcfColors.sky300,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.title,
                        style: JcfText.body.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Semantics(
                  image: true,
                  label: t.regQrFor(person.fullName),
                  child: ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: JcfColors.line),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        key: ValueKey('qr-${person.code}'),
                        data: person.code,
                        size: 176,
                        padding: EdgeInsets.zero,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: JcfColors.ink900,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: JcfColors.ink900,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  person.fullName,
                  textAlign: TextAlign.center,
                  style: JcfText.h2.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (detail.tierName.isNotEmpty)
                      JcfBadge(label: detail.tierName),
                    for (final addon in person.addons)
                      JcfBadge(label: addon, tone: JcfTone.green),
                    if (person.checkedIn)
                      JcfBadge(
                        label: t.regCheckedIn,
                        tone: JcfTone.green,
                        dot: true,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(meta, textAlign: TextAlign.center, style: JcfText.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: JcfColors.sky300),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: JcfText.body.copyWith(color: Colors.white),
          ),
        ],
      ),
    ),
  );
}
