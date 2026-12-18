import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

part 'dizi_ornek_yorumlari.dart';
part 'film_ornek_yorumlari.dart';
part 'cinera_firestore.dart';

FirebaseAuth? _googleOturumu;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    _googleOturumu = FirebaseAuth.instance;
  } catch (hata) {
    debugPrint('CINÉRA Firebase bağlantısı açılamadı: $hata');
  }
  runApp(const FilmDiziUygulamasi(bulut: true));
}

class FilmDiziUygulamasi extends StatelessWidget {
  const FilmDiziUygulamasi({super.key, this.bulut = false});

  final bool bulut;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CINÉRA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffa68aff),
          brightness: Brightness.dark,
        ),
      ),
      home: KatalogEkrani(bulut: bulut),
    );
  }
}

enum YapiTuru {
  film('Filmler', 'Filmleri'),
  dizi('Diziler', 'Dizileri');

  const YapiTuru(this.baslik, this.filtreBasligi);
  final String filtreBasligi;
  final String baslik;
}

enum Kategori {
  tarihi('Tarihî', Icons.account_balance, Color(0xff775239)),
  korku('Korku', Icons.nights_stay, Color(0xff55385e)),
  ask('Aşk', Icons.favorite, Color(0xff813a57));

  const Kategori(this.baslik, this.simge, this.renk);
  final String baslik;
  final IconData simge;
  final Color renk;
}

enum YapimKokeni { yerli, yabanci }

typedef Yorum = ({
  String? id,
  String yazar,
  DateTime tarih,
  String metin,
  bool ornek,
});

final _gladyatorYorumlari = <Yorum>[
  (
    id: null,
    yazar: 'Deniz Aksoy',
    tarih: DateTime.parse('2026-12-12'),
    metin: 'Açılıştaki savaş sahnesi beni hemen içine çekti. Ama Roma’ya geçene kadar film biraz ağır ilerledi.',
    ornek: true,
  ),
  (
    id: null,
    yazar: 'Ece Karaca',
    tarih: DateTime.parse('2026-12-09'),
    metin: 'Normalde bu kadar uzun filmlerde sıkılıyorum ama Maximus arenaya çıktıktan sonra süreyi unuttum.',
    ornek: true,
  ),
  (
    id: null,
    yazar: 'Mert Aydın',
    tarih: DateTime.parse('2026-12-05'),
    metin: 'Herkes Russell Crowe’u övüyor ama bence Joaquin Phoenix daha akılda kalıcıydı. Commodus ekrana gelince ortam geriliyor.',
    ornek: true,
  ),
  (
    id: null,
    yazar: 'Selin Arslan',
    tarih: DateTime.parse('2026-11-29'),
    metin: 'Müzikleri film bittikten sonra açıp tekrar dinledim. Bazı sahneleri asıl etkileyici yapan şey bence müzik.',
    ornek: true,
  ),
  (
    id: null,
    yazar: 'Can Yılmaz',
    tarih: DateTime.parse('2026-11-24'),
    metin: 'Roma dönemine meraklı olduğum için açtım. Hikâyeyi sevdim ama filmden sonra nelerin gerçekten yaşandığını ayrıca araştırdım.',
    ornek: true,
  ),
  (
    id: null,
    yazar: 'İrem Demir',
    tarih: DateTime.parse('2026-11-19'),
    metin: 'Görsel olarak çok iyi ama dövüş sahneleri bir yerden sonra bana benzer gelmeye başladı. Bir kere izlemek bana yeter.',
    ornek: true,
  ),
];

class Yapim {
  const Yapim(
    this.ad,
    this.tur,
    this.kategori,
    this.yil,
    this.konu, {
    this.koken = YapimKokeni.yabanci,
    this.afis,
    this.kayitKimligi,
  });

  final String ad;
  final YapiTuru tur;
  final Kategori kategori;
  final int yil;
  final String konu;
  final YapimKokeni koken;
  final String? afis;
  final String? kayitKimligi;

  String get kimlik => kayitKimligi ?? '${tur.name}:$yil:$ad';
}

const katalog = [
  Yapim(
    'Gladyatör',
    YapiTuru.film,
    Kategori.tarihi,
    2000,
    'Bir Roma generali, ailesinin intikamını almak için arenaya çıkar.',
    afis: 'gladyatör.png',
  ),
  Yapim(
    'Cesur Yürek',
    YapiTuru.film,
    Kategori.tarihi,
    1995,
    'William Wallace, İskoçya’nın bağımsızlığı için bir ayaklanmaya öncülük eder.',
    afis: 'breveheart.jpg',
  ),
  Yapim(
    'Schindler’in Listesi',
    YapiTuru.film,
    Kategori.tarihi,
    1993,
    'Oskar Schindler, İkinci Dünya Savaşı sırasında Yahudi işçilerini kurtarmaya çalışır.',
    afis: 'Schindler’in Listesi.jpg',
  ),
  Yapim(
    'Piyanist',
    YapiTuru.film,
    Kategori.tarihi,
    2002,
    'Polonyalı bir piyanist, işgal altındaki Varşova’da hayatta kalmaya çalışır.',
    afis: 'The Pianist.jpg',
  ),
  Yapim(
    'Cennetin Krallığı',
    YapiTuru.film,
    Kategori.tarihi,
    2005,
    'Bir demirci, Haçlı Seferleri sırasında Kudüs’ün savunmasına katılır.',
    afis: 'Kingdom of Heaven.jpg',
  ),
  Yapim(
    'Son Samuray',
    YapiTuru.film,
    Kategori.tarihi,
    2003,
    'Amerikalı bir subay, Japonya’da samurayların yaşamını yakından tanır.',
    afis: 'thelastsamuraii.png',
  ),
  Yapim(
    '12 Yıllık Esaret',
    YapiTuru.film,
    Kategori.tarihi,
    2013,
    'Özgür bir adam olan Solomon Northup kaçırılıp köleleştirilir ve özgürlüğünü geri almaya çalışır.',
    afis: '12 Years a Slave.jpg',
  ),
  Yapim(
    'Dunkirk',
    YapiTuru.film,
    Kategori.tarihi,
    2017,
    'Müttefik askerleri, İkinci Dünya Savaşı sırasında Dunkirk kıyılarından tahliye edilmeye çalışılır.',
    afis: 'Dunkirk.jpg',
  ),
  Yapim(
    '1917',
    YapiTuru.film,
    Kategori.tarihi,
    2019,
    'İki asker, Birinci Dünya Savaşı’nda yaklaşan bir saldırıyı durduracak mesajı ulaştırmakla görevlendirilir.',
    afis: '1917 (2019).jpg',
  ),
  Yapim(
    'Oppenheimer',
    YapiTuru.film,
    Kategori.tarihi,
    2023,
    'Fizikçi J. Robert Oppenheimer, Manhattan Projesi’nin bilimsel çalışmalarına öncülük eder.',
    afis: 'Oppenheimer.jpg',
  ),
  Yapim(
    'Ayla',
    YapiTuru.film,
    Kategori.tarihi,
    2017,
    'Kore Savaşı’nda bir Türk askeri, kimsesiz bir kız çocuğuyla bağ kurar.',
    koken: YapimKokeni.yerli,
    afis: 'Ayla.jpg',
  ),
  Yapim(
    'Fetih 1453',
    YapiTuru.film,
    Kategori.tarihi,
    2012,
    'II. Mehmed, İstanbul’un fethi için hazırlıklarını tamamlar.',
    koken: YapimKokeni.yerli,
    afis: 'Fetih 1453.jpg',
  ),
  Yapim(
    'Çanakkale: Yolun Sonu',
    YapiTuru.film,
    Kategori.tarihi,
    2013,
    'Çanakkale Cephesi’nde görev yapan Muhsin ve kardeşi Hasan’ın hikâyesi anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Çanakkale Yolun Sonu (2013).jpg',
  ),
  Yapim(
    'Son Mektup',
    YapiTuru.film,
    Kategori.tarihi,
    2015,
    'Çanakkale Savaşı sırasında bir pilot ile bir hemşirenin yolları kesişir.',
    koken: YapimKokeni.yerli,
    afis: 'Son Mektup.jpg',
  ),
  Yapim(
    'Türk İşi Dondurma',
    YapiTuru.film,
    Kategori.tarihi,
    2019,
    'Avustralya’da yaşayan iki Türk, Birinci Dünya Savaşı’nın etkileriyle yüzleşir.',
    koken: YapimKokeni.yerli,
    afis: 'Türk İşi Dondurma.jpg',
  ),
  Yapim(
    '120',
    YapiTuru.film,
    Kategori.tarihi,
    2008,
    'Birinci Dünya Savaşı sırasında Van’dan yola çıkan çocuklar, cepheye cephane taşır.',
    koken: YapimKokeni.yerli,
    afis: '120.jpg',
  ),
  Yapim(
    'Dersimiz Atatürk',
    YapiTuru.film,
    Kategori.tarihi,
    2010,
    'Bir grup öğrenci, Mustafa Kemal Atatürk’ün hayatını öğrenir.',
    koken: YapimKokeni.yerli,
    afis: 'Dersimiz Atatürk.jpg',
  ),
  Yapim(
    'Veda',
    YapiTuru.film,
    Kategori.tarihi,
    2010,
    'Mustafa Kemal Atatürk’ün hayatı, çocukluk arkadaşı Salih Bozok’un gözünden anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Veda.jpg',
  ),
  Yapim(
    'Aşk Tesadüfleri Sever',
    YapiTuru.film,
    Kategori.ask,
    2011,
    'Deniz ve Özgür, yıllara yayılan rastlantıların ardından yeniden karşılaşır.',
    afis: 'Aşk Tesadüfleri Sever (2011).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Bi Küçük Eylül Meselesi',
    YapiTuru.film,
    Kategori.ask,
    2014,
    'Eylül, hafızasındaki bir boşluğun izini sürmek için Bozcaada’ya gider.',
    afis: 'Bi Küçük Eylül Meselesi (2014).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Issız Adam',
    YapiTuru.film,
    Kategori.ask,
    2008,
    'Yalnızlığına alışmış bir aşçı ile Ada’nın karşılaşması ikisinin de hayatını değiştirir.',
    afis: 'Issız Adam (2008).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Delibal',
    YapiTuru.film,
    Kategori.ask,
    2015,
    'Barış ve Füsun’un üniversitede başlayan ilişkisi zamanla zorlu bir sınavdan geçer.',
    afis: 'Delibal (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Sadece Sen',
    YapiTuru.film,
    Kategori.ask,
    2014,
    'Eski boksör Ali ile görme engelli Hazal birbirlerinin hayatına girer.',
    afis: 'Sadece Sen (2014).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Aşk Sana Benzer',
    YapiTuru.film,
    Kategori.ask,
    2015,
    'Bir sahil kasabasında Ali ile Deniz’in karşılaşması yeni bir hikâye başlatır.',
    afis: 'Aşk Sana Benzer (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Romantik Komedi',
    YapiTuru.film,
    Kategori.ask,
    2010,
    'Üç yakın arkadaş, kariyer ve ilişkilerinde yeni başlangıçlar yapar.',
    afis: 'Romantik Komedi (2010).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'İncir Reçeli',
    YapiTuru.film,
    Kategori.ask,
    2011,
    'Metin, bir gece tanıştığı Duygu’nun hayatını tanıdıkça kendi yalnızlığıyla yüzleşir.',
    afis: 'İncir Reçeli (2011).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Unutursam Fısılda',
    YapiTuru.film,
    Kategori.ask,
    2014,
    'Yaşlı bir şarkıcı, gençliğinin geçtiği eve dönünce müzik ve aşk dolu geçmişini hatırlar.',
    afis: 'Unutursam Fısılda (2014).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Aşk Taktikleri',
    YapiTuru.film,
    Kategori.ask,
    2022,
    'Bir reklamcı ve bir moda tasarımcısı, aşk konusunda birbirlerine oyun oynar.',
    afis: 'Aşk Taktikleri (2022).png',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Gurur ve Önyargı',
    YapiTuru.film,
    Kategori.ask,
    2005,
    'Elizabeth Bennet ve Bay Darcy, birbirlerine dair ilk izlenimlerini sorgular.',
    afis: 'Gurur ve Önyargı (Pride & Prejudice, 2005).jpg',
  ),
  Yapim(
    'Not Defteri',
    YapiTuru.film,
    Kategori.ask,
    2004,
    'Allie ve Noah, ailelerinin itirazlarına ve yıllar süren ayrılığa rağmen yeniden karşılaşır.',
    afis: 'Not Defteri (The Notebook, 2004).jpg',
  ),
  Yapim(
    'Gün Doğmadan',
    YapiTuru.film,
    Kategori.ask,
    1995,
    'Trende tanışan Jesse ve Céline, Viyana’da bir geceyi birlikte geçirir.',
    afis: 'Gün Doğmadan (Before Sunrise, 1995).png',
  ),
  Yapim(
    'Âşıklar Şehri',
    YapiTuru.film,
    Kategori.ask,
    2016,
    'Bir caz müzisyeni ve oyuncu adayı, Los Angeles’ta hayallerinin peşinden giderken yakınlaşır.',
    afis: 'Âşıklar Şehri (La La Land, 2016).jpg',
  ),
  Yapim(
    'Titanik',
    YapiTuru.film,
    Kategori.ask,
    1997,
    'Jack ve Rose, Titanik’in ilk yolculuğunda tanışır.',
    afis: 'Titanik (Titanic, 1997).jpg',
  ),
  Yapim(
    'Aşk Engel Tanımaz',
    YapiTuru.film,
    Kategori.ask,
    1999,
    'Londralı bir kitapçı ile ünlü bir oyuncunun tesadüfi karşılaşması bir ilişkiye dönüşür.',
    afis: 'Aşk Engel Tanımaz (Notting Hill, 1999).jpg',
  ),
  Yapim(
    'Senden Önce Ben',
    YapiTuru.film,
    Kategori.ask,
    2016,
    'Louisa, bakıcılığını üstlendiği Will ile yakınlaşır.',
    afis: 'Senden Önce Ben (Me Before You, 2016).jpg',
  ),
  Yapim(
    'Zamanda Aşk',
    YapiTuru.film,
    Kategori.ask,
    2013,
    'Geçmişe dönebildiğini öğrenen Tim, bu yeteneği aşk hayatında kullanmaya çalışır.',
    afis: 'Zamanda Aşk (About Time, 2013).jpg',
  ),
  Yapim(
    'Sil Baştan',
    YapiTuru.film,
    Kategori.ask,
    2004,
    'Ayrılan bir çift, birbirlerine dair anılarını sildirmeye karar verir.',
    afis: 'Sil Baştan (Eternal Sunshine of the Spotless Mind, 2004).png',
  ),
  Yapim(
    'Atonement',
    YapiTuru.film,
    Kategori.ask,
    2007,
    'Bir çocuğun yanlış yorumladığı bir olay, Cecilia ve Robbie’yi birbirinden ayırır.',
    afis: 'Atonement (2007).jpg',
  ),
  Yapim(
    'Dabbe: Cin Çarpması',
    YapiTuru.film,
    Kategori.korku,
    2013,
    'Bir psikiyatrist, düğün gecesinde tuhaf olaylar yaşayan arkadaşına yardım etmek için köye gider.',
    afis: 'Dabbe Cin Çarpması (2013).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Siccîn',
    YapiTuru.film,
    Kategori.korku,
    2014,
    'Karşılıksız bir aşk için yapılan büyü, bir ailenin hayatını altüst eder.',
    afis: 'Siccîn (2014).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Baskın',
    YapiTuru.film,
    Kategori.korku,
    2015,
    'Bir polis ekibi gece gelen ihbar üzerine terk edilmiş bir binaya girer.',
    afis: 'Baskın (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Musallat',
    YapiTuru.film,
    Kategori.korku,
    2007,
    'Suat ve Nurcan’ın evliliği, açıklayamadıkları olaylarla sarsılır.',
    afis: 'Musallat (2007).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Büyü',
    YapiTuru.film,
    Kategori.korku,
    2004,
    'Bir arkeoloji ekibi, kazı yaptığı köyün geçmişindeki lanetle karşılaşır.',
    afis: 'Büyü (2004).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Semum',
    YapiTuru.film,
    Kategori.korku,
    2008,
    'Yeni evlerine taşınan bir çift, açıklayamadıkları olaylar yaşamaya başlar.',
    afis: 'Semum (2008).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Dabbe: Bir Cin Vakası',
    YapiTuru.film,
    Kategori.korku,
    2012,
    'Evde yaşanan tuhaf olayları anlamak isteyen bir aile, odalara kameralar yerleştirir.',
    afis: 'Dabbe Bir Cin Vakası (2012).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Siccîn 2',
    YapiTuru.film,
    Kategori.korku,
    2015,
    'Çocuğunu kaybeden bir kadın, ardından yaşadığı olayların kaynağını araştırır.',
    afis: 'Siccîn 2 (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Üç Harfliler: Beddua',
    YapiTuru.film,
    Kategori.korku,
    2018,
    'Dört arkadaşın hayatı, geçmişten gelen bir bedduayla değişir.',
    afis: 'Üç Harfliler  Beddua (2018).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Azazil: Düğüm',
    YapiTuru.film,
    Kategori.korku,
    2014,
    'Sinem, kâbuslarının ardından gündelik hayatına da sızan olayları anlamaya çalışır.',
    afis: 'Azazil  Düğüm (2014).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Sessiz Bir Yer',
    YapiTuru.film,
    Kategori.korku,
    2018,
    'Bir aile, sese duyarlı yaratıklardan saklanarak hayatta kalmaya çalışır.',
    afis: 'Sessiz Bir Yer (A Quiet Place, 2018).png',
  ),
  Yapim(
    'Korku Seansı',
    YapiTuru.film,
    Kategori.korku,
    2013,
    'Ed ve Lorraine Warren, çiftlik evinde korkutucu olaylar yaşayan bir aileye yardım eder.',
    afis: 'Korku Seansı (The Conjuring, 2013).png',
  ),
  Yapim(
    'Kapan',
    YapiTuru.film,
    Kategori.korku,
    2017,
    'Chris, kız arkadaşının ailesini ziyarete gittiğinde evdeki tuhaflıkların ardındaki sırrı keşfeder.',
    afis: 'Kapan (Get Out, 2017).png',
  ),
  Yapim(
    'Ayin',
    YapiTuru.film,
    Kategori.korku,
    2018,
    'Büyükannelerinin ölümünden sonra bir aile, geçmişlerinden kalan karanlık sırlarla yüzleşir.',
    afis: 'Ayin (Hereditary, 2018).jpg',
  ),
  Yapim(
    'Ruhlar Bölgesi',
    YapiTuru.film,
    Kategori.korku,
    2010,
    'Oğulları uyanmayınca bir aile, evlerindeki ürkütücü olayların nedenini araştırır.',
    afis: 'Ruhlar Bölgesi (Insidious, 2010).jpg',
  ),
  Yapim(
    'O',
    YapiTuru.film,
    Kategori.korku,
    2017,
    'Bir grup çocuk, kasabalarında kaybolan çocukların izini sürerken Pennywise’la karşılaşır.',
    afis: 'O (It, 2017).jpg',
  ),
  Yapim(
    'Halka',
    YapiTuru.film,
    Kategori.korku,
    2002,
    'Bir gazeteci, izleyenlerin bir hafta içinde öldüğü söylenen bir video kasetini araştırır.',
    afis: 'Halka (The Ring, 2002).jpg',
  ),
  Yapim(
    'Cinnet',
    YapiTuru.film,
    Kategori.korku,
    1980,
    'Kış boyunca ıssız bir otelde kalan bir aile, otelin karanlık geçmişiyle yüzleşir.',
    afis: 'Cinnet (The Shining, 1980).jpg',
  ),
  Yapim(
    'Çığlık',
    YapiTuru.film,
    Kategori.korku,
    1996,
    'Maskeli bir saldırgan, küçük bir kasabada lise öğrencilerini hedef alır.',
    afis: 'Çığlık (Scream, 1996).jpg',
  ),
  Yapim(
    'Cadı',
    YapiTuru.film,
    Kategori.korku,
    2015,
    'Ormanın kıyısında yaşayan bir ailenin bebeği kaybolunca aile üyeleri birbirinden şüphelenmeye başlar.',
    afis: 'Cadı (The Witch, 2015).jpg',
  ),
  Yapim(
    'The Crown',
    YapiTuru.dizi,
    Kategori.tarihi,
    2016,
    'Kraliçe II. Elizabeth’in saltanatı ve kraliyet ailesinin hayatı.',
    afis: 'The Crown (2016).jpg',
  ),
  Yapim(
    'Vikings',
    YapiTuru.dizi,
    Kategori.tarihi,
    2013,
    'Ragnar Lothbrok ve ailesi, Vikinglerin yeni topraklara uzanan seferlerinde öne çıkar.',
    afis: 'Vikingss.png',
  ),
  Yapim(
    'The Last Kingdom',
    YapiTuru.dizi,
    Kategori.tarihi,
    2015,
    'Sakson doğumlu, Vikinglerce yetiştirilen Uhtred iki dünya arasında kalır.',
    afis: 'The Last Kingdom (2015).jpg',
  ),
  Yapim(
    'Rome',
    YapiTuru.dizi,
    Kategori.tarihi,
    2005,
    'İki Romalı askerin hayatı, Roma Cumhuriyeti’nin son yıllarındaki iktidar mücadelesiyle kesişir.',
    afis: 'Rome (2005).jpg',
  ),
  Yapim(
    'Band of Brothers',
    YapiTuru.dizi,
    Kategori.tarihi,
    2001,
    'Bir Amerikan paraşütçü birliği, İkinci Dünya Savaşı sırasında Avrupa cephesinde görev yapar.',
    afis: 'Band of Brothers (2001).jpg',
  ),
  Yapim(
    'Chernobyl',
    YapiTuru.dizi,
    Kategori.tarihi,
    2019,
    'Çernobil faciasının ardından bilim insanları ve görevliler felaketin etkilerini sınırlamaya çalışır.',
    afis: 'Chernobyl (2019).jpg',
  ),
  Yapim(
    'Shōgun',
    YapiTuru.dizi,
    Kategori.tarihi,
    2024,
    'Bir İngiliz denizci, Japonya’da iktidar mücadelesi veren bir lordun dünyasına girer.',
    afis: 'Shōgun (2024).jpg',
  ),
  Yapim(
    'The Tudors',
    YapiTuru.dizi,
    Kategori.tarihi,
    2007,
    'VIII. Henry’nin saltanatı, saray entrikaları ve siyasi mücadeleler üzerinden anlatılır.',
    afis: 'The Tudors (2007).jpg',
  ),
  Yapim(
    'Diriliş Ertuğrul',
    YapiTuru.dizi,
    Kategori.tarihi,
    2014,
    'Ertuğrul Bey, Kayı obasına yeni bir yurt bulmak için mücadele eder.',
    koken: YapimKokeni.yerli,
    afis: 'Diriliş Ertuğrul.jpg',
  ),
  Yapim(
    'Kuruluş Osman',
    YapiTuru.dizi,
    Kategori.tarihi,
    2019,
    'Osman Bey’in bir devlet kurma yolundaki mücadelesi anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Kuruluş Osman.png',
  ),
  Yapim(
    'Muhteşem Yüzyıl',
    YapiTuru.dizi,
    Kategori.tarihi,
    2011,
    'Kanuni Sultan Süleyman döneminde saraydaki ilişkiler ve iktidar mücadeleleri anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Muhteşem Yüzyıl.jpg',
  ),
  Yapim(
    'Payitaht Abdülhamid',
    YapiTuru.dizi,
    Kategori.tarihi,
    2017,
    'II. Abdülhamid’in saltanatının son döneminde yaşanan siyasi mücadeleler ele alınır.',
    koken: YapimKokeni.yerli,
    afis: 'Payitaht Abdülhamid.jpg',
  ),
  Yapim(
    'Uyanış Büyük Selçuklu',
    YapiTuru.dizi,
    Kategori.tarihi,
    2020,
    'Melikşah döneminde Büyük Selçuklu Devleti’nin karşılaştığı tehditler anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Uyanış Büyük Selçuklu.jpg',
  ),
  Yapim(
    'Alparslan Büyük Selçuklu',
    YapiTuru.dizi,
    Kategori.tarihi,
    2021,
    'Alparslan’ın Büyük Selçuklu tahtına uzanan yolculuğu anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Alparslan Büyük Selçuklu.jpg',
  ),
  Yapim(
    'Mehmed: Fetihler Sultanı',
    YapiTuru.dizi,
    Kategori.tarihi,
    2024,
    'II. Mehmed’in İstanbul’un fethine uzanan mücadelesi ele alınır.',
    koken: YapimKokeni.yerli,
    afis: 'Mehmed Fetihler Sultanı.jpg',
  ),
  Yapim(
    'Vatanım Sensin',
    YapiTuru.dizi,
    Kategori.tarihi,
    2016,
    'İşgal altındaki İzmir’de bir ailenin hayatı ve Millî Mücadele anlatılır.',
    koken: YapimKokeni.yerli,
    afis: 'Vatanım Sensin.jpg',
  ),
  Yapim(
    'Sahipli',
    YapiTuru.dizi,
    Kategori.korku,
    2017,
    'Büşra, yıllar sonra döndüğü köyde geçmişine dair ürkütücü olaylarla karşılaşır.',
    afis: 'Sahipli (2017).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Kabuslar Evi',
    YapiTuru.dizi,
    Kategori.korku,
    2006,
    'Aynı evin çevresinde gelişen farklı hikâyeler, her bölümde başka bir korkuya odaklanır.',
    afis: 'Kabuslar Evi (2006).png',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Acayip Hikayeler',
    YapiTuru.dizi,
    Kategori.korku,
    2012,
    'Galip Tekin’in öykülerinden uyarlanan antoloji, her bölümde tuhaf bir olayın izini sürer.',
    afis: 'Acayip Hikayeler (2012).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Yaşamayanlar',
    YapiTuru.dizi,
    Kategori.korku,
    2018,
    'Vampir Mia, kendisini dönüştüren Dmitry’yi bulmak için İstanbul’a gelir.',
    afis: 'Yaşamayanlar (2018).png',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Yaratılan',
    YapiTuru.dizi,
    Kategori.korku,
    2023,
    'Tıp öğrencisi Ziya ve hekim İhsan’ın ölümü alt etmeye yönelik deneyi ağır sonuçlar doğurur.',
    afis: 'Yaratılan (2023).png',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Şahmaran',
    YapiTuru.dizi,
    Kategori.korku,
    2023,
    'Şahsu, Adana’da ailesinin geçmişini araştırırken Şahmaran efsanesinin izleriyle karşılaşır.',
    afis: 'Şahmaran (2023).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Alef',
    YapiTuru.dizi,
    Kategori.korku,
    2020,
    'İki dedektif, İstanbul’da işlenen bir dizi cinayetin geçmişle bağını araştırır.',
    afis: 'Alef (2020).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    '46 Yok Olan',
    YapiTuru.dizi,
    Kategori.korku,
    2016,
    'Genetik uzmanı Murat, kız kardeşini kurtarmak için geliştirdiği tedaviyi kendi üzerinde dener.',
    afis: '46 Yok Olan (2016).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Atiye',
    YapiTuru.dizi,
    Kategori.korku,
    2019,
    'Bir ressam, Göbeklitepe’de keşfedilen bir sembolün resimleri ve ailesiyle olan bağını araştırır.',
    afis: 'Atiye (2019)’.jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Ölüm Zamanı',
    YapiTuru.dizi,
    Kategori.korku,
    2021,
    'Bir grup arkadaşın kamp gezisi, yaşanan bir ölümle gerilimli bir hayatta kalma mücadelesine dönüşür.',
    afis: 'Ölüm Zamanı (2021).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'The Haunting of Hill House',
    YapiTuru.dizi,
    Kategori.korku,
    2018,
    'Crain ailesi, çocukluğunu geçirdiği malikânenin sırlarıyla yıllar sonra yüzleşir.',
    afis: 'The Haunting of Hill House (2018).jpg',
  ),
  Yapim(
    'The Haunting of Bly Manor',
    YapiTuru.dizi,
    Kategori.korku,
    2020,
    'Genç bir bakıcı, iki çocuğa göz kulak olmak için gittiği İngiliz malikânesinde tuhaf olaylarla karşılaşır.',
    afis: 'The Haunting of Bly Manor (2020).jpg',
  ),
  Yapim(
    'Midnight Mass',
    YapiTuru.dizi,
    Kategori.korku,
    2021,
    'Küçük bir ada topluluğu, yeni bir rahibin gelişiyle açıklanması güç olaylar yaşamaya başlar.',
    afis: 'Midnight Mass (2021).jpg',
  ),
  Yapim(
    'From',
    YapiTuru.dizi,
    Kategori.korku,
    2022,
    'İçine girenlerin çıkamadığı bir kasabada insanlar gece ortaya çıkan varlıklardan korunmaya çalışır.',
    afis: 'From (2022).jpg',
  ),
  Yapim(
    'The Fall of the House of Usher',
    YapiTuru.dizi,
    Kategori.korku,
    2023,
    'Güçlü Usher ailesinin çocukları gizemli biçimde ölürken servetlerinin ardındaki sırlar açığa çıkar.',
    afis: 'The Fall of the House of Usher (2023).jpg',
  ),
  Yapim(
    'American Horror Story',
    YapiTuru.dizi,
    Kategori.korku,
    2011,
    'Bu korku antolojisi her sezonda başka bir mekân ve yeni karakterlerle farklı bir hikâye anlatır.',
    afis: 'American Horror Story (2011).jpg',
  ),
  Yapim(
    'Penny Dreadful',
    YapiTuru.dizi,
    Kategori.korku,
    2014,
    'Viktorya dönemi Londra’sında Vanessa Ives ve müttefikleri doğaüstü tehditlerle mücadele eder.',
    afis: 'Penny Dreadful (2014).jpg',
  ),
  Yapim(
    'Channel Zero',
    YapiTuru.dizi,
    Kategori.korku,
    2016,
    'Her sezon, internette yayılan başka bir korku hikâyesini bağımsız bir öyküye dönüştürür.',
    afis: 'Channel Zero (2016).jpg',
  ),
  Yapim(
    'Kingdom',
    YapiTuru.dizi,
    Kategori.korku,
    2019,
    'Joseon döneminde bir veliaht prens, hızla yayılan bir salgını ve sarayın sakladığı sırları araştırır.',
    afis: 'Kingdom (2019.jpg',
  ),
  Yapim(
    'Marianne',
    YapiTuru.dizi,
    Kategori.korku,
    2019,
    'Bir korku yazarı, romanlarındaki kötü varlığın gerçek hayata sızdığını fark edince memleketine döner.',
    afis: 'Marianne (2019).jpg',
  ),
  Yapim(
    'Aşk-ı Memnu',
    YapiTuru.dizi,
    Kategori.ask,
    2008,
    'Adnan’la evlenen Bihter, yeni ailesinin içinde Behlül’e karşı giderek güçlenen duygularıyla yüzleşir.',
    afis: 'Aşk-ı Memnu (2008).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Kara Sevda',
    YapiTuru.dizi,
    Kategori.ask,
    2015,
    'Kemal ile Nihan, yıllar sonra yeniden karşılaştıklarında onları ayrı tutan sırlarla hesaplaşır.',
    afis: 'Kara Sevda (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Kiralık Aşk',
    YapiTuru.dizi,
    Kategori.ask,
    2015,
    'Defne, bir anlaşma yüzünden Ömer’e yakınlaşır ve giderek kendi duygularını saklamakta zorlanır.',
    afis: 'Kiralık Aşk (2015).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Erkenci Kuş',
    YapiTuru.dizi,
    Kategori.ask,
    2018,
    'Sanem, işe girdiği reklam ajansında fotoğrafçı Can’la tanışır ve kendisini karmaşık bir ilişkinin içinde bulur.',
    afis: 'Erkenci Kuş (2018).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Sen Çal Kapımı',
    YapiTuru.dizi,
    Kategori.ask,
    2020,
    'Eda ile Serkan, karşılıklı çıkarları için nişanlı rolü yaparken birbirlerine yakınlaşır.',
    afis: 'Sen Çal Kapımı (2020).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Aşk Laftan Anlamaz',
    YapiTuru.dizi,
    Kategori.ask,
    2016,
    'Hayat, bir yanlış anlaşılmayla Murat’ın şirketinde işe başlar ve sakladığı kimlik ilişkiyi zorlaştırır.',
    afis: 'Aşk Laftan Anlamaz (2016).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Dolunay',
    YapiTuru.dizi,
    Kategori.ask,
    2017,
    'Aşçı olmak isteyen Nazlı, iş insanı Ferit’in evinde çalışmaya başlayınca ikisinin hayatı birbirine karışır.',
    afis: 'Dolunay (2017).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Her Yerde Sen',
    YapiTuru.dizi,
    Kategori.ask,
    2019,
    'Aynı ev üzerinde hak iddia eden Selin ve Demir, iş yerinde de karşı karşıya gelir.',
    afis: 'Her Yerde Sen (2019).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Ada Masalı',
    YapiTuru.dizi,
    Kategori.ask,
    2021,
    'İş için adaya gelen Haziran, adadan ayrılmak istemeyen Poyraz’la beklenmedik bir ortaklığa girer.',
    afis: 'Ada Masalı (2021).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Güneşi Beklerken',
    YapiTuru.dizi,
    Kategori.ask,
    2013,
    'İstanbul’a taşınan Zeynep, yeni okulunda Kerem’le karşılaşır ve aile geçmişine dair sırlar öğrenir.',
    afis: 'Güneşi Beklerken (2013).jpg',
    koken: YapimKokeni.yerli,
  ),
  Yapim(
    'Bridgerton',
    YapiTuru.dizi,
    Kategori.ask,
    2020,
    'Bridgerton ailesinin üyeleri, Londra sosyetesinin kuralları ve dedikoduları arasında aşkı arar.',
    afis: 'Bridgerton (2020).jpg',
  ),
  Yapim(
    'Normal People',
    YapiTuru.dizi,
    Kategori.ask,
    2020,
    'Marianne ve Connell, okul yıllarından üniversiteye uzanan ilişkilerinde birbirlerine yeniden yaklaşırlar.',
    afis: 'Normal People (2020).jpg',
  ),
  Yapim(
    'One Day',
    YapiTuru.dizi,
    Kategori.ask,
    2024,
    'Emma ve Dexter’ın hayatı, mezuniyet gecesinden itibaren yıllar boyunca aynı tarihte izlenir.',
    afis: 'One Day (2024).jpg',
  ),
  Yapim(
    'Queen Charlotte: A Bridgerton Story',
    YapiTuru.dizi,
    Kategori.ask,
    2023,
    'Genç Charlotte’ın Kral George ile evliliği, ikisinin de hayatını ve saray düzenini değiştirir.',
    afis: 'Queen Charlotte A Bridgerton Story (2023).jpg',
  ),
  Yapim(
    'Emily in Paris',
    YapiTuru.dizi,
    Kategori.ask,
    2020,
    'Emily, Paris’e taşınınca yeni kariyeriyle arkadaşlıkları ve aşk hayatı arasında denge kurmaya çalışır.',
    afis: 'Emily in Paris (2020).jpg',
  ),
  Yapim(
    'Love',
    YapiTuru.dizi,
    Kategori.ask,
    2016,
    'Mickey ile Gus, Los Angeles’ta karşılaştıktan sonra alışkanlıkları ve kusurlarıyla birlikte bir ilişki kurmaya çalışır.',
    afis: 'Love (2016).jpg',
  ),
  Yapim(
    'Lovesick',
    YapiTuru.dizi,
    Kategori.ask,
    2014,
    'Dylan, eski partnerlerine ulaşması gerekince geçmiş ilişkilerini ve arkadaşlıklarını yeniden düşünür.',
    afis: 'Lovesick (2014).jpg',
  ),
  Yapim(
    'Dash & Lily',
    YapiTuru.dizi,
    Kategori.ask,
    2020,
    'Dash ve Lily, New York’ta bir kitapçıya bırakılan defter üzerinden birbirlerine meydan okumalar gönderir.',
    afis: 'Dash & Lily (2020).jpg',
  ),
  Yapim(
    'Crash Landing on You',
    YapiTuru.dizi,
    Kategori.ask,
    2019,
    'Güney Koreli bir iş kadını, yamaç paraşütü kazasıyla Kuzey Kore’ye düşer ve bir subaydan yardım görür.',
    afis: 'Crash Landing on You (2019).jpg',
  ),
  Yapim(
    'Business Proposal',
    YapiTuru.dizi,
    Kategori.ask,
    2022,
    'Ha-ri, arkadaşının yerine gittiği görücü usulü buluşmada kendi şirketinin patronuyla karşılaşır.',
    afis: 'Business Proposal (2022).jpg',
  ),
];

typedef KategoriSecimi = ({YapiTuru tur, Kategori kategori});

class KatalogEkrani extends StatefulWidget {
  const KatalogEkrani({super.key, this.bulut = false});

  final bool bulut;

  @override
  State<KatalogEkrani> createState() => _KatalogEkraniState();
}

class _KatalogEkraniState extends State<KatalogEkrani> {
  late final _vitrinFilmi = _katalog.firstWhere(
    (yapim) => yapim.ad == 'Gladyatör',
  );
  late final _onerilenFilmler = _katalog
      .where(
        (yapim) => const {
          'Aşk Tesadüfleri Sever',
          'Sessiz Bir Yer',
          'Ayla',
          'Gurur ve Önyargı',
          'Baskın',
        }.contains(yapim.ad),
      )
      .toList();
  late final _onerilenDiziler = _katalog
      .where(
        (yapim) => const {
          'Şahmaran',
          'The Haunting of Hill House',
          'Aşk-ı Memnu',
          'Bridgerton',
          'Diriliş Ertuğrul',
        }.contains(yapim.ad),
      )
      .toList();

  int _sekme = 0;
  YapiTuru _anaSayfaTuru = YapiTuru.film;
  Yapim? _basiliYapim;
  KategoriSecimi? _filtre;
  YapimKokeni _yapimKokeni = YapimKokeni.yabanci;
  final _begenilenler = <Yapim>{};
  final _favoriler = <Yapim>{};
  final _yorumlar = <Yapim, List<Yorum>>{};
  var _katalog = katalog;
  var _kayitliYorumlar = <String, List<Yorum>>{};
  late bool _katalogHazir = !widget.bulut;
  bool _yuklemeHatasi = false;
  final _aramaDenetleyicisi = TextEditingController();
  User? _hesap;

  @override
  void initState() {
    super.initState();
    if (widget.bulut) _veriyiYukle();
  }

  Future<void> _veriyiYukle() async {
    try {
      final yapimlar = await _firestoreKatalogunuYukle();
      final hesap = _googleOturumu?.currentUser;
      await _hesabiDegistir(hesap, yapimlar: yapimlar);
      if (!mounted) return;
      setState(() => _katalogHazir = true);
    } catch (hata) {
      debugPrint('CINÉRA veritabanı açılamadı: $hata');
      if (mounted) setState(() => _yuklemeHatasi = true);
    }
  }

  void _veriyiUygula(_KatalogVerisi veri) {
    _katalog = veri.yapimlar;
    _begenilenler
      ..clear()
      ..addAll(
        _katalog.where((yapim) => veri.begeniler.contains(yapim.kimlik)),
      );
    _favoriler
      ..clear()
      ..addAll(
        _katalog.where((yapim) => veri.favoriler.contains(yapim.kimlik)),
      );
    _yorumlar.clear();
    _kayitliYorumlar = veri.yorumlar;
  }

  Future<void> _hesabiDegistir(User? hesap, {List<Yapim>? yapimlar}) async {
    final katalog = yapimlar ?? _katalog;
    final veri = hesap == null
        ? (
            yapimlar: katalog,
            begeniler: <String>{},
            favoriler: <String>{},
            yorumlar: <String, List<Yorum>>{},
          )
        : await _FirestoreKayitlari(hesap.uid)
              ._yukle(katalog, _hesapAdi(hesap));
    if (!mounted) return;
    setState(() {
      _hesap = hesap;
      _veriyiUygula(veri);
    });
  }

  void _kayitHatasiGoster() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Değişiklik kaydedilemedi. Tekrar dene.')),
    );
  }

  @override
  void dispose() {
    _aramaDenetleyicisi.dispose();
    super.dispose();
  }

  void _profiliAc() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            _ProfilEkrani(hesap: _hesap, onOturumDegisti: _hesabiDegistir),
      ),
    );
  }

  String _aramaIcinDuzenle(String metin) {
    const harfler = {
      'ç': 'c',
      'ğ': 'g',
      'ı': 'i',
      'ö': 'o',
      'ş': 's',
      'ü': 'u',
      'â': 'a',
      'î': 'i',
      'û': 'u',
    };
    return metin
        .replaceAll('İ', 'i')
        .toLowerCase()
        .replaceAllMapped(RegExp('[çğıöşüâîû]'), (eslesme) {
          return harfler[eslesme[0]]!;
        })
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  void _kategoriyiSec(KategoriSecimi secim) {
    setState(() {
      _sekme = 0;
      _filtre = secim;
      _anaSayfaTuru = secim.tur;
      _yapimKokeni = YapimKokeni.yabanci;
    });
  }

  Future<void> _afisDetayiniAc(Yapim yapim) async {
    if (_basiliYapim != null) return;
    final sekme = _sekme;
    final filtre = _filtre;
    setState(() => _basiliYapim = yapim);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;

    setState(() => _basiliYapim = null);
    if (_sekme == sekme &&
        _filtre == filtre &&
        ModalRoute.of(context)?.isCurrent == true) {
      _detayAc(yapim);
    }
  }

  List<Yorum> _ornekYorumlariAl(Yapim yapim) {
    if (yapim.tur == YapiTuru.film && yapim.ad == 'Gladyatör') {
      return _gladyatorYorumlari;
    }

    final metinler = switch (yapim.tur) {
      YapiTuru.film => _filmOrnekYorumlari[yapim.ad],
      YapiTuru.dizi => _diziOrnekYorumlari[yapim.ad],
    };
    if (metinler == null) return [];

    return [
      for (final (index, metin) in metinler.indexed)
        (
          id: null,
          yazar: _gladyatorYorumlari[index].yazar,
          tarih: _gladyatorYorumlari[index].tarih,
          metin: metin,
          ornek: true,
        ),
    ];
  }

  void _detayAc(Yapim yapim) {
    FocusManager.instance.primaryFocus?.unfocus();
    final hesap = _hesap;
    final kayitlar = hesap == null ? null : _FirestoreKayitlari(hesap.uid);
    final yorumYazari = hesap == null ? 'Sen' : _hesapAdi(hesap);
    bool kayitIzniVar() {
      if (!widget.bulut || kayitlar != null) return true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kaydetmek için Profil’den Google hesabınla giriş yap.',
          ),
        ),
      );
      return false;
    }

    final yorumlar = _yorumlar.putIfAbsent(
      yapim,
      () => [
        ...?_kayitliYorumlar.remove(yapim.kimlik),
        ..._ornekYorumlariAl(yapim),
      ],
    );
    var yorumGonderimSayisi = 0;
    var yorumGonderiliyor = false;
    final bekleyenKayitlar = <_KayitTuru>{};

    Future<void> kaydiDegistir(
      BuildContext detayContext,
      StateSetter detayiGuncelle,
      _KayitTuru tur,
      bool secili,
    ) async {
      if (!kayitIzniVar() || !bekleyenKayitlar.add(tur)) return;
      try {
        await kayitlar?._kaydiGuncelle(yapim, tur, secili);
        if (!mounted || hesap?.uid != _hesap?.uid) return;
        final liste = tur == _KayitTuru.begeni ? _begenilenler : _favoriler;
        setState(() => _listeyiGuncelle(liste, yapim, secili));
        if (detayContext.mounted) detayiGuncelle(() {});
      } catch (_) {
        if (mounted) _kayitHatasiGoster();
      } finally {
        bekleyenKayitlar.remove(tur);
      }
    }

    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, detayiGuncelle) => Scaffold(
            appBar: AppBar(title: Text(yapim.ad)),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SizedBox(height: 220, child: _Afis(yapim: yapim)),
                const SizedBox(height: 20),
                Text(
                  yapim.ad,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text('${yapim.yil} · ${yapim.kategori.baslik}'),
                const SizedBox(height: 12),
                Text(yapim.konu),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Beğen'),
                      showCheckmark: false,
                      avatar: _begenilenler.contains(yapim)
                          ? const Icon(Icons.favorite, color: Colors.redAccent)
                          : const Icon(Icons.favorite_border),
                      selected: _begenilenler.contains(yapim),
                      onSelected: (secili) => kaydiDegistir(
                        context,
                        detayiGuncelle,
                        _KayitTuru.begeni,
                        secili,
                      ),
                    ),
                    FilterChip(
                      label: const Text('Favorilere ekle'),
                      showCheckmark: false,
                      avatar: _favoriler.contains(yapim)
                          ? const Icon(Icons.star, color: Colors.amber)
                          : const Icon(Icons.star_border),
                      selected: _favoriler.contains(yapim),
                      onSelected: (secili) => kaydiDegistir(
                        context,
                        detayiGuncelle,
                        _KayitTuru.favori,
                        secili,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'İzleyici yorumları',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: ValueKey(yorumGonderimSayisi),
                  maxLength: 500,
                  textInputAction: TextInputAction.send,
                  decoration: const InputDecoration(
                    labelText: 'Yorum yaz',
                    border: OutlineInputBorder(),
                  ),
                  onFieldSubmitted: (metin) async {
                    final yorum = metin.trim();
                    if (yorum.isEmpty || yorumGonderiliyor || !kayitIzniVar()) {
                      return;
                    }
                    yorumGonderiliyor = true;
                    final tarih = DateTime.now();
                    try {
                      final id = await kayitlar?._yorumEkle(
                        yapim,
                        yorum,
                        tarih,
                      );
                      yorumlar.insert(0, (
                        id: id,
                        yazar: yorumYazari,
                        tarih: tarih,
                        metin: yorum,
                        ornek: false,
                      ));
                      if (context.mounted) {
                        detayiGuncelle(() => yorumGonderimSayisi++);
                      }
                    } catch (_) {
                      if (mounted) _kayitHatasiGoster();
                    } finally {
                      yorumGonderiliyor = false;
                    }
                  },
                ),
                for (final yorum in yorumlar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(yorum.yazar),
                        trailing: yorum.ornek
                            ? null
                            : PopupMenuButton<String>(
                                tooltip: 'Yorum seçenekleri',
                                icon: const Icon(Icons.more_vert),
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'sil',
                                    child: Text('Sil'),
                                  ),
                                ],
                                onSelected: (_) async {
                                  try {
                                    final id = yorum.id;
                                    if (id != null) {
                                      await kayitlar?._yorumSil(id);
                                    }
                                    yorumlar.remove(yorum);
                                    if (context.mounted) detayiGuncelle(() {});
                                  } catch (_) {
                                    if (mounted) _kayitHatasiGoster();
                                  }
                                },
                              ),
                        subtitle: Text(
                          '${yorum.tarih.day}.${yorum.tarih.month}.${yorum.tarih.year}'
                          '${yorum.ornek ? ' · Örnek yorum' : ''}\n${yorum.metin}',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _listeyiGuncelle(Set<Yapim> liste, Yapim yapim, bool secili) {
    if (secili) {
      liste.add(yapim);
    } else {
      liste.remove(yapim);
    }
  }

  List<Widget> _bolumler(double ekranYuksekligi) {
    if (!_katalogHazir) {
      if (_yuklemeHatasi) {
        return [
          const Text('Firestore kataloğu açılamadı.'),
          TextButton(
            onPressed: () {
              setState(() => _yuklemeHatasi = false);
              _veriyiYukle();
            },
            child: const Text('Tekrar dene'),
          ),
        ];
      }
      return [const Center(child: CircularProgressIndicator())];
    }
    final filtre = _filtre;
    final sorgu = _aramaIcinDuzenle(_aramaDenetleyicisi.text);
    if (sorgu.isNotEmpty) {
      return [
        _izgara(
          'Arama sonuçları',
          _katalog.where(
            (yapim) => _aramaIcinDuzenle(yapim.ad).contains(sorgu),
          ),
          bosMesaj: 'Bu adla eşleşen film veya dizi yok.',
        ),
      ];
    }
    if (_sekme == 1) {
      return [
        _izgara(
          'Beğenilenler',
          _begenilenler,
          bosMesaj: 'Henüz beğenilen yapım yok.',
        ),
      ];
    }
    if (_sekme == 2) {
      return [
        _izgara('Favoriler', _favoriler, bosMesaj: 'Henüz favori yapım yok.'),
      ];
    }
    if (filtre != null) {
      return [
        _izgara(
          '${filtre.kategori.baslik} ${filtre.tur.filtreBasligi}',
          _katalog.where(
            (yapim) =>
                yapim.tur == filtre.tur &&
                yapim.kategori == filtre.kategori &&
                yapim.koken == _yapimKokeni,
          ),
          filtreyiTemizle: () => setState(() => _filtre = null),
          kartYuksekligi: ((ekranYuksekligi - 110) / 3).clamp(100.0, 290.0),
          baslikSecenekleri: [
            ChoiceChip(
              label: const Text('Yerli'),
              selected: _yapimKokeni == YapimKokeni.yerli,
              onSelected: (_) => setState(() {
                _yapimKokeni = YapimKokeni.yerli;
              }),
            ),
            ChoiceChip(
              label: const Text('Yabancı'),
              selected: _yapimKokeni == YapimKokeni.yabanci,
              onSelected: (_) => setState(() {
                _yapimKokeni = YapimKokeni.yabanci;
              }),
            ),
          ],
        ),
      ];
    }
    return [
      _anaSayfaVitrini(),
      const SizedBox(height: 24),
      Align(
        alignment: Alignment.centerLeft,
        child: SegmentedButton<YapiTuru>(
          segments: [
            for (final tur in YapiTuru.values)
              ButtonSegment(value: tur, label: Text(tur.baslik)),
          ],
          selected: {_anaSayfaTuru},
          onSelectionChanged: (secim) =>
              setState(() => _anaSayfaTuru = secim.single),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final kategori in Kategori.values)
            ActionChip(
              avatar: Icon(kategori.simge, size: 18),
              label: Text(kategori.baslik),
              onPressed: () =>
                  _kategoriyiSec((tur: _anaSayfaTuru, kategori: kategori)),
            ),
        ],
      ),
      const SizedBox(height: 24),
      _oneriler('Öne çıkan filmler', _onerilenFilmler),
      const SizedBox(height: 24),
      _oneriler('Öne çıkan diziler', _onerilenDiziler),
    ];
  }

  Widget _anaSayfaVitrini() {
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: tema.colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.85,
            child: Image.asset(
              'assets/images/${_vitrinFilmi.afis}',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_vitrinFilmi.ad, style: tema.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${_vitrinFilmi.yil} · ${_vitrinFilmi.kategori.baslik} · Film',
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: tema.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(_vitrinFilmi.konu),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _detayAc(_vitrinFilmi),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Detayı gör'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _oneriler(String baslik, List<Yapim> yapimlar) {
    final etiketYuksekligi = MediaQuery.textScalerOf(context).scale(14) * 2.8;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(baslik, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SizedBox(
          height: 128 + etiketYuksekligi + 20,
          child: ListView.separated(
            key: PageStorageKey(baslik),
            scrollDirection: Axis.horizontal,
            itemCount: yapimlar.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) => SizedBox(
              width: 148,
              child: _yapimKarti(yapimlar[index], yataySatirda: true),
            ),
          ),
        ),
      ],
    );
  }

  Widget _izgara(
    String baslik,
    Iterable<Yapim> yapimlar, {
    String bosMesaj = 'Bu kategoride yapım yok.',
    VoidCallback? filtreyiTemizle,
    List<Widget> baslikSecenekleri = const [],
    double kartYuksekligi = 190,
  }) {
    final liste = yapimlar.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(baslik, style: Theme.of(context).textTheme.titleLarge),
                  ...baslikSecenekleri,
                ],
              ),
            ),
            if (filtreyiTemizle != null)
              IconButton(
                tooltip: 'Filtreyi temizle',
                onPressed: filtreyiTemizle,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (liste.isEmpty)
          Text(bosMesaj)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: liste.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: kartYuksekligi,
            ),
            itemBuilder: (context, index) => _yapimKarti(liste[index]),
          ),
        const SizedBox(height: 26),
      ],
    );
  }

  Widget _yapimKarti(Yapim yapim, {bool yataySatirda = false}) {
    final afisli = yapim.afis != null;
    return Card(
      color: const Color(0xFF361821),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        splashFactory: afisli ? NoSplash.splashFactory : null,
        highlightColor: afisli ? Colors.transparent : null,
        onTap: afisli ? () => _afisDetayiniAc(yapim) : () => _detayAc(yapim),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedScale(
                scale: _basiliYapim == yapim ? 0.96 : 1.0,
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOut,
                child: Material(
                  type: MaterialType.transparency,
                  child: _Afis(yapim: yapim, yataySatirda: yataySatirda),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                yapim.ad,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: _profiliAc,
            icon: Icon(
              _hesap == null
                  ? Icons.account_circle_outlined
                  : Icons.account_circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        title: Row(
          children: [
            const Text('CINÉRA'),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _aramaDenetleyicisi,
                textInputAction: TextInputAction.search,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Film veya dizi ara',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _aramaDenetleyicisi.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          onPressed: () => setState(_aramaDenetleyicisi.clear),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                  isDense: true,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainer,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() => _sekme = 0),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: LayoutBuilder(
            builder: (context, alan) => ListView(
              key: ValueKey((_sekme, _filtre, _aramaDenetleyicisi.text.trim())),
              padding: const EdgeInsets.all(16),
              children: _bolumler(alan.maxHeight),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _sekme,
        onDestinationSelected: (sekme) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() {
            _aramaDenetleyicisi.clear();
            _sekme = sekme;
            if (sekme == 0) _filtre = null;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Beğenilenler',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            label: 'Favoriler',
          ),
        ],
      ),
    );
  }
}

class _ProfilEkrani extends StatefulWidget {
  const _ProfilEkrani({required this.hesap, required this.onOturumDegisti});

  final User? hesap;
  final Future<void> Function(User?) onOturumDegisti;

  @override
  State<_ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<_ProfilEkrani> {
  static Future<void>? _googleHazirlik;
  late User? _hesap = widget.hesap;
  bool _islemSuruyor = false;
  String? _mesaj;

  Future<void> _oturumuDegistir() async {
    if (_islemSuruyor) return;
    final oturum = _googleOturumu;
    if (oturum == null) {
      setState(() => _mesaj = 'Google girişi için Firebase kurulumu gerekli.');
      return;
    }

    final cikis = _hesap != null;
    setState(() {
      _islemSuruyor = true;
      _mesaj = null;
    });
    try {
      final google = GoogleSignIn.instance;
      try {
        await (_googleHazirlik ??= google.initialize());
      } catch (_) {
        _googleHazirlik = null;
        rethrow;
      }
      User? hesap;
      if (cikis) {
        await google.signOut();
        await oturum.signOut();
        await widget.onOturumDegisti(null);
      } else {
        final secim = await google.authenticate();
        final kimlik = GoogleAuthProvider.credential(
          idToken: secim.authentication.idToken,
        );
        hesap = (await oturum.signInWithCredential(kimlik)).user;
        if (hesap == null) throw StateError('Google hesabı alınamadı.');
        try {
          await widget.onOturumDegisti(hesap);
        } catch (_) {
          await oturum.signOut();
          rethrow;
        }
      }
      if (mounted) setState(() => _hesap = hesap);
    } on GoogleSignInException catch (hata) {
      if (mounted && hata.code != GoogleSignInExceptionCode.canceled) {
        setState(() => _mesaj = 'Google işlemi tamamlanamadı. Tekrar dene.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _mesaj = 'Oturum işlemi tamamlanamadı. Tekrar dene.');
      }
    } finally {
      if (mounted) setState(() => _islemSuruyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hesap = _hesap;
    final mesaj = _mesaj;

    return PopScope(
      canPop: !_islemSuruyor,
      child: Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  Card(
                    color: tema.colorScheme.surfaceContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 34,
                              backgroundColor:
                                  tema.colorScheme.primaryContainer,
                              foregroundColor:
                                  tema.colorScheme.onPrimaryContainer,
                              child: const Icon(Icons.person_outline, size: 36),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            hesap == null
                                ? 'CINÉRA’ya giriş yap'
                                : _hesapAdi(hesap),
                            textAlign: TextAlign.center,
                            style: tema.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            hesap == null
                                ? 'Beğenilerini, favorilerini ve yorumlarını hesabında sakla.'
                                : 'Google hesabınla giriş yaptın.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: _islemSuruyor ? null : _oturumuDegistir,
                            icon: Icon(
                              hesap == null
                                  ? Icons.account_circle_outlined
                                  : Icons.logout,
                            ),
                            label: Text(
                              hesap == null
                                  ? 'Google ile giriş yap'
                                  : 'Çıkış yap',
                            ),
                          ),
                          if (_islemSuruyor) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(),
                          ],
                          if (mesaj != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              mesaj,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: tema.colorScheme.error),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Afis extends StatelessWidget {
  const _Afis({required this.yapim, this.yataySatirda = false});

  final Yapim yapim;
  final bool yataySatirda;

  @override
  Widget build(BuildContext context) {
    final afis = yapim.afis;
    if (afis != null) {
      return Padding(
        padding: EdgeInsets.only(top: yataySatirda ? 0 : 20),
        child: Ink.image(
          image: AssetImage('assets/images/$afis'),
          width: double.infinity,
          fit: yataySatirda ? BoxFit.cover : BoxFit.fill,
        ),
      );
    }

    return Ink(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [yapim.kategori.renk, const Color(0xff21192e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(child: Icon(yapim.kategori.simge, size: 42)),
    );
  }
}
