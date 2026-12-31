import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../../../core/brand.dart';
import 'share_card_models.dart';

const _lightText = Color(0xFFFFFDF7);
const _darkText = Color(0xFF102454);
const _gold = Color(0xFFE9A33A);

/// The share card itself.
///
/// One widget draws both the on-screen preview and the exported PNG: the
/// preview is this canvas scaled down, so what the user sees is exactly
/// what is written to the file. All measurements are in export pixels and
/// scaled by [scale].
class ShareCardCanvas extends StatelessWidget {
  const ShareCardCanvas({
    super.key,
    required this.data,
    required this.config,
    required this.scale,
  });

  final ShareCardData data;
  final ShareCardConfiguration config;

  /// 1.0 renders at full export size (e.g. 1080pt); the preview passes a
  /// fraction of that.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = config.format.exportSize;
    final template = data.templateById(config.templateId);
    final background = template.backgroundFor(config.format);
    final light = config.textColor == ShareCardTextColorMode.light;
    final textColor = light ? _lightText : _darkText;

    // Safe insets per format, kept clear of social-platform overlays.
    final EdgeInsets padding = config.format == ShareCardFormat.square
        ? const EdgeInsets.all(88)
        : const EdgeInsets.fromLTRB(80, 210, 80, 290);

    return SizedBox(
      width: size.width * scale,
      height: size.height * scale,
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: template.isPhoto && data.photoUrl != null
              ? _PhotoCard(data: data, config: config)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (background != null)
                      Image(
                        image: background,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        // A missing background must not block export.
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFF102454)),
                      )
                    else
                      const ColoredBox(color: Color(0xFF102454)),

                    // Deterministic contrast plate from template metadata rather
                    // than per-pixel analysis.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: light
                              ? const [Color(0x40061236), Color(0xA6061236)]
                              : const [Color(0x26FFFFFF), Color(0x73FFFFFF)],
                        ),
                      ),
                    ),

                    Padding(
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: config.alignment.crossAxis,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (config.showLogo) ...[
                            // The official logo, never recoloured or cropped.
                            JcfLogo(size: 132),
                            const SizedBox(height: 44),
                          ],
                          Flexible(
                            child: Text(
                              '“${data.shareExcerpt}”',
                              textAlign: config.alignment.textAlign,
                              maxLines: config.format == ShareCardFormat.square
                                  ? 8
                                  : 10,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textColor,
                                fontFamily: JcfTypography.bodyFamily,
                                fontSize: config.textSize.quoteSize(
                                  config.format,
                                ),
                                height: 1.34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (config.showSource && data.hasSource) ...[
                            const SizedBox(height: 28),
                            Text(
                              '— ${data.sourceLabel}',
                              textAlign: config.alignment.textAlign,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: light ? _gold : const Color(0xFFB07714),
                                fontFamily: JcfTypography.bodyFamily,
                                fontSize: 38,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 56),
                          // The foundation name stays even when the graphical logo
                          // is hidden, per brand policy.
                          Text(
                            'Jan Cosmic Foundation',
                            textAlign: config.alignment.textAlign,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: JcfTypography.bodyFamily,
                              fontSize: 36,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (config.showWebsite &&
                              data.websiteLabel.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              data.websiteLabel,
                              textAlign: config.alignment.textAlign,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: light
                                    ? const Color(0xFFB9C9F5)
                                    : const Color(0xFF667085),
                                fontFamily: JcfTypography.bodyFamily,
                                fontSize: 28,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

const _photoInk = Color(0xFF1B1B1F);
const _photoMuted = Color(0xFF7A7F8C);

/// The photo design: the inspiration's photo above a white band holding the
/// words and who said them, the way the Foundation's own posts look. The
/// band grows with a long excerpt and the photo gives up the room. Text is
/// always dark on white, so the text-colour choice does not apply here.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.data, required this.config});

  final ShareCardData data;
  final ShareCardConfiguration config;

  @override
  Widget build(BuildContext context) {
    final story = config.format == ShareCardFormat.story;
    final size = config.format.exportSize;
    final quoteSize = config.textSize.photoQuoteSize(config.format);
    final branded =
        config.showLogo || (config.showWebsite && data.websiteLabel.isNotEmpty);

    return ColoredBox(
      color: JcfColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image(
              image: shareCardPhoto(data.photoUrl!),
              fit: BoxFit.cover,
              // Faces sit in the upper part of most portraits.
              alignment: const Alignment(0, -0.35),
              excludeFromSemantics: true,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Color(0xFF102454)),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height * (story ? 0.36 : 0.34),
              maxHeight: size.height * (story ? 0.56 : 0.6),
            ),
            child: Padding(
              // The story's foot stays clear of the apps' reply bars.
              padding: story
                  ? const EdgeInsets.fromLTRB(110, 84, 110, 250)
                  : const EdgeInsets.fromLTRB(110, 64, 110, 52),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: config.alignment.crossAxis,
                children: [
                  Flexible(
                    child: Text(
                      data.shareExcerpt,
                      textAlign: config.alignment.textAlign,
                      maxLines: story ? 9 : 6,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _photoInk,
                        fontFamily: JcfTypography.bodyFamily,
                        fontSize: quoteSize,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  if (config.showSource && data.hasSource) ...[
                    SizedBox(height: quoteSize * 1.2),
                    Text(
                      data.sourceLabel.toUpperCase(),
                      textAlign: config.alignment.textAlign,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _photoInk,
                        fontFamily: JcfTypography.bodyFamily,
                        fontSize: story ? 32 : 28,
                        letterSpacing: story ? 5 : 4.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (branded) ...[
                    SizedBox(height: story ? 56 : 40),
                    _PhotoFooter(data: data, config: config),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A quiet foot line: the logo, the Foundation's name and the website. The
/// name stays whenever any branding is on, per brand policy.
class _PhotoFooter extends StatelessWidget {
  const _PhotoFooter({required this.data, required this.config});

  final ShareCardData data;
  final ShareCardConfiguration config;

  @override
  Widget build(BuildContext context) {
    final website = config.showWebsite && data.websiteLabel.isNotEmpty;
    final label = website
        ? 'Jan Cosmic Foundation  ·  ${data.websiteLabel}'
        : 'Jan Cosmic Foundation';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (config.showLogo) ...[JcfLogo(size: 44), const SizedBox(width: 14)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _photoMuted,
              fontFamily: JcfTypography.bodyFamily,
              fontSize: 22,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// The one image provider for a card's photo, so the preview, the style tile
/// and the exported file share a single download.
ImageProvider shareCardPhoto(String url) => NetworkImage(url);
