GTS - Lisansüstü Tez Yönetim Sistemi
Bu uygulama, üniversiteler, enstitüler, yazarlar ve akademik tezler arasındaki ilişkileri yöneten modern bir Flutter mobil uygulamasıdır. Kullanıcıların tezleri kolayca sisteme yüklemesine, detaylı arama yapmasına ve tüm ilişkili verileri (kişiler, konular, anahtar kelimeler vb.) yönetmesine olanak tanır.

Özellikler
Tez Yönetimi: Yeni tez yükleme (adım adım form), tez arama (filtreleme seçenekleri ile) ve detay görüntüleme.

Veri Yönetimi (CRUD): Üniversite, Enstitü, Kişi (Yazar/Danışman), Dil, Anahtar Kelime ve Konu başlıkları için ekleme, listeleme, güncelleme ve silme işlemleri.

İstatistik Paneli: Ana ekranda sistemdeki toplam tez, üniversite ve kişi sayılarını gösteren dinamik dashboard.

Modern Arayüz: Kırmızı ağırlıklı özel tema, animasyonlu açılış ekranı (Splash Screen) ve "Soft UI" tasarımlar.

Teknik Mimari
Dil: Dart / Flutter.

Model-View-Controller: Temiz kod için ayrıştırılmış veri modelleri (models.dart) ve servis katmanı (api_service.dart).

Backend İletişimi: REST API üzerinden HTTP istekleri (JSON formatında).

Tema: Material 3 tabanlı, özel gradyanlar ve yumuşak gölgeler içeren AppTheme.

Proje Yapısı
lib/models/: Veri sınıfları ve JSON dönüşümleri.

lib/services/: API isteklerini yöneten merkezi servis.

lib/screens/: Tez işlemleri ve veri yönetimi ekranları.

lib/widgets/: Yeniden kullanılabilir gradyan butonlar ve kartlar.

lib/theme/: Renk paleti ve uygulama stili.

Kurulum
Flutter SDK'nın sisteminizde kurulu olduğundan emin olun.

lib/config/api_config.dart dosyasındaki baseUrl adresini backend sunucunuza göre güncelleyin (Varsayılan: http://localhost:8080/api).

Terminalden flutter pub get komutunu çalıştırın.

flutter run ile uygulamayı başlatın.

Yazar: Gamze Erkan
