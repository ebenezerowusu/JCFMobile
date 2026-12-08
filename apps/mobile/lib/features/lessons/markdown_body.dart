import 'package:flutter/material.dart';
import 'package:jcf_ui/jcf_ui.dart';

/// A written teaching's body (design 5.8), from the small Markdown subset
/// staff write in JCFAdmin (D-134): paragraphs, `#`/`##`/`###` headings,
/// `>` quotes, `-`/`*`/`1.` lists, `**bold**` and `*italic*`.
///
/// Rendered as plain Flutter text: nothing is interpreted as HTML and no
/// link is followed, so whatever is typed can only ever show as words.
/// `[label](url)` shows its label.

/// One block of the body.
sealed class MdBlock {
  const MdBlock();
}

class MdParagraph extends MdBlock {
  const MdParagraph(this.text);
  final String text;
}

class MdHeading extends MdBlock {
  const MdHeading(this.level, this.text);
  final int level;
  final String text;
}

class MdQuote extends MdBlock {
  const MdQuote(this.text);
  final String text;
}

class MdList extends MdBlock {
  const MdList(this.items, {this.ordered = false});
  final List<String> items;
  final bool ordered;
}

final _heading = RegExp(r'^(#{1,3})\s+(.*)$');
final _bullet = RegExp(r'^[-*+]\s+(.*)$');
final _numbered = RegExp(r'^\d+[.)]\s+(.*)$');

/// Splits [source] into blocks. Lines in one block are joined with a
/// space, as Markdown does.
List<MdBlock> parseMarkdown(String source) {
  final blocks = <MdBlock>[];
  final paragraph = <String>[];
  final quote = <String>[];
  var list = <String>[];
  var ordered = false;

  void flush() {
    if (paragraph.isNotEmpty) {
      blocks.add(MdParagraph(paragraph.join(' ')));
      paragraph.clear();
    }
    if (quote.isNotEmpty) {
      blocks.add(MdQuote(quote.join(' ')));
      quote.clear();
    }
    if (list.isNotEmpty) {
      blocks.add(MdList(list, ordered: ordered));
      list = <String>[];
    }
  }

  for (final raw in source.replaceAll('\r\n', '\n').split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) {
      flush();
      continue;
    }
    final heading = _heading.firstMatch(line);
    if (heading != null) {
      flush();
      blocks.add(MdHeading(heading.group(1)!.length, heading.group(2)!));
      continue;
    }
    if (line.startsWith('>')) {
      if (paragraph.isNotEmpty || list.isNotEmpty) flush();
      quote.add(line.substring(1).trim());
      continue;
    }
    final bullet = _bullet.firstMatch(line);
    final numbered = bullet == null ? _numbered.firstMatch(line) : null;
    if (bullet != null || numbered != null) {
      final isOrdered = numbered != null;
      if (paragraph.isNotEmpty || quote.isNotEmpty) flush();
      if (list.isNotEmpty && ordered != isOrdered) flush();
      ordered = isOrdered;
      list.add((bullet ?? numbered)!.group(1)!);
      continue;
    }
    if (quote.isNotEmpty) {
      quote.add(line);
    } else if (list.isNotEmpty) {
      list[list.length - 1] = '${list.last} $line';
    } else {
      paragraph.add(line);
    }
  }
  flush();
  return blocks;
}

final _inline = RegExp(
  r'\*\*(.+?)\*\*|__(.+?)__|\*(.+?)\*|_(.+?)_|\[([^\]]+)\]\([^)]*\)',
);

/// Bold, italic and link labels as spans over [base].
List<InlineSpan> inlineSpans(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final match in _inline.allMatches(text)) {
    if (match.start > at) {
      spans.add(TextSpan(text: text.substring(at, match.start)));
    }
    final bold = match.group(1) ?? match.group(2);
    final italic = match.group(3) ?? match.group(4);
    final label = match.group(5);
    if (bold != null) {
      spans.add(
        TextSpan(
          text: bold,
          style: base.copyWith(fontWeight: FontWeight.w700),
        ),
      );
    } else if (italic != null) {
      spans.add(
        TextSpan(
          text: italic,
          style: base.copyWith(fontStyle: FontStyle.italic),
        ),
      );
    } else {
      spans.add(TextSpan(text: label));
    }
    at = match.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

/// The body, at [scale] × the design's 17 px reading size.
class MarkdownBody extends StatelessWidget {
  const MarkdownBody({super.key, required this.source, this.scale = 1});

  final String source;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(
      fontFamily: JcfTypography.bodyFamily,
      fontSize: 17 * scale,
      height: 1.7,
      color: const Color(0xFF1E2F66),
    );
    final quote = TextStyle(
      fontFamily: JcfTypography.displayFamily,
      fontWeight: FontWeight.w700,
      fontSize: 19 * scale,
      height: 1.4,
      color: JcfColors.ink900,
    );
    Widget rich(String text, TextStyle style) =>
        Text.rich(TextSpan(style: style, children: inlineSpans(text, style)));

    final children = <Widget>[];
    for (final block in parseMarkdown(source)) {
      if (children.isNotEmpty) children.add(SizedBox(height: 14 * scale));
      switch (block) {
        case MdParagraph(:final text):
          children.add(rich(text, body));
        case MdHeading(:final level, :final text):
          final style = (level == 1 ? JcfText.h2 : JcfText.h3).copyWith(
            fontSize:
                (level == 1
                    ? 22
                    : level == 2
                    ? 19
                    : 17) *
                scale,
          );
          children.add(Semantics(header: true, child: rich(text, style)));
        case MdQuote(:final text):
          children.add(
            Container(
              padding: const EdgeInsetsDirectional.only(start: 16),
              decoration: const BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: JcfColors.blue600, width: 3),
                ),
              ),
              child: rich(text, quote),
            ),
          );
        case MdList(:final items, :final ordered):
          children.add(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, item) in items.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 26 * scale,
                          child: Text(
                            ordered ? '${index + 1}.' : '•',
                            style: body,
                          ),
                        ),
                        Expanded(child: rich(item, body)),
                      ],
                    ),
                  ),
              ],
            ),
          );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
