const String kGlossaryImageDir = 'assets/images';
const String kGlossaryImageExt = 'jpg';
const int kGlossaryImageCount = 15;

const String kGlossaryNote = 'Mobile application IDE: React Native, Flutter, Android, iOS, Blazor';

String glossaryImagePath(int number) =>
    '$kGlossaryImageDir/${number.toString().padLeft(2, '0')}.$kGlossaryImageExt';

final List<String> kGlossaryImages = [
  for (var n = 1; n <= kGlossaryImageCount; n++) glossaryImagePath(n),
];
