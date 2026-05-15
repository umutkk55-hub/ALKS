import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

// ════════════════════════════════════════════════════════════════
// TÜRKİYE İL/İLÇE VERİSİ (hardcoded - offline çalışır)
// ════════════════════════════════════════════════════════════════

const Map<String, List<String>> turkiyeIlIlce = {
  'Adana': ['Aladağ','Ceyhan','Çukurova','Feke','İmamoğlu','Karaisalı','Karataş','Kozan','Pozantı','Saimbeyli','Sarıçam','Seyhan','Tufanbeyli','Yumurtalık','Yüreğir'],
  'Adıyaman': ['Besni','Çelikhan','Gerger','Gölbaşı','Kahta','Merkez','Samsat','Sincik','Tut'],
  'Afyonkarahisar': ['Başmakçı','Bayat','Bolvadin','Çay','Çobanlar','Dazkırı','Dinar','Emirdağ','Evciler','Hocalar','İhsaniye','İscehisar','Kızılören','Merkez','Sandıklı','Sinanpaşa','Sultandağı','Şuhut'],
  'Ağrı': ['Diyadin','Doğubayazıt','Eleşkirt','Hamur','Merkez','Patnos','Taşlıçay','Tutak'],
  'Aksaray': ['Ağaçören','Eskil','Gülağaç','Güzelyurt','Merkez','Ortaköy','Sarıyahşi','Sultanhanı'],
  'Amasya': ['Göynücek','Gümüşhacıköy','Hamamözü','Merkez','Merzifon','Suluova','Taşova'],
  'Ankara': ['Altındağ','Ayaş','Bala','Beypazarı','Çamlıdere','Çankaya','Çubuk','Elmadağ','Etimesgut','Evren','Gölbaşı','Güdül','Haymana','Kalecik','Kahramankazan','Keçiören','Kızılcahamam','Mamak','Nallıhan','Polatlı','Pursaklar','Sincan','Şereflikoçhisar','Yenimahalle'],
  'Antalya': ['Akseki','Aksu','Alanya','Demre','Döşemealtı','Elmalı','Finike','Gazipaşa','Gündoğmuş','İbradı','Kaş','Kemer','Kepez','Konyaaltı','Korkuteli','Kumluca','Manavgat','Muratpaşa','Serik'],
  'Ardahan': ['Çıldır','Damal','Göle','Hanak','Merkez','Posof'],
  'Artvin': ['Ardanuç','Arhavi','Borçka','Hopa','Kemalpaşa','Merkez','Murgul','Şavşat','Yusufeli'],
  'Aydın': ['Bozdoğan','Buharkent','Çine','Didim','Efeler','Germencik','İncirliova','Karacasu','Karpuzlu','Koçarlı','Köşk','Kuşadası','Kuyucak','Nazilli','Söke','Sultanhisar','Yenipazar'],
  'Balıkesir': ['Altıeylül','Ayvalık','Balya','Bandırma','Bigadiç','Burhaniye','Dursunbey','Edremit','Erdek','Gömeç','Gönen','Havran','İvrindi','Karesi','Kepsut','Manyas','Marmara','Savaştepe','Sındırgı','Susurluk'],
  'Bartın': ['Arit','Kurucaşile','Merkez','Ulus'],
  'Batman': ['Beşiri','Gercüş','Hasankeyf','Kozluk','Merkez','Sason'],
  'Bayburt': ['Aydıntepe','Demirözü','Merkez'],
  'Bilecik': ['Bozüyük','Gölpazarı','İnhisar','Merkez','Osmaneli','Pazaryeri','Söğüt','Yenipazar'],
  'Bingöl': ['Adaklı','Genç','Karlıova','Kiğı','Merkez','Solhan','Yayladere','Yedisu'],
  'Bitlis': ['Adilcevaz','Ahlat','Güroymak','Hizan','Merkez','Mutki','Tatvan'],
  'Bolu': ['Dörtdivan','Gerede','Göynük','Kıbrıscık','Mengen','Merkez','Mudurnu','Seben','Yeniçağa'],
  'Burdur': ['Ağlasun','Altınyayla','Bucak','Çavdır','Çeltikçi','Gölhisar','Karamanlı','Kemer','Merkez','Tefenni','Yeşilova'],
  'Bursa': ['Büyükorhan','Gemlik','Gürsu','Harmancık','İnegöl','İznik','Karacabey','Keles','Kestel','Mudanya','Mustafakemalpaşa','Nilüfer','Orhaneli','Orhangazi','Osmangazi','Yenişehir','Yıldırım'],
  'Çanakkale': ['Ayvacık','Bayramiç','Biga','Bozcaada','Çan','Eceabat','Ezine','Gelibolu','Gökçeada','Lapseki','Merkez','Yenice'],
  'Çankırı': ['Atkaracalar','Bayramören','Çerkeş','Eldivan','Ilgaz','Kızılırmak','Korgun','Kurşunlu','Merkez','Orta','Şabanözü','Yapraklı'],
  'Çorum': ['Alaca','Bayat','Boğazkale','Dodurga','İskilip','Kargı','Laçin','Merkez','Mecitözü','Oğuzlar','Ortaköy','Osmancık','Sungurlu','Uğurludağ'],
  'Denizli': ['Acıpayam','Babadağ','Baklan','Bekilli','Beyağaç','Bozkurt','Buldan','Çal','Çameli','Çardak','Çivril','Güney','Honaz','Kale','Merkez','Pamukkale','Sarayköy','Serinhisar','Tavas'],
  'Diyarbakır': ['Bağlar','Bismil','Çermik','Çınar','Çüngüş','Dicle','Eğil','Ergani','Hani','Hazro','Kayapınar','Kocaköy','Kulp','Lice','Merkez','Silvan','Sur','Yenişehir'],
  'Düzce': ['Akçakoca','Cumayeri','Çilimli','Gölyaka','Gümüşova','Kaynaşlı','Merkez','Yığılca'],
  'Edirne': ['Enez','Havsa','İpsala','Keşan','Lalapaşa','Meriç','Merkez','Süloğlu','Uzunköprü'],
  'Elazığ': ['Ağın','Alacakaya','Arıcak','Baskil','Karakoçan','Keban','Kovancılar','Maden','Merkez','Palu','Sivrice'],
  'Erzincan': ['Çayırlı','İliç','Kemah','Kemaliye','Merkez','Otlukbeli','Refahiye','Tercan','Üzümlü'],
  'Erzurum': ['Aşkale','Aziziye','Çat','Hınıs','Horasan','İspir','Karaçoban','Karayazı','Köprüköy','Merkez','Narman','Oltu','Olur','Palandöken','Pasinler','Pazaryolu','Şenkaya','Tekman','Tortum','Uzundere','Yakutiye'],
  'Eskişehir': ['Alpu','Beylikova','Çifteler','Günyüzü','Han','İnönü','Mahmudiye','Mihalgazi','Mihalıççık','Merkez','Odunpazarı','Sarıcakaya','Seyitgazi','Sivrihisar','Tepebaşı'],
  'Gaziantep': ['Araban','İslahiye','Karkamış','Merkez','Nurdağı','Oğuzeli','Şahinbey','Şehitkamil','Yavuzeli'],
  'Giresun': ['Alucra','Bulancak','Çamoluk','Çanakçı','Dereli','Doğankent','Espiye','Eynesil','Görele','Güce','Keşap','Merkez','Piraziz','Şebinkarahisar','Tirebolu','Yağlıdere'],
  'Gümüşhane': ['Kelkit','Köse','Kürtün','Merkez','Şiran','Torul'],
  'Hakkari': ['Çukurca','Derecik','Merkez','Şemdinli','Yüksekova'],
  'Hatay': ['Altınözü','Antakya','Arsuz','Belen','Defne','Dörtyol','Erzin','Hassa','İskenderun','Kırıkhan','Kumlu','Mandacı','Merkez','Payas','Reyhanlı','Samandağ','Yayladağı'],
  'Iğdır': ['Aralık','Karakoyunlu','Merkez','Tuzluca'],
  'Isparta': ['Aksu','Atabey','Eğirdir','Gelendost','Gönen','Keçiborlu','Merkez','Senirkent','Sütçüler','Şarkikaraağaç','Uluborlu','Yalvaç','Yenişarbademli'],
  'İstanbul': ['Adalar','Arnavutköy','Ataşehir','Avcılar','Bağcılar','Bahçelievler','Bakırköy','Başakşehir','Bayrampaşa','Beşiktaş','Beykoz','Beylikdüzü','Beyoğlu','Büyükçekmece','Çatalca','Çekmeköy','Esenler','Esenyurt','Eyüpsultan','Fatih','Gaziosmanpaşa','Güngören','Kadıköy','Kağıthane','Kartal','Küçükçekmece','Maltepe','Pendik','Sancaktepe','Sarıyer','Silivri','Sultanbeyli','Sultangazi','Şile','Şişli','Tuzla','Ümraniye','Üsküdar','Zeytinburnu'],
  'İzmir': ['Aliağa','Balçova','Bayındır','Bayraklı','Bergama','Beydağ','Bornova','Buca','Çeşme','Çiğli','Dikili','Foça','Gaziemir','Güzelbahçe','Karabağlar','Karaburun','Karşıyaka','Kemalpaşa','Kınık','Kiraz','Konak','Menderes','Menemen','Narlıdere','Ödemiş','Selçuk','Seferihisar','Tire','Torbalı','Urla'],
  'Kahramanmaraş': ['Afşin','Andırın','Çağlayancerit','Dulkadiroğlu','Ekinözü','Elbistan','Göksun','Merkez','Nurhak','Onikişubat','Pazarcık','Türkoğlu'],
  'Karabük': ['Eflani','Eskipazar','Merkez','Ovacık','Safranbolu','Yenice'],
  'Karaman': ['Ayrancı','Başyayla','Ermenek','Kazımkarabekir','Merkez','Sarıveliler'],
  'Kars': ['Akyaka','Arpaçay','Digor','Kağızman','Merkez','Sarıkamış','Selim','Susuz'],
  'Kastamonu': ['Abana','Ağlı','Araç','Azdavay','Bozkurt','Cide','Çatalzeytin','Daday','Devrekani','Doğanyurt','Hanönü','İhsangazi','İnebolu','Küre','Merkez','Pınarbaşı','Seydiler','Şenpazar','Taşköprü','Tosya'],
  'Kayseri': ['Akkışla','Bünyan','Develi','Felahiye','Hacılar','İncesu','Kocasinan','Melikgazi','Özvatan','Pınarbaşı','Sarıoğlan','Sarız','Talas','Tomarza','Yahyalı','Yeşilhisar'],
  'Kilis': ['Elbeyli','Merkez','Musabeyli','Polateli'],
  'Kırıkkale': ['Bahşili','Balışeyh','Çelebi','Delice','Karakeçili','Keskin','Merkez','Sulakyurt','Yahşihan'],
  'Kırklareli': ['Babaeski','Demirköy','Kofçaz','Lüleburgaz','Merkez','Pehlivanköy','Pınarhisar','Vize'],
  'Kırşehir': ['Akçakent','Akpınar','Boztepe','Çiçekdağı','Kaman','Merkez','Mucur'],
  'Kocaeli': ['Başiskele','Çayırova','Darıca','Derince','Dilovası','Gebze','Gölcük','İzmit','Kandıra','Karamürsel','Kartepe','Körfez'],
  'Konya': ['Ahırlı','Akören','Akşehir','Altınekin','Beyşehir','Bozkır','Cihanbeyli','Çeltik','Çumra','Derbent','Derebucak','Doğanhisar','Emirgazi','Ereğli','Güneysınır','Hadim','Halkapınar','Hüyük','Ilgın','Kadınhanı','Karapınar','Karatay','Kulu','Meram','Sarayönü','Selçuklu','Seydişehir','Taşkent','Tuzlukçu','Yalıhüyük','Yunak'],
  'Kütahya': ['Altıntaş','Aslanapa','Çavdarhisar','Domaniç','Dumlupınar','Emet','Gediz','Hisarcık','Merkez','Pazarlar','Simav','Şaphane','Tavşanlı'],
  'Malatya': ['Akçadağ','Arapgir','Arguvan','Battalgazi','Darende','Doğanşehir','Doğanyol','Hekimhan','Kale','Kuluncak','Pütürge','Merkez','Yazıhan','Yeşilyurt'],
  'Manisa': ['Ahmetli','Akhisar','Alaşehir','Demirci','Gölmarmara','Gördes','Kırkağaç','Köprübaşı','Kula','Merkez','Salihli','Sarıgöl','Saruhanlı','Selendi','Soma','Şehzadeler','Turgutlu','Yunusemre'],
  'Mardin': ['Artuklu','Dargeçit','Derik','Kızıltepe','Mazıdağı','Merkez','Midyat','Nusaybin','Ömerli','Savur','Yeşilli'],
  'Mersin': ['Akdeniz','Anamur','Aydıncık','Bozyazı','Çamlıyayla','Erdemli','Gülnar','Mezitli','Mut','Silifke','Tarsus','Toroslar','Yenişehir'],
  'Muğla': ['Bodrum','Dalaman','Datça','Fethiye','Kavaklıdere','Köyceğiz','Marmaris','Menteşe','Milas','Ortaca','Seydikemer','Ula','Yatağan'],
  'Muş': ['Bulanık','Hasköy','Korkut','Malazgirt','Merkez','Varto'],
  'Nevşehir': ['Acıgöl','Avanos','Derinkuyu','Gülşehir','Hacıbektaş','Kozaklı','Merkez','Ürgüp'],
  'Niğde': ['Altunhisar','Bor','Çamardı','Çiftlik','Merkez','Ulukışla'],
  'Ordu': ['Akkuş','Altınordu','Aybastı','Çamaş','Çatalpınar','Çaybaşı','Fatsa','Gölköy','Gülyalı','Gürgentepe','İkizce','Kabadüz','Kabataş','Korgan','Kumru','Mesudiye','Perşembe','Ulubey','Ünye'],
  'Osmaniye': ['Bahçe','Düziçi','Hasanbeyli','Kadirli','Merkez','Sumbas','Toprakkale'],
  'Rize': ['Ardeşen','Çamlıhemşin','Çayeli','Derepazarı','Fındıklı','Güneysu','Hemşin','İkizdere','İyidere','Kalkandere','Merkez','Pazar'],
  'Sakarya': ['Adapazarı','Akyazı','Arifiye','Erenler','Ferizli','Geyve','Hendek','Karapürçek','Karasu','Kaynarca','Kocaali','Merkez','Mithatpaşa','Pamukova','Sapanca','Serdivan','Söğütlü','Taraklı'],
  'Samsun': ['19 Mayıs','Alaçam','Asarcık','Atakum','Ayvacık','Bafra','Canik','Çarşamba','Havza','İlkadım','Kavak','Ladik','Merkez','Ondokuzmayıs','Salıpazarı','Tekkeköy','Terme','Vezirköprü','Yakakent'],
  'Siirt': ['Baykan','Eruh','Kurtalan','Merkez','Pervari','Şirvan','Tillo'],
  'Sinop': ['Ayancık','Boyabat','Dikmen','Durağan','Erfelek','Gerze','Merkez','Saraydüzü','Türkeli'],
  'Sivas': ['Akıncılar','Altınyayla','Divriği','Doğanşar','Gemerek','Gölova','Hafik','İmranlı','Kangal','Koyulhisar','Merkez','Suşehri','Şarkışla','Ulaş','Yıldızeli','Zara'],
  'Şanlıurfa': ['Akçakale','Birecik','Bozova','Ceylanpınar','Eyyübiye','Halfeti','Haliliye','Harran','Hilvan','Karaköprü','Merkez','Siverek','Suruç','Viranşehir'],
  'Şırnak': ['Beytüşşebap','Cizre','Güçlükonak','İdil','Merkez','Silopi','Uludere'],
  'Tekirdağ': ['Çerkezköy','Çorlu','Ergene','Hayrabolu','Kapaklı','Malkara','Marmaraereğlisi','Merkez','Muratlı','Saray','Süleymanpaşa','Şarköy'],
  'Tokat': ['Almus','Artova','Başçiftlik','Erbaa','Merkez','Niksar','Pazar','Reşadiye','Sulusaray','Turhal','Yeşilyurt','Zile'],
  'Trabzon': ['Akçaabat','Araklı','Arsin','Beşikdüzü','Çarşıbaşı','Çaykara','Dernekpazarı','Düzköy','Hayrat','Köprübaşı','Maçka','Merkez','Of','Ortahisar','Sürmene','Şalpazarı','Tonya','Vakfıkebir','Yomra'],
  'Tunceli': ['Çemişgezek','Hozat','Mazgirt','Merkez','Nazımiye','Ovacık','Pertek','Pülümür'],
  'Uşak': ['Banaz','Eşme','Karahallı','Merkez','Sivaslı','Ulubey'],
  'Van': ['Bahçesaray','Başkale','Çaldıran','Çatak','Edremit','Erciş','Gevaş','Gürpınar','İpekyolu','Merkez','Muradiye','Özalp','Saray','Tuşba'],
  'Yalova': ['Altınova','Armutlu','Çiftlikköy','Çınarcık','Merkez','Termal'],
  'Yozgat': ['Akdağmadeni','Aydıncık','Boğazlıyan','Çandır','Çayıralan','Çekerek','Kadışehri','Merkez','Saraykent','Sarıkaya','Şefaatli','Sorgun','Yenifakılı','Yerköy'],
  'Zonguldak': ['Alaplı','Çaycuma','Devrek','Ereğli','Gökçebey','Kilimli','Kozlu','Merkez'],
};

const Map<String, LatLng> ilKoordinatlari = {
  'Adana': LatLng(37.0000, 35.3213), 'Adıyaman': LatLng(37.7648, 38.2786),
  'Afyonkarahisar': LatLng(38.7507, 30.5567), 'Ağrı': LatLng(39.7191, 43.0503),
  'Aksaray': LatLng(38.3682, 34.0370), 'Amasya': LatLng(40.6499, 35.8353),
  'Ankara': LatLng(39.9334, 32.8597), 'Antalya': LatLng(36.8969, 30.7133),
  'Ardahan': LatLng(41.1105, 42.7022), 'Artvin': LatLng(41.1828, 41.8183),
  'Aydın': LatLng(37.8444, 28.2663), 'Balıkesir': LatLng(39.6484, 27.8826),
  'Bartın': LatLng(41.6344, 32.3375), 'Batman': LatLng(37.8812, 41.1351),
  'Bayburt': LatLng(40.2552, 40.2249), 'Bilecik': LatLng(40.1440, 29.9792),
  'Bingöl': LatLng(38.8855, 40.4988), 'Bitlis': LatLng(38.4006, 42.1095),
  'Bolu': LatLng(40.7359, 31.6061), 'Burdur': LatLng(37.7205, 30.2908),
  'Bursa': LatLng(40.1826, 29.0665), 'Çanakkale': LatLng(40.1553, 26.4142),
  'Çankırı': LatLng(40.6013, 33.6134), 'Çorum': LatLng(40.5506, 34.9556),
  'Denizli': LatLng(37.7765, 29.0864), 'Diyarbakır': LatLng(37.9144, 40.2306),
  'Düzce': LatLng(40.8438, 31.1565), 'Edirne': LatLng(41.6818, 26.5623),
  'Elazığ': LatLng(38.6810, 39.2264), 'Erzincan': LatLng(39.7500, 39.5000),
  'Erzurum': LatLng(39.9000, 41.2700), 'Eskişehir': LatLng(39.7767, 30.5206),
  'Gaziantep': LatLng(37.0662, 37.3833), 'Giresun': LatLng(40.9128, 38.3895),
  'Gümüşhane': LatLng(40.4386, 39.5086), 'Hakkari': LatLng(37.5744, 43.7408),
  'Hatay': LatLng(36.4018, 36.3498), 'Iğdır': LatLng(39.9237, 44.0450),
  'Isparta': LatLng(37.7648, 30.5566), 'İstanbul': LatLng(41.0082, 28.9784),
  'İzmir': LatLng(38.4192, 27.1287), 'Kahramanmaraş': LatLng(37.5858, 36.9371),
  'Karabük': LatLng(41.2061, 32.6204), 'Karaman': LatLng(37.1759, 33.2287),
  'Kars': LatLng(40.6013, 43.0975), 'Kastamonu': LatLng(41.3887, 33.7827),
  'Kayseri': LatLng(38.7205, 35.4826), 'Kilis': LatLng(36.7184, 37.1212),
  'Kırıkkale': LatLng(39.8468, 33.5153), 'Kırklareli': LatLng(41.7333, 27.2167),
  'Kırşehir': LatLng(39.1425, 34.1709), 'Kocaeli': LatLng(40.8533, 29.8815),
  'Konya': LatLng(37.8746, 32.4932), 'Kütahya': LatLng(39.4167, 29.9833),
  'Malatya': LatLng(38.3552, 38.3095), 'Manisa': LatLng(38.6191, 27.4289),
  'Mardin': LatLng(37.3212, 40.7245), 'Mersin': LatLng(36.8000, 34.6333),
  'Muğla': LatLng(37.2153, 28.3636), 'Muş': LatLng(38.7432, 41.4934),
  'Nevşehir': LatLng(38.6939, 34.6857), 'Niğde': LatLng(37.9667, 34.6833),
  'Ordu': LatLng(40.9862, 37.8797), 'Osmaniye': LatLng(37.0742, 36.2464),
  'Rize': LatLng(41.0201, 40.5234), 'Sakarya': LatLng(40.7569, 30.3781),
  'Samsun': LatLng(41.2867, 36.3300), 'Siirt': LatLng(37.9333, 41.9500),
  'Sinop': LatLng(42.0231, 35.1531), 'Sivas': LatLng(39.7477, 37.0179),
  'Şanlıurfa': LatLng(37.1591, 38.7969), 'Şırnak': LatLng(37.5164, 42.4611),
  'Tekirdağ': LatLng(40.9781, 27.5115), 'Tokat': LatLng(40.3167, 36.5500),
  'Trabzon': LatLng(41.0015, 39.7178), 'Tunceli': LatLng(39.1079, 39.5481),
  'Uşak': LatLng(38.6823, 29.4082), 'Van': LatLng(38.5010, 43.4000),
  'Yalova': LatLng(40.6500, 29.2667), 'Yozgat': LatLng(39.8181, 34.8147),
  'Zonguldak': LatLng(41.4564, 31.7987),
};

class SahaSorumlusuScreen extends StatefulWidget {
  const SahaSorumlusuScreen({super.key});

  @override
  State<SahaSorumlusuScreen> createState() => _SahaSorumlusuScreenState();
}

class _SahaSorumlusuScreenState extends State<SahaSorumlusuScreen> {
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Saha Koordinasyon Paneli"),
          backgroundColor: Colors.orange.shade800,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.dashboard), text: "Özet"),
              Tab(icon: Icon(Icons.add_alert), text: "İhtiyaç Bildir"),
              Tab(icon: Icon(Icons.list_alt), text: "Taleplerim"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async => await FirebaseAuth.instance.signOut(),
            )
          ],
        ),
        body: TabBarView(
          children: [
            _DashboardTab(currentUid: currentUid),
            _IhtiyacBildirTab(currentUid: currentUid),
            _TaleplerimTab(currentUid: currentUid),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// DASHBOARD TAB
// ════════════════════════════════════════════════════════════════

class _DashboardTab extends StatelessWidget {
  final String currentUid;
  const _DashboardTab({required this.currentUid});

  Color _aciliyetRengi(String aciliyet) {
    switch (aciliyet) {
      case 'Kritik': return Colors.red;
      case 'Yüksek': return Colors.deepOrange;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SahaDurumKarti(currentUid: currentUid),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('ihtiyac_talepleri')
                .where('sahaUid', isEqualTo: currentUid)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final talepler = snapshot.data!.docs;
              return Column(
                children: [
                  Row(
                    children: [
                      _StatKarti(deger: talepler.length.toString(), etiket: "Toplam", renk: Colors.blue, ikon: Icons.list_alt),
                      const SizedBox(width: 10),
                      _StatKarti(deger: talepler.where((t) => t['durum'] == 'Beklemede').length.toString(), etiket: "Beklemede", renk: Colors.orange, ikon: Icons.hourglass_empty),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StatKarti(deger: talepler.where((t) => t['durum'] == 'Karşılanıyor').length.toString(), etiket: "Karşılanıyor", renk: Colors.purple, ikon: Icons.local_shipping),
                      const SizedBox(width: 10),
                      _StatKarti(deger: talepler.where((t) => t['durum'] == 'Tamamlandı').length.toString(), etiket: "Tamamlandı", renk: Colors.green, ikon: Icons.check_circle),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const Text("Kritik & Acil Talepler", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('ihtiyac_talepleri')
                .where('sahaUid', isEqualTo: currentUid)
                .where('durum', isEqualTo: 'Beklemede')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildBosKart();
              final kritikler = snapshot.data!.docs
                  .where((t) => t['aciliyetSeviyesi'] == 'Kritik' || t['aciliyetSeviyesi'] == 'Yüksek')
                  .toList();
              if (kritikler.isEmpty) return _buildBosKart();
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kritikler.length,
                itemBuilder: (context, i) {
                  final t = kritikler[i];
                  final aciliyet = t['aciliyetSeviyesi'] as String;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _aciliyetRengi(aciliyet).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _aciliyetRengi(aciliyet).withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: _aciliyetRengi(aciliyet), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t['ihtiyacTuru'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text("${t['bolge']} · ${t['miktar']} adet",
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: _aciliyetRengi(aciliyet), borderRadius: BorderRadius.circular(20)),
                          child: Text(aciliyet, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBosKart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade700),
          const SizedBox(width: 8),
          const Text("Bekleyen kritik talep yok."),
        ],
      ),
    );
  }
}

class _SahaDurumKarti extends StatefulWidget {
  final String currentUid;
  const _SahaDurumKarti({required this.currentUid});
  @override
  State<_SahaDurumKarti> createState() => _SahaDurumKartiState();
}

class _SahaDurumKartiState extends State<_SahaDurumKarti> {
  String _secilenDurum = 'Normal';
  final _notController = TextEditingController();
  bool _yukleniyor = false;

  final List<Map<String, dynamic>> durumlar = [
    {'ad': 'Normal', 'renk': Colors.green},
    {'ad': 'Dikkat', 'renk': Colors.orange},
    {'ad': 'Kritik', 'renk': Colors.deepOrange},
    {'ad': 'Acil', 'renk': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final doc = await FirebaseFirestore.instance.collection('saha_durumlar').doc(widget.currentUid).get();
    if (doc.exists && mounted) {
      setState(() {
        _secilenDurum = doc['durum'] ?? 'Normal';
        _notController.text = doc['not'] ?? '';
      });
    }
  }

  Future<void> _guncelle() async {
    setState(() => _yukleniyor = true);
    await FirebaseFirestore.instance.collection('saha_durumlar').doc(widget.currentUid).set({
      'sahaUid': widget.currentUid,
      'durum': _secilenDurum,
      'not': _notController.text.trim(),
      'guncellemeTarihi': FieldValue.serverTimestamp(),
    });
    setState(() => _yukleniyor = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saha durumu güncellendi."), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.orange.shade800),
                const SizedBox(width: 6),
                const Text("Saha Durumu", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: durumlar.map((d) {
                final isSelected = _secilenDurum == d['ad'];
                return GestureDetector(
                  onTap: () => setState(() => _secilenDurum = d['ad']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? (d['renk'] as Color) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? (d['renk'] as Color) : Colors.grey.shade300),
                    ),
                    child: Text(d['ad'], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : Colors.grey.shade700)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(controller: _notController, maxLines: 2, decoration: const InputDecoration(labelText: 'Saha notu', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white),
                icon: _yukleniyor ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.save),
                label: const Text("Durumu Güncelle"),
                onPressed: _yukleniyor ? null : _guncelle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatKarti extends StatelessWidget {
  final String deger;
  final String etiket;
  final Color renk;
  final IconData ikon;
  const _StatKarti({required this.deger, required this.etiket, required this.renk, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: renk.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: renk.withOpacity(0.3))),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: renk.withOpacity(0.2), child: Icon(ikon, color: renk, size: 20)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deger, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: renk)),
                Text(etiket, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// İHTİYAÇ BİLDİR TAB
// ════════════════════════════════════════════════════════════════

class _IhtiyacBildirTab extends StatefulWidget {
  final String currentUid;
  const _IhtiyacBildirTab({required this.currentUid});
  @override
  State<_IhtiyacBildirTab> createState() => _IhtiyacBildirTabState();
}

class _IhtiyacBildirTabState extends State<_IhtiyacBildirTab> {
  final _formKey = GlobalKey<FormState>();
  final _miktarController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _etkilenenKisiController = TextEditingController();

  String? _secilenIl;
  String? _secilenIlce;
  String? _secilenMahalle;
  List<String> _mahalleler = [];
  bool _mahalleYukleniyor = false;

  String _secilenIhtiyacTuru = 'Yiyecek';
  String _secilenAciliyet = 'Orta';
  bool _bozulabilirGerekli = false;
  LatLng? _secilenKonum;

  final List<String> _ihtiyacTurleri = ['Yiyecek','Su','Giysi','Battaniye','İlaç','Tıbbi Malzeme','Çadır','Hijyen Ürünü','Bebek Ürünü','Diğer'];
  final List<Map<String, dynamic>> _aciliyetler = [
    {'ad': 'Düşük', 'renk': Colors.green, 'ikon': Icons.arrow_downward},
    {'ad': 'Orta', 'renk': Colors.blue, 'ikon': Icons.remove},
    {'ad': 'Yüksek', 'renk': Colors.orange, 'ikon': Icons.arrow_upward},
    {'ad': 'Kritik', 'renk': Colors.red, 'ikon': Icons.priority_high},
  ];

  // TurkiyeAPI'den mahalleleri çek (2 adımda: önce ilçe ID, sonra mahalleler)
  Future<void> _mahalleleriCek(String ilce) async {
    setState(() {
      _mahalleYukleniyor = true;
      _mahalleler = [];
      _secilenMahalle = null;
    });

    try {
      // Adım 1: İlçe ID'sini al
      final districtUrl = 'https://api.turkiyeapi.dev/v1/districts?name=${Uri.encodeComponent(ilce)}';
      final districtResponse = await http.get(Uri.parse(districtUrl)).timeout(const Duration(seconds: 10));

      if (districtResponse.statusCode == 200) {
        final districtData = jsonDecode(districtResponse.body);
        final List districts = districtData['data'] ?? [];

        if (districts.isNotEmpty) {
          final districtId = districts.first['id'];

          // Adım 2: İlçe ID'siyle mahalleleri çek
          final neighborhoodUrl = 'https://api.turkiyeapi.dev/v1/neighborhoods?districtId=$districtId&limit=200';
          final neighborhoodResponse = await http.get(Uri.parse(neighborhoodUrl)).timeout(const Duration(seconds: 10));

          if (neighborhoodResponse.statusCode == 200) {
            final neighborhoodData = jsonDecode(neighborhoodResponse.body);
            final List neighborhoods = neighborhoodData['data'] ?? [];
            final isimler = neighborhoods
                .map((n) => n['name'].toString()
                    .replaceAll(' Mah.', '')
                    .replaceAll(' mah.', '')
                    .replaceAll(' Mah', '')
                    .trim())
                .toList()
                .cast<String>();
            isimler.sort();
            setState(() {
              _mahalleler = isimler;
              _mahalleYukleniyor = false;
            });
          } else {
            setState(() => _mahalleYukleniyor = false);
          }
        } else {
          setState(() => _mahalleYukleniyor = false);
        }
      } else {
        setState(() => _mahalleYukleniyor = false);
      }
    } catch (e) {
      debugPrint("Mahalle çekme hatası: $e");
      setState(() => _mahalleYukleniyor = false);
    }
  }

  String get _tamAdres {
    final parts = [_secilenIl, _secilenIlce, _secilenMahalle]
        .where((s) => s != null && s!.isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  Future<void> _haritadanKonumSec() async {
    if (_secilenIl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce il seçin!'), backgroundColor: Colors.orange),
      );
      return;
    }

    LatLng baslangic = ilKoordinatlari[_secilenIl] ?? const LatLng(39.0, 35.0);
    double zoom = 10.0;

    if (_secilenIlce != null) {
      try {
        final locations = await locationFromAddress("$_secilenIlce, $_secilenIl, Türkiye");
        if (locations.isNotEmpty) {
          baslangic = LatLng(locations.first.latitude, locations.first.longitude);
          zoom = 13.0;
        }
      } catch (e) {
        debugPrint("İlçe koordinat hatası: $e");
      }
    }

    if (_secilenMahalle != null) {
      try {
        final locations = await locationFromAddress("$_secilenMahalle, $_secilenIlce, $_secilenIl, Türkiye");
        if (locations.isNotEmpty) {
          baslangic = LatLng(locations.first.latitude, locations.first.longitude);
          zoom = 15.0;
        }
      } catch (e) {
        debugPrint("Mahalle koordinat hatası: $e");
      }
    }

    if (!mounted) return;

    final LatLng? secilen = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _IhtiyacHaritaSecimi(baslangicKonum: baslangic, baslangicZoom: zoom),
      ),
    );

    if (secilen != null) setState(() => _secilenKonum = secilen);
  }

  Future<void> _ihtiyaciBildir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_secilenIl == null || _secilenIlce == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen il ve ilçe seçin!'), backgroundColor: Colors.red));
      return;
    }
    if (_secilenKonum == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen haritadan konum seçin!'), backgroundColor: Colors.red));
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('ihtiyac_talepleri').add({
        'sahaUid': widget.currentUid,
        'bolge': _tamAdres,
        'il': _secilenIl,
        'ilce': _secilenIlce,
        'mahalle': _secilenMahalle ?? '',
        'ihtiyacTuru': _secilenIhtiyacTuru,
        'miktar': int.parse(_miktarController.text.trim()),
        'aciliyetSeviyesi': _secilenAciliyet,
        'bozulabilirGerekli': _bozulabilirGerekli,
        'etkilenenKisiSayisi': int.tryParse(_etkilenenKisiController.text) ?? 0,
        'aciklama': _aciklamaController.text.trim(),
        'konum': GeoPoint(_secilenKonum!.latitude, _secilenKonum!.longitude),
        'durum': 'Beklemede',
        'bildirimTarihi': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İhtiyaç talebi bildirildi!'), backgroundColor: Colors.green));
        setState(() {
          _secilenIl = null; _secilenIlce = null; _secilenMahalle = null;
          _mahalleler = []; _secilenKonum = null; _bozulabilirGerekli = false;
          _secilenAciliyet = 'Orta'; _secilenIhtiyacTuru = 'Yiyecek';
        });
        _miktarController.clear(); _aciklamaController.clear(); _etkilenenKisiController.clear();
      }
    } catch (e) {
      debugPrint("Hata: $e");
    }
  }

  @override
  void dispose() {
    _miktarController.dispose(); _aciklamaController.dispose(); _etkilenenKisiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ilceler = _secilenIl != null ? (turkiyeIlIlce[_secilenIl] ?? []) : <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(Icons.location_on, "Konum Seçimi"),
            const SizedBox(height: 10),

            // İl
            DropdownButtonFormField<String>(
              value: _secilenIl,
              decoration: const InputDecoration(labelText: 'İl Seçin', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_city)),
              items: turkiyeIlIlce.keys.map((il) => DropdownMenuItem(value: il, child: Text(il))).toList(),
              onChanged: (v) => setState(() { _secilenIl = v; _secilenIlce = null; _secilenMahalle = null; _mahalleler = []; _secilenKonum = null; }),
              validator: (v) => v == null ? 'İl seçiniz' : null,
            ),
            const SizedBox(height: 10),

            // İlçe
            DropdownButtonFormField<String>(
              value: _secilenIlce,
              decoration: InputDecoration(
                labelText: 'İlçe Seçin', border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.place),
                fillColor: _secilenIl == null ? Colors.grey.shade100 : null, filled: _secilenIl == null,
              ),
              items: ilceler.map((ilce) => DropdownMenuItem(value: ilce, child: Text(ilce))).toList(),
              onChanged: _secilenIl == null ? null : (v) {
                setState(() { _secilenIlce = v; _secilenMahalle = null; _mahalleler = []; _secilenKonum = null; });
                if (v != null) _mahalleleriCek(v);
              },
              validator: (v) => v == null ? 'İlçe seçiniz' : null,
            ),
            const SizedBox(height: 10),

            // Mahalle
            if (_secilenIlce != null) ...[
              _mahalleYukleniyor
                  ? Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        children: [
                          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: 12),
                          Text("Mahalleler yükleniyor...", style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    )
                  : _mahalleler.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            border: Border.all(color: Colors.orange.shade200),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.orange.shade700, size: 16),
                              const SizedBox(width: 8),
                              Text("Mahalle verisi bulunamadı", style: TextStyle(color: Colors.orange.shade700, fontSize: 13)),
                            ],
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          value: _secilenMahalle,
                          decoration: const InputDecoration(labelText: 'Mahalle Seçin', border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
                          items: _mahalleler.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                          onChanged: (v) => setState(() => _secilenMahalle = v),
                        ),
              const SizedBox(height: 10),
            ],

            // Harita butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secilenKonum != null ? Colors.green.shade600 : Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: Icon(_secilenKonum != null ? Icons.check_circle : Icons.map),
                label: Text(_secilenKonum != null ? "Konum Seçildi ✓ (Değiştir)" : "Haritada Tam Konumu İşaretle",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onPressed: _haritadanKonumSec,
              ),
            ),

            if (_secilenKonum != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text("📍 ${_secilenKonum!.latitude.toStringAsFixed(4)}, ${_secilenKonum!.longitude.toStringAsFixed(4)}",
                    style: TextStyle(fontSize: 11, color: Colors.green.shade700)),
              ),

            const SizedBox(height: 16),
            _buildSectionTitle(Icons.inventory, "İhtiyaç Detayları"),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _secilenIhtiyacTuru,
              decoration: const InputDecoration(labelText: 'İhtiyaç Türü', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)),
              items: _ihtiyacTurleri.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _secilenIhtiyacTuru = v!),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _miktarController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Miktar (adet)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.numbers)),
                    validator: (v) => v!.isEmpty ? 'Miktar giriniz' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _etkilenenKisiController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Etkilenen kişi', border: OutlineInputBorder(), prefixIcon: Icon(Icons.people)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildSectionTitle(Icons.priority_high, "Aciliyet Seviyesi"),
            const SizedBox(height: 10),

            Row(
              children: _aciliyetler.map((a) {
                final isSelected = _secilenAciliyet == a['ad'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _secilenAciliyet = a['ad']),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? (a['renk'] as Color) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isSelected ? (a['renk'] as Color) : Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          Icon(a['ikon'] as IconData, color: isSelected ? Colors.white : Colors.grey, size: 18),
                          const SizedBox(height: 2),
                          Text(a['ad'], style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            Card(
              color: _bozulabilirGerekli ? Colors.cyan.shade50 : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: SwitchListTile(
                secondary: Icon(Icons.ac_unit, color: _bozulabilirGerekli ? Colors.cyan.shade700 : Colors.grey),
                title: const Text("Soğuk Muhafaza Gerekli"),
                subtitle: Text(_bozulabilirGerekli ? "Soğuk hava deposundan gönderilmeli" : "Normal depolama yeterli", style: const TextStyle(fontSize: 12)),
                value: _bozulabilirGerekli,
                activeColor: Colors.cyan.shade700,
                onChanged: (v) => setState(() => _bozulabilirGerekli = v),
              ),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _aciklamaController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Açıklama (opsiyonel)', border: OutlineInputBorder(), hintText: 'Ek bilgi...'),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.send),
                label: const Text("İHTİYACI BİLDİR", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                onPressed: _ihtiyaciBildir,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData ikon, String baslik) {
    return Row(
      children: [
        Icon(ikon, size: 18, color: Colors.orange.shade800),
        const SizedBox(width: 6),
        Text(baslik, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.orange.shade900)),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// TALEPLERİM TAB
// ════════════════════════════════════════════════════════════════

class _TaleplerimTab extends StatelessWidget {
  final String currentUid;
  const _TaleplerimTab({required this.currentUid});

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'Tamamlandı': return Colors.green;
      case 'Karşılanıyor': return Colors.blue;
      case 'Beklemede': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _durumIkonu(String durum) {
    switch (durum) {
      case 'Tamamlandı': return Icons.check_circle;
      case 'Karşılanıyor': return Icons.local_shipping;
      case 'Beklemede': return Icons.hourglass_empty;
      default: return Icons.help;
    }
  }

  Color _aciliyetRengi(String aciliyet) {
    switch (aciliyet) {
      case 'Kritik': return Colors.red;
      case 'Yüksek': return Colors.orange;
      case 'Orta': return Colors.blue;
      default: return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .where('sahaUid', isEqualTo: currentUid)
          .orderBy('bildirimTarihi', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.list_alt, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text("Henüz ihtiyaç talebi bildirmediniz.", style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, i) {
            final talep = snapshot.data!.docs[i];
            final durum = talep['durum'] as String;
            final aciliyet = talep['aciliyetSeviyesi'] as String;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(talep['ihtiyacTuru'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _aciliyetRengi(aciliyet).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _aciliyetRengi(aciliyet).withOpacity(0.5)),
                          ),
                          child: Text(aciliyet, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _aciliyetRengi(aciliyet))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.place, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(child: Text(talep['bolge'], style: TextStyle(fontSize: 13, color: Colors.grey.shade700))),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.inventory_2, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text("${talep['miktar']} adet", style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                          if (talep['etkilenenKisiSayisi'] != null && talep['etkilenenKisiSayisi'] > 0) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.people, size: 14, color: Colors.grey.shade500),
                            const SizedBox(width: 4),
                            Text("${talep['etkilenenKisiSayisi']} kişi", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          ],
                        ],
                      ),
                    ),
                    if (talep['aciklama'] != null && talep['aciklama'].toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(talep['aciklama'], style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                      ),
                    const SizedBox(height: 8),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(_durumIkonu(durum), size: 16, color: _durumRengi(durum)),
                        const SizedBox(width: 6),
                        Text(durum, style: TextStyle(fontWeight: FontWeight.bold, color: _durumRengi(durum), fontSize: 13)),
                        if (talep['bozulabilirGerekli'] == true) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.ac_unit, size: 14, color: Colors.cyan.shade600),
                          const SizedBox(width: 4),
                          Text("Soğuk muhafaza", style: TextStyle(fontSize: 11, color: Colors.cyan.shade600)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HARİTA SEÇİM EKRANI
// ════════════════════════════════════════════════════════════════

class _IhtiyacHaritaSecimi extends StatefulWidget {
  final LatLng baslangicKonum;
  final double baslangicZoom;
  const _IhtiyacHaritaSecimi({required this.baslangicKonum, required this.baslangicZoom});

  @override
  State<_IhtiyacHaritaSecimi> createState() => _IhtiyacHaritaSecimiState();
}

class _IhtiyacHaritaSecimiState extends State<_IhtiyacHaritaSecimi> {
  LatLng? _seciliNokta;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İhtiyaç Konumunu İşaretle"),
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: widget.baslangicKonum, zoom: widget.baslangicZoom),
            onTap: (konum) => setState(() => _seciliNokta = konum),
            markers: _seciliNokta == null ? {} : {
              Marker(
                markerId: const MarkerId('ihtiyac_konum'),
                position: _seciliNokta!,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                infoWindow: const InfoWindow(title: 'İhtiyaç Konumu'),
              ),
            },
          ),
          Positioned(
            top: 16, left: 16, right: 16,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
              ),
              child: Text(
                _seciliNokta == null ? "Tam konuma dokunun" : "Konum seçildi — onaylamak için butona basın",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: _seciliNokta == null ? Colors.black87 : Colors.green.shade700),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _seciliNokta != null
          ? FloatingActionButton.extended(
              backgroundColor: Colors.orange.shade800,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.pop(context, _seciliNokta),
              icon: const Icon(Icons.check),
              label: const Text("Konumu Onayla"),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}