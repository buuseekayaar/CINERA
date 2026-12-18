import 'package:film_dizi_platformu/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Dizi filtresi ve kaydetme kısayolları çalışır', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const FilmDiziUygulamasi());
    expect(find.text('CINÉRA'), findsOneWidget);
    expect(find.text('Detayı gör'), findsOneWidget);

    await tester.tap(find.text('Diziler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Korku'));
    await tester.pumpAndSettle();

    expect(find.text('Korku Dizileri'), findsOneWidget);
    await tester.tap(find.text('The Haunting of Hill House'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beğen'));
    await tester.tap(find.text('Favorilere ekle'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beğenilenler'));
    await tester.pumpAndSettle();
    expect(find.text('The Haunting of Hill House'), findsOneWidget);
    await tester.tap(find.text('Favoriler'));
    await tester.pumpAndSettle();
    expect(find.text('The Haunting of Hill House'), findsOneWidget);
  });

  testWidgets('Film ve dizi adları yazıldıkça aranabilir', (tester) async {
    await tester.pumpWidget(const FilmDiziUygulamasi());
    final arama = find.byType(TextField);

    await tester.enterText(arama, 'GLADYATOR');
    await tester.pumpAndSettle();
    expect(find.text('Arama sonuçları'), findsOneWidget);
    expect(find.text('Gladyatör'), findsOneWidget);

    await tester.enterText(arama, 'hill house');
    await tester.pumpAndSettle();
    expect(find.text('The Haunting of Hill House'), findsOneWidget);
    expect(find.text('Gladyatör'), findsNothing);

    await tester.enterText(arama, 'eslesmeyen yapim');
    await tester.pumpAndSettle();
    expect(find.text('Bu adla eşleşen film veya dizi yok.'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Detayı gör'), findsOneWidget);
  });

  testWidgets('Profil Google girişini gösterir', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const FilmDiziUygulamasi());
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Google ile giriş yap'));
    await tester.pumpAndSettle();
    expect(
      find.text('Google girişi için Firebase kurulumu gerekli.'),
      findsOneWidget,
    );
  });
}
