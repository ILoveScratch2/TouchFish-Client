// 贴图

final RegExp stickerSyntaxPattern = RegExp(
  r':([^\s:+\\/]+)\+([^\s:+\\/]+):',
);

final RegExp stickerQueryPattern = RegExp(
  r':([^\s:+\\/]+(?:\+[^\s:+\\/]*)?)$',
);

final RegExp stickerTestPattern = RegExp(
  r':[^\s:+\\/]+\+[^\s:+\\/]+:',
);

final RegExp _invalidStickerTokenChar = RegExp(r'[\s:+\\/]');

bool containsStickerSyntax(String text) => stickerTestPattern.hasMatch(text);

bool isValidStickerToken(String value) =>
    value.isNotEmpty && !_invalidStickerTokenChar.hasMatch(value);

/// 从文件名生成默认贴图 token
String stickerTokenFromFileName(String fileName) {
  final dot = fileName.lastIndexOf('.');
  final base = (dot > 0 ? fileName.substring(0, dot) : fileName).trim();
  final token = base
      .replaceAll(RegExp(r'[\s:+\\/]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return token.isEmpty ? 'sticker' : token;
}
