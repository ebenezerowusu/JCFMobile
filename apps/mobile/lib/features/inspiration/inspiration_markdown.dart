import 'inspiration_detail_repository.dart';

/// Turns an inspiration's Markdown body (as staff write it in the JIVA
/// console) into the blocks the reader draws. Only what the reader has a look
/// for is recognised: headings, quotes, images, lists, rules and paragraphs.
/// Inline marks (bold, italics, links) are dropped to plain text, because
/// blocks are drawn as plain text.
List<InspirationBlock> markdownToBlocks(String markdown) {
  final blocks = <InspirationBlock>[];
  final chunk = <String>[];

  void add(
    BlockType type, {
    String text = '',
    String source = '',
    String imageUrl = '',
    String altText = '',
    List<String> items = const [],
  }) {
    blocks.add(
      InspirationBlock(
        id: blocks.length + 1,
        type: type,
        text: text,
        source: source,
        imageUrl: imageUrl,
        altText: altText,
        caption: '',
        items: items,
      ),
    );
  }

  void flush() {
    if (chunk.isEmpty) return;
    final lines = List<String>.of(chunk);
    chunk.clear();
    final first = lines.first;

    if (lines.every((l) => l.startsWith('>'))) {
      final quoted = [
        for (final l in lines) l.replaceFirst(RegExp(r'^>\s?'), ''),
      ];
      var source = '';
      final last = quoted.last.trim();
      if (quoted.length > 1 && RegExp(r'^(—|--|-)\s*').hasMatch(last)) {
        source = plainText(last.replaceFirst(RegExp(r'^(—|--|-)\s*'), ''));
        quoted.removeLast();
      }
      add(
        BlockType.pullQuote,
        text: plainText(quoted.join(' ')),
        source: source,
      );
      return;
    }
    if (lines.every((l) => _bullet.hasMatch(l))) {
      add(
        BlockType.bulletList,
        items: [for (final l in lines) plainText(l.replaceFirst(_bullet, ''))],
      );
      return;
    }
    if (lines.every((l) => _numbered.hasMatch(l))) {
      add(
        BlockType.numberedList,
        items: [
          for (final l in lines) plainText(l.replaceFirst(_numbered, '')),
        ],
      );
      return;
    }
    final image = _image.firstMatch(first);
    if (lines.length == 1 && image != null) {
      add(
        BlockType.image,
        imageUrl: image.group(2)!,
        altText: image.group(1)!.trim(),
      );
      return;
    }
    add(BlockType.paragraph, text: plainText(lines.join(' ')));
  }

  for (final raw in markdown.replaceAll('\r\n', '\n').split('\n')) {
    final line = raw.trimRight();
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      flush();
      continue;
    }
    final heading = RegExp(r'^(#{1,6})\s+(.*)$').firstMatch(trimmed);
    if (heading != null) {
      flush();
      add(
        heading.group(1)!.length == 1
            ? BlockType.heading
            : BlockType.subheading,
        text: plainText(heading.group(2)!.replaceAll(RegExp(r'\s#+$'), '')),
      );
      continue;
    }
    if (RegExp(r'^([-*_])(\s*\1){2,}$').hasMatch(trimmed)) {
      flush();
      add(BlockType.divider);
      continue;
    }
    // A list or quote starting right under a paragraph line begins a new block.
    final kind = _kind(trimmed);
    if (chunk.isNotEmpty && kind != _kind(chunk.last)) flush();
    chunk.add(trimmed);
  }
  flush();
  return blocks;
}

final _bullet = RegExp(r'^[-*+]\s+');
final _numbered = RegExp(r'^\d+[.)]\s+');
final _image = RegExp(r'^!\[([^\]]*)\]\(([^)\s]+)(?:\s+"[^"]*")?\)$');

String _kind(String line) {
  if (line.startsWith('>')) return 'quote';
  if (_bullet.hasMatch(line)) return 'bullet';
  if (_numbered.hasMatch(line)) return 'numbered';
  return 'text';
}

/// Markdown inline marks removed: `**bold**`, `*italics*`, `` `code` ``,
/// `[text](link)` and backslash escapes.
String plainText(String text) => text
    .replaceAllMapped(RegExp(r'!?\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1)!)
    .replaceAllMapped(RegExp(r'(\*\*|__)(.+?)\1'), (m) => m.group(2)!)
    .replaceAllMapped(
      RegExp(r'(?<![\w*])([*_])(?!\s)(.+?)(?<!\s)\1(?![\w*])'),
      (m) => m.group(2)!,
    )
    .replaceAllMapped(RegExp(r'`([^`]*)`'), (m) => m.group(1)!)
    .replaceAllMapped(RegExp(r'\\([\\`*_{}\[\]()#+\-.!>])'), (m) => m.group(1)!)
    .trim();
