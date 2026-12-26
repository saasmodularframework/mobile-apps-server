const String kGlossaryImageDir = 'assets/images';
const String kGlossaryImageExt = 'jpg';
const int kGlossaryImageCount = 16;

const String kGlossaryNote = 'Mobile application IDE: React Native, Flutter, Android, iOS, Blazor';

String glossaryImagePath(int number) {
  final file = number <= 15 ? number : number + 1;
  return '$kGlossaryImageDir/${file.toString().padLeft(2, '0')}.$kGlossaryImageExt';
}

String? glossaryTitle(int index) => index == 15 ? 'terrain-blueprints\u2122' : null;

final List<String> kGlossaryImages = [
  for (var n = 1; n <= kGlossaryImageCount; n++) glossaryImagePath(n),
];
