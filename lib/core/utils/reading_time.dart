/// Minutes to read [content] at about 200 words a minute, never under 1.
int calculateReadingTime(String content) {
  final words = content.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final minutes = (words.length / 200).ceil();
  return minutes < 1 ? 1 : minutes;
}
