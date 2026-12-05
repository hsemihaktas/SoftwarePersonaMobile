# CineShelf — Mini Dizi & Film Kataloğu

**CineShelf**, canlı **TVMaze API** üzerinden popüler dizi ve yapımları listeleyen, detay inceleme ve kalıcı izleme listesi (Watchlist) sunan bir Flutter mobil uygulamasıdır.

## Kullanılan Flutter Sürümü

- **Flutter:** `3.50.1` (`stable`)
- **Paketler:** `http`, `shared_preferences`

## Özellikler (MVP)

- **Keşfet Ekranı (`/`):** TVMaze API'den canlı veri çekme (`RefreshIndicator`), öne çıkan en yüksek puanlı yapım banner'ı, anlık arama ve 2 sütunlu `GridView` poster kartları.
- **Yapım Detay Ekranı (`/detail`):** Named Routes + Route Arguments ile veri aktarımı, yüksek çözünürlüklü poster, tür etiketleri, HTML'den temizlenmiş özet, 3'lü bilgi kutusu (`PUAN`, `YIL`, `SÜRE`) ve izleme listesine ekle/çıkar.
- **İzleme Listem (`/watchlist`):** `ListView.separated` ile eklenen yapımlar, tek tıkla çıkarma, boş liste görünümü ve `SharedPreferences` ile kalıcı depolama.

## Proje Yapısı

```text
lib/
├── components/
│   ├── empty_watchlist_box.dart
│   ├── show_card_tile.dart
│   └── watchlist_tile.dart
├── models/
│   └── show_model.dart
├── services/
│   ├── api_service.dart
│   └── local_storage_service.dart
├── views/
│   ├── home_screen.dart
│   ├── show_detail_screen.dart
│   └── watchlist_screen.dart
└── main.dart
```

## Çalıştırma Adımları

```bash
# 1. Repoyu klonla
git clone https://github.com/hsemihaktas/SoftwarePersonaMobile.git
cd SoftwarePersonaMobile

# 2. Bağımlılıkları yükle
flutter pub get

# 3. Uygulamayı başlat (iOS Simulator veya Android Emulator açıkken)
flutter run
```
