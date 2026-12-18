part of 'main.dart';

enum _KayitTuru { begeni, favori }

typedef _KatalogVerisi = ({
  List<Yapim> yapimlar,
  Set<String> begeniler,
  Set<String> favoriler,
  Map<String, List<Yorum>> yorumlar,
});

String _hesapAdi(User hesap) =>
    hesap.displayName ?? hesap.email ?? 'Google hesabı';

Future<List<Yapim>> _firestoreKatalogunuYukle() async {
  final belge = await FirebaseFirestore.instance
      .collection('katalog')
      .doc('cinera')
      .get();
  final json = belge.data()?['json'];
  if (json is! String) throw StateError('Firestore katalog belgesi eksik.');
  final satirlar = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
  if (satirlar.isEmpty) throw StateError('Firestore kataloğu boş.');
  return [
    for (final satir in satirlar)
      Yapim(
        satir['ad'] as String,
        YapiTuru.values.byName(satir['tur'] as String),
        Kategori.values.byName(satir['kategori'] as String),
        satir['yil'] as int,
        satir['konu'] as String,
        koken: YapimKokeni.values.byName(satir['koken'] as String),
        afis: satir['afis'] as String?,
        kayitKimligi: satir['id'] as String,
      ),
  ];
}

class _FirestoreKayitlari {
  _FirestoreKayitlari(String uid)
    : _kullanici = FirebaseFirestore.instance
          .collection('kullanicilar')
          .doc(uid);

  final DocumentReference<Map<String, dynamic>> _kullanici;

  CollectionReference<Map<String, dynamic>> get _kayitlar =>
      _kullanici.collection('kayitlar');
  CollectionReference<Map<String, dynamic>> get _yorumlar =>
      _kullanici.collection('yorumlar');

  Future<_KatalogVerisi> _yukle(List<Yapim> yapimlar, String ad) async {
    final [kayitSonucu, yorumSonucu] = await Future.wait([
      _kayitlar.get(),
      _yorumlar.orderBy('tarih', descending: true).get(),
    ]);
    final yorumlar = <String, List<Yorum>>{};
    for (final belge in yorumSonucu.docs) {
      final veri = belge.data();
      yorumlar.putIfAbsent(veri['yapim'] as String, () => []).add((
        id: belge.id,
        yazar: ad,
        tarih: (veri['tarih'] as Timestamp).toDate(),
        metin: veri['metin'] as String,
        ornek: false,
      ));
    }
    return (
      yapimlar: yapimlar,
      begeniler: _kayitlariAyir(kayitSonucu.docs, _KayitTuru.begeni),
      favoriler: _kayitlariAyir(kayitSonucu.docs, _KayitTuru.favori),
      yorumlar: yorumlar,
    );
  }

  Set<String> _kayitlariAyir(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> belgeler,
    _KayitTuru tur,
  ) => {
    for (final belge in belgeler)
      if (belge.data()['tur'] == tur.name) belge.data()['yapim'] as String,
  };

  DocumentReference<Map<String, dynamic>> _kayit(
    String yapim,
    _KayitTuru tur,
  ) => _kayitlar.doc('${tur.name}_${Uri.encodeComponent(yapim)}');

  Future<void> _kaydiGuncelle(Yapim yapim, _KayitTuru tur, bool secili) {
    final belge = _kayit(yapim.kimlik, tur);
    return secili
        ? belge.set({'yapim': yapim.kimlik, 'tur': tur.name})
        : belge.delete();
  }

  Future<String> _yorumEkle(Yapim yapim, String metin, DateTime tarih) async {
    final belge = await _yorumlar.add({
      'yapim': yapim.kimlik,
      'metin': metin,
      'tarih': Timestamp.fromDate(tarih),
    });
    return belge.id;
  }

  Future<void> _yorumSil(String id) => _yorumlar.doc(id).delete();
}
