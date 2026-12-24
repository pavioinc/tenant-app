import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The fonts the app ships. The test font draws every code point a full em wide, so without these
/// text widths say nothing about a phone.
Future<void> loadAppFonts() async {
  for (final (family, file) in [
    ('Noto Sans', 'NotoSans'),
    ('Noto Sans Mono', 'NotoSansMono'),
    ('Noto Sans Malayalam', 'NotoSansMalayalam'),
    ('Noto Sans Tamil', 'NotoSansTamil'),
    ('Noto Sans Telugu', 'NotoSansTelugu'),
  ]) {
    final bytes = File('assets/fonts/$file-Variable.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// The words of [paragraph] that are split over two lines.
List<String> _brokenWords(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText(includeSemanticsLabels: false);
  return [
    for (final word in RegExp(r'\S+').allMatches(text))
      if (_lines(paragraph.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end))) > 1)
        word[0]!,
  ];
}

/// How many lines [boxes] sit on. One line can give several boxes, one for each font run.
int _lines(List<TextBox> boxes) {
  var lines = 0;
  var bottom = double.negativeInfinity;
  for (final box in [...boxes]..sort((a, b) => a.top.compareTo(b.top))) {
    if ((box.top + box.bottom) / 2 > bottom) {
      lines++;
      bottom = box.bottom;
    }
  }
  return lines;
}

/// What is wrong with the text [finder] shows: cut off, clipped, or a word broken in two. Empty
/// when it is whole. Fails when [finder] shows no text at all.
List<String> textFaults(WidgetTester tester, Finder finder) {
  final paragraphs = tester.renderObjectList<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true),
  );
  expect(paragraphs, isNotEmpty, reason: 'no text in $finder');
  return [
    for (final paragraph in paragraphs) ...[
      if (paragraph.didExceedMaxLines)
        'cut off: ${paragraph.text.toPlainText()}'
      // Given less height than its lines need.
      else if (paragraph.getMinIntrinsicHeight(paragraph.size.width) > paragraph.size.height + 0.5)
        'clipped: ${paragraph.text.toPlainText()}',
      for (final word in _brokenWords(paragraph)) 'broken word: $word',
    ],
  ];
}
