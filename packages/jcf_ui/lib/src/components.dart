import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

/// Design Foundations — shared components (canvas "Components" board).
///
/// Every component keeps a 48-pixel tap target, carries its own semantics,
/// and uses directional (start/end) layout so right-to-left languages work.

// ---------------------------------------------------------------------------
// Tones
// ---------------------------------------------------------------------------

/// Colour families shared by badges, icon tiles and notes.
enum JcfTone { blue, orange, green, purple, teal, rose, gold, live, dark }

extension JcfToneColors on JcfTone {
  /// The soft background.
  Color get surface => switch (this) {
    JcfTone.blue => JcfColors.sky100,
    JcfTone.orange => JcfColors.orange50,
    JcfTone.green => JcfColors.green50,
    JcfTone.purple => JcfColors.purple50,
    JcfTone.teal => JcfColors.teal50,
    JcfTone.rose => JcfColors.rose50,
    JcfTone.gold => JcfColors.gold50,
    JcfTone.live => JcfColors.live,
    JcfTone.dark => const Color(0xB8060E4A),
  };

  /// Icons and accents on [surface].
  Color get accent => switch (this) {
    JcfTone.blue => JcfColors.blue600,
    JcfTone.orange => JcfColors.orange,
    JcfTone.green => JcfColors.green,
    JcfTone.purple => JcfColors.purple,
    JcfTone.teal => JcfColors.teal,
    JcfTone.rose => JcfColors.rose,
    JcfTone.gold => JcfColors.gold,
    JcfTone.live => Colors.white,
    JcfTone.dark => Colors.white,
  };

  /// Text on [surface], dark enough for contrast.
  Color get ink => switch (this) {
    JcfTone.blue => JcfColors.blue800,
    JcfTone.orange => JcfColors.warnInk,
    JcfTone.green => JcfColors.greenInk,
    JcfTone.purple => JcfColors.purpleInk,
    JcfTone.teal => const Color(0xFF0B6A85),
    JcfTone.rose => const Color(0xFF9B1C2C),
    JcfTone.gold => const Color(0xFF7A5200),
    JcfTone.live => Colors.white,
    JcfTone.dark => Colors.white,
  };
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum JcfButtonVariant { primary, outline, soft, white, ghost, danger }

enum JcfButtonSize { regular, small }

/// The canvas `.btn` family. Full width by default; [expand] false for an
/// inline button. Loading keeps the button's size and announces itself.
class JcfButton extends StatelessWidget {
  const JcfButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = JcfButtonVariant.primary,
    this.size = JcfButtonSize.regular,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final JcfButtonVariant variant;
  final JcfButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool expand;

  bool get _small => size == JcfButtonSize.small;

  (Color bg, Color fg, BorderSide? side) get _colors => switch (variant) {
    JcfButtonVariant.primary => (JcfColors.blue600, Colors.white, null),
    JcfButtonVariant.outline => (
      JcfColors.white,
      JcfColors.blue700,
      const BorderSide(color: JcfColors.blue600, width: 1.6),
    ),
    JcfButtonVariant.soft => (JcfColors.sky100, JcfColors.blue700, null),
    JcfButtonVariant.white => (JcfColors.white, JcfColors.blue700, null),
    JcfButtonVariant.ghost => (Colors.transparent, JcfColors.blue700, null),
    JcfButtonVariant.danger => (
      JcfColors.white,
      JcfColors.rose,
      const BorderSide(color: JcfColors.rose, width: 1.6),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = _colors;
    final enabled = onPressed != null && !loading;
    final height = _small
        ? 40.0
        : variant == JcfButtonVariant.ghost
        ? 44.0
        : 52.0;
    final radius = _small ? JcfRadii.pill : JcfRadii.md;

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _small ? 18 : 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: JcfText.button.copyWith(
                    fontSize: _small ? 14 : 16,
                    color: fg,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: _small ? 18 : 20),
              ],
            ],
          );

    final button = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: variant == JcfButtonVariant.primary && enabled
            ? JcfShadows.primary
            : null,
      ),
      child: Material(
        color: enabled ? bg : bg.withValues(alpha: bg.a * 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side ?? BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _small ? 16 : 22,
                vertical: 8,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: fg),
                child: Center(
                  widthFactor: 1,
                  child: Opacity(
                    opacity: enabled || loading ? 1 : 0.6,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? '$label…' : label,
      excludeSemantics: true,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}

/// The canvas `.icon-btn`: a round 44-pixel control, white with a soft
/// shadow, or flat on a sky fill.
class JcfIconButton extends StatelessWidget {
  const JcfIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.flat = false,
    this.onDark = false,
  });

  final IconData icon;

  /// Spoken label and long-press hint.
  final String tooltip;
  final VoidCallback? onPressed;
  final bool flat;

  /// Translucent white, for photos and dark heroes.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final bg = onDark
        ? Colors.white.withValues(alpha: 0.15)
        : flat
        ? JcfColors.sky100
        : JcfColors.white;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: SizedBox(
          width: JcfSpacing.minTap,
          height: JcfSpacing.minTap,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: flat || onDark ? null : JcfShadows.s1,
              ),
              child: Material(
                color: bg,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      icon,
                      size: 22,
                      color: onDark ? Colors.white : JcfColors.ink900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Surfaces
// ---------------------------------------------------------------------------

/// The canvas `.card` (white, soft shadow) or `.card-flat` (white, line
/// border). Tappable when [onTap] is set.
class JcfCard extends StatelessWidget {
  const JcfCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.flat = false,
    this.onTap,
    this.radius = JcfRadii.lg,
    this.borderColor,
    this.color = JcfColors.white,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool flat;
  final VoidCallback? onTap;
  final double radius;

  /// A selected or emphasised card's outline.
  final Color? borderColor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final border = borderColor != null
        ? BorderSide(color: borderColor!, width: 1.5)
        : flat
        ? const BorderSide(color: JcfColors.line)
        : BorderSide.none;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: flat ? null : JcfShadows.s1,
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: border,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

/// The canvas `.list-row`: leading, title and optional subtitle, trailing.
class JcfListRow extends StatelessWidget {
  const JcfListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// A trailing chevron for rows that open another screen.
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: JcfText.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: JcfColors.ink900,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: JcfText.meta),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            if (showChevron) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: Color(0xFF8A97B8),
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// A sky info panel with an optional leading icon (the canvas's repeated
/// "background #F0F5FE, radius 16" note), in any [JcfTone].
class JcfNote extends StatelessWidget {
  const JcfNote({
    super.key,
    required this.child,
    this.icon,
    this.tone = JcfTone.blue,
  });

  final Widget child;
  final IconData? icon;
  final JcfTone tone;

  @override
  Widget build(BuildContext context) {
    final surface = tone == JcfTone.blue ? JcfColors.sky50 : tone.surface;
    final ink = tone == JcfTone.blue ? const Color(0xFF1E2F66) : tone.ink;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(JcfRadii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                icon,
                size: 18,
                color: tone == JcfTone.blue ? JcfColors.blue600 : tone.accent,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: DefaultTextStyle.merge(
              style: JcfText.small.copyWith(color: ink),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small elements
// ---------------------------------------------------------------------------

/// The canvas `.chip` / `.chip-on`: a pill filter or choice.
class JcfChip extends StatelessWidget {
  const JcfChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// A small status dot before the label (the canvas `.chip .dot`), such
  /// as red on a "Live" filter.
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : JcfColors.ink700;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        // The visual pill is 36 high; the tap target is 48.
        constraints: const BoxConstraints(minHeight: JcfSpacing.minTap),
        child: Center(
          widthFactor: 1,
          child: Material(
            color: selected ? JcfColors.blue600 : JcfColors.white,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? JcfColors.blue600 : JcfColors.line,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: fg),
                      const SizedBox(width: 6),
                    ],
                    if (dotColor != null) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          // Stays visible on the selected blue fill.
                          color: selected ? Colors.white : dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    // Loose, so the chip still sizes itself in a sideways
                    // list, and ellipsizes rather than overflowing a
                    // narrow Wrap at large text.
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: JcfText.body.copyWith(
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The canvas `.badge`: a small status pill, optionally with a dot.
class JcfBadge extends StatelessWidget {
  const JcfBadge({
    super.key,
    required this.label,
    this.tone = JcfTone.blue,
    this.dot = false,
  });

  final String label;
  final JcfTone tone;
  final bool dot;

  @override
  Widget build(BuildContext context) => Container(
    // 26 high; taller only when the reader's text is.
    constraints: const BoxConstraints(minHeight: 26),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: tone.surface,
      borderRadius: BorderRadius.circular(JcfRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dot) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: tone.ink, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        // Loose, so it still sizes itself where the width is unbounded,
        // and ellipsizes rather than overflowing a narrow row.
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: JcfText.meta.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tone.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The canvas `.tile`: a round tinted icon holder, or `.tile-solid`.
class JcfIconTile extends StatelessWidget {
  const JcfIconTile({
    super.key,
    required this.icon,
    this.tone = JcfTone.blue,
    this.size = 48,
    this.solid = false,
    this.rounded = false,
  });

  final IconData icon;
  final JcfTone tone;
  final double size;

  /// A full-colour fill with a white icon.
  final bool solid;

  /// A rounded square (radius 14) instead of a circle.
  final bool rounded;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: solid ? tone.accent : tone.surface,
      shape: rounded ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: rounded ? BorderRadius.circular(14) : null,
    ),
    child: Icon(
      icon,
      size: size * 0.46,
      color: solid ? Colors.white : tone.accent,
    ),
  );
}

/// The canvas `.bar`: a rounded progress track with a blue gradient fill.
class JcfProgressBar extends StatelessWidget {
  const JcfProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.onDark = false,
    this.semanticsLabel,
  });

  /// 0.0 to 1.0.
  final double value;
  final double height;
  final bool onDark;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(JcfRadii.pill),
        child: Container(
          height: height,
          color: onDark
              ? Colors.white.withValues(alpha: 0.18)
              : JcfColors.sky100,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: clamped,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: onDark
                      ? const [Color(0xFF5FD0FF), Color(0xFF8FE3FF)]
                      : const [JcfColors.blue500, Color(0xFF5FA8FF)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Controls
// ---------------------------------------------------------------------------

/// The canvas `.seg`: a segmented choice between two to four options.
class JcfSegmented<T> extends StatelessWidget {
  const JcfSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  /// Value and label, in order.
  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: JcfColors.sky100,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (final (value, label) in segments)
          Expanded(
            child: Semantics(
              button: true,
              selected: value == selected,
              label: label,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: value == selected ? JcfColors.white : null,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: value == selected
                        ? const [
                            BoxShadow(
                              color: Color(0x1A0B1B4D),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: JcfText.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: value == selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: value == selected
                          ? JcfColors.ink900
                          : JcfColors.ink500,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The canvas `.sw`: a 46×28 switch. A row should usually be tappable as
/// a whole; pass the same [onChanged] there.
class JcfSwitch extends StatelessWidget {
  const JcfSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticsLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    enabled: onChanged != null,
    label: semanticsLabel,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: SizedBox(
        width: JcfSpacing.minTap,
        height: JcfSpacing.minTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 46,
            height: 28,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? JcfColors.blue600 : const Color(0xFFCFD8E8),
              borderRadius: BorderRadius.circular(JcfRadii.pill),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 160),
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The canvas `.field`: a label above a 56-high input with a focus glow
/// and an error state.
class JcfTextField extends StatefulWidget {
  const JcfTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.enabled = true,
    this.autofillHints,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final TextCapitalization textCapitalization;

  @override
  State<JcfTextField> createState() => _JcfTextFieldState();
}

class _JcfTextFieldState extends State<JcfTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.errorText != null;
    final glow = error
        ? const Color(0x1AD23C4E)
        : _focus.hasFocus
        ? const Color(0x242E6BF0)
        : Colors.transparent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: JcfText.small.copyWith(
              color: JcfColors.ink900,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(JcfRadii.md),
            boxShadow: [BoxShadow(color: glow, spreadRadius: 4)],
          ),
          child: TextField(
            focusNode: _focus,
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            autofillHints: widget.autofillHints,
            maxLines: widget.maxLines,
            textCapitalization: widget.textCapitalization,
            style: JcfText.body.copyWith(fontSize: 16, color: JcfColors.ink900),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.prefix,
              suffixIcon: widget.suffix,
              // The message is shown below, outside the glow.
              error: error ? const SizedBox.shrink() : null,
            ),
          ),
        ),
        if (error) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              widget.errorText!,
              style: JcfText.small.copyWith(color: JcfColors.rose),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sheet
// ---------------------------------------------------------------------------

/// Opens a canvas `.sheet`: white, 28-radius top, grab handle, soft shadow.
Future<T?> showJcfSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  useSafeArea: true,
  backgroundColor: JcfColors.white,
  barrierColor: const Color(0x80060E4A),
  showDragHandle: true,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: builder(context),
  ),
);

// ---------------------------------------------------------------------------
// Tab bar
// ---------------------------------------------------------------------------

/// One tab of [JcfTabBar].
class JcfTabItem {
  const JcfTabItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// The canvas `.tabbar`: five equal tabs on a near-white bar with a top
/// line; the active tab is blue with a short indicator along the top edge.
class JcfTabBar extends StatelessWidget {
  const JcfTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<JcfTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xF5FFFFFF),
        border: Border(top: BorderSide(color: JcfColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final (index, item) in items.indexed)
                Expanded(
                  child: _Tab(
                    item: item,
                    selected: index == currentIndex,
                    position: index + 1,
                    count: items.length,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.position,
    required this.count,
    required this.onTap,
  });

  final JcfTabItem item;
  final bool selected;
  final int position;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? JcfColors.blue700 : JcfColors.ink400;
    final localizations = MaterialLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${item.label}, ${localizations.tabLabel(tabIndex: position, tabCount: count)}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            if (selected)
              Container(
                width: 36,
                height: 3,
                decoration: const BoxDecoration(
                  color: JcfColors.blue600,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(3),
                  ),
                ),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? (item.selectedIcon ?? item.icon) : item.icon,
                    size: 24,
                    color: color,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: JcfText.meta.copyWith(
                      fontSize: 11.5,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
