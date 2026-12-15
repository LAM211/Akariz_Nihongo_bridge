import 'package:flutter/material.dart';

class _RubyToken {
  final String base;
  final String? reading;
  const _RubyToken(this.base, [this.reading]);
}

class FuriganaText extends StatelessWidget {
  final String text;
  final bool showFurigana;
  final TextStyle? style;
  final Color? furiganaColor;

  const FuriganaText(
    this.text, {
    super.key,
    required this.showFurigana,
    this.style,
    this.furiganaColor,
  });

  static final RegExp _rubyPattern = RegExp(
    r'([\u4E00-\u9FFF\u3400-\u4DBF々ヶ０-９0-9A-Za-z]+)\[([^\]]+)\]',
  );
  static final RegExp _plainChunkPattern = RegExp(r'[A-Za-z0-9]+|.');

  static String stripFurigana(String input) {
    return input.replaceAllMapped(_rubyPattern, (m) => m.group(1) ?? '');
  }

  List<_RubyToken> _tokenize(String line) {
    final tokens = <_RubyToken>[];
    int lastEnd = 0;

    void addPlainSlice(String slice) {
      for (final m in _plainChunkPattern.allMatches(slice)) {
        final chunk = m.group(0);
        if (chunk != null && chunk.isNotEmpty) {
          tokens.add(_RubyToken(chunk));
        }
      }
    }

    for (final match in _rubyPattern.allMatches(line)) {
      if (match.start > lastEnd) {
        addPlainSlice(line.substring(lastEnd, match.start));
      }
      final baseWord = match.group(1) ?? '';
      final reading = match.group(2) ?? '';
      tokens.add(_RubyToken(baseWord, reading));
      lastEnd = match.end;
    }

    if (lastEnd < line.length) {
      addPlainSlice(line.substring(lastEnd));
    }
    return tokens;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final defaultColor = scheme.onSurface;
    final baseStyle = (style ??
            const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ))
        .copyWith(color: style?.color ?? defaultColor);

    if (!showFurigana) {
      return Text(
        stripFurigana(text),
        style: baseStyle,
      );
    }

    final effectiveFuriColor = furiganaColor ??
        (scheme.brightness == Brightness.dark
            ? const Color(0xFF7DD3FC)
            : scheme.primary);

    final furiStyle = TextStyle(
      fontSize: (baseStyle.fontSize ?? 16) * 0.56,
      fontWeight: FontWeight.w600,
      color: effectiveFuriColor,
      height: 1.15,
    );
    final lineTextStyle = baseStyle.copyWith(height: 1.22);
    final lines = text.split('\n');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final tokens = _tokenize(line);
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: 4,
          children: tokens.map((token) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  token.reading ?? '\u200B',
                  style: furiStyle,
                ),
                Text(
                  token.base,
                  style: lineTextStyle,
                ),
              ],
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
