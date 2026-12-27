import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../core/remote_image.dart';
import '../../l10n/app_localizations.dart';
import 'centre_finder_controller.dart';
import 'centre_finder_screen.dart' show centreFallbackImage;
import 'centre_models.dart';
import 'centre_services.dart';

/// The finder's map view (design 14.1) without a map SDK (D-272): the
/// centres with a pin are placed by their coordinates on a plain,
/// schematic background, with "You are here" after "Near me". Each pin is a
/// 48-pixel button; the selected centre shows in a card with Open. Street
/// maps and directions are the map app's job (14.8).
class CentreMapView extends StatelessWidget {
  const CentreMapView({
    super.key,
    required this.centres,
    required this.origin,
    required this.selectedId,
    required this.onSelect,
    required this.onOpen,
  });

  final List<Centre> centres;
  final LatLng? origin;
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Centre> onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final pinned = centres.where((c) => c.hasCoordinates).toList();
    final selected =
        centres.where((c) => c.id == selectedId).firstOrNull ??
        (pinned.isNotEmpty ? pinned.first : null);

    return LayoutBuilder(
      builder: (context, box) {
        // Equirectangular projection into the box, with a margin for the
        // pins and the card. Longitude is scaled by cos(latitude) so
        // distances look right near the equator and far from it.
        final points = <(double, double)>[
          for (final c in pinned) (c.latitude!, c.longitude!),
          if (origin != null) (origin!.latitude, origin!.longitude),
        ];
        final minLat = points.isEmpty
            ? 0.0
            : points.map((p) => p.$1).reduce(math.min);
        final maxLat = points.isEmpty
            ? 0.0
            : points.map((p) => p.$1).reduce(math.max);
        final minLng = points.isEmpty
            ? 0.0
            : points.map((p) => p.$2).reduce(math.min);
        final maxLng = points.isEmpty
            ? 0.0
            : points.map((p) => p.$2).reduce(math.max);
        final midLat = (minLat + maxLat) / 2 * math.pi / 180;
        final spanX = math.max((maxLng - minLng) * math.cos(midLat), 0.02);
        final spanY = math.max(maxLat - minLat, 0.02);
        const margin = 40.0;
        final cardSpace = selected == null ? 0.0 : 150.0;
        final w = math.max(box.maxWidth - 2 * margin, 1.0);
        final h = math.max(box.maxHeight - 2 * margin - cardSpace, 1.0);
        final scale = math.min(w / spanX, h / spanY);
        Offset at(double lat, double lng) {
          final x = (lng - minLng) * math.cos(midLat) * scale;
          final y = (maxLat - lat) * scale;
          final offsetX = (w - spanX * scale) / 2;
          final offsetY = (h - spanY * scale) / 2;
          return Offset(margin + offsetX + x, margin + offsetY + y);
        }

        return Stack(
          children: [
            const Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(painter: _MapBackdropPainter()),
              ),
            ),
            if (origin != null)
              _pinAt(
                at(origin!.latitude, origin!.longitude),
                Semantics(
                  label: t.centresYouAreHere,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: JcfColors.blue600,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ),
            for (final c in pinned)
              _pinAt(
                at(c.latitude!, c.longitude!),
                Semantics(
                  button: true,
                  selected: c.id == selected?.id,
                  label: c.name,
                  excludeSemantics: true,
                  child: InkResponse(
                    key: ValueKey('map-pin-${c.id}'),
                    onTap: () => onSelect(c.id),
                    radius: 24,
                    child: SizedBox(
                      width: JcfSpacing.minTap,
                      height: JcfSpacing.minTap,
                      child: Icon(
                        Icons.location_on_rounded,
                        size: c.id == selected?.id ? 40 : 32,
                        color: c.id == selected?.id
                            ? JcfColors.blue600
                            : JcfColors.cosmic800,
                      ),
                    ),
                  ),
                ),
              ),
            if (pinned.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    t.centresMapNoPins,
                    textAlign: TextAlign.center,
                    style: JcfText.small,
                  ),
                ),
              ),
            if (selected != null)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 16,
                child: _SelectedCard(
                  centre: selected,
                  onOpen: () => onOpen(selected),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _pinAt(Offset p, Widget child) => Positioned(
    left: p.dx - JcfSpacing.minTap / 2,
    top: p.dy - JcfSpacing.minTap / 2,
    width: JcfSpacing.minTap,
    height: JcfSpacing.minTap,
    child: Center(child: child),
  );
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.centre, required this.onOpen});

  final Centre centre;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final meta = [
      if (centre.placeLine.isNotEmpty) centre.placeLine,
      if (centre.distanceKm != null)
        t.centresKmAway(distanceNumber(locale, centre.distanceKm!)),
    ].join(' · ');
    final next = centre.serviceTimes.isEmpty
        ? null
        : centre.serviceTimes.reduce(
            (a, b) =>
                (a.nextStartsAt ?? DateTime(9999)).isBefore(
                  b.nextStartsAt ?? DateTime(9999),
                )
                ? a
                : b,
          );
    return JcfCard(
      key: const ValueKey('map-selected'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(JcfRadii.sm),
            child: RemoteImage(
              url: centre.imageUrl,
              asset: centreFallbackImage,
              width: 52,
              height: 52,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(centre.name, style: JcfText.title),
                if (meta.isNotEmpty) Text(meta, style: JcfText.meta),
                if (next?.nextStartsAt != null)
                  Text(
                    t.centresNext(
                      next!.title,
                      nextWhen(locale, next.nextStartsAt!),
                    ),
                    style: JcfText.small,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          JcfButton(
            label: t.centresOpen,
            variant: JcfButtonVariant.soft,
            size: JcfButtonSize.small,
            expand: false,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// A calm, generic "map" backdrop: land, water and a few roads.
class _MapBackdropPainter extends CustomPainter {
  const _MapBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE9EFE6),
    );
    final water = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.66,
        size.width * 0.45,
        size.height * 0.78,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(water, Paint()..color = const Color(0xFFCFE3F5));
    final road = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;
    for (final (a, b, width) in [
      (const Offset(-0.05, 0.3), const Offset(1.05, 0.5), 12.0),
      (const Offset(0.3, -0.05), const Offset(0.55, 1.05), 10.0),
      (const Offset(-0.05, 0.58), const Offset(1.05, 0.4), 7.0),
      (const Offset(0.78, -0.05), const Offset(0.68, 0.72), 6.0),
    ]) {
      canvas.drawLine(
        Offset(a.dx * size.width, a.dy * size.height),
        Offset(b.dx * size.width, b.dy * size.height),
        road..strokeWidth = width,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
