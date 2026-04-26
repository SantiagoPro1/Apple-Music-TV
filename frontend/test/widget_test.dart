import 'package:flutter_test/flutter_test.dart';
import 'package:apple_music_tv/main.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const AppleMusicTVApp());
    // Verificar que la app se renderiza correctamente
    expect(find.text('Inicio'), findsWidgets);
  });
}
