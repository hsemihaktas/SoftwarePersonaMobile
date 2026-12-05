# CineShelf — Mini Dizi & Film Kataloğu

**CineShelf**, Flutter ile geliştirilmiş, canlı **TVMaze API** üzerinden popüler yapımları listeleyen, arama/filtreleme, detay inceleme, 3 durumlu izleme listesi ve 5 yıldızlı kişisel puanlama sunan bir mobil katalog uygulamasıdır.

---

## Kullanılan Flutter Sürümü ve Ortam

- **Flutter:** `3.50.1` (`stable`)
- **Paketler:** `http` (canlı API çağrısı), `shared_preferences` (izleme listesi ve tema kalıcılığı)
- **Veri Kaynağı:** [TVMaze API](https://api.tvmaze.com/shows?page=0) (API anahtarı gerektirmez)

---

## Özellikler

- **Keşfet Ekranı (`HomeScreen`):**
  - En yüksek puanlı ilk 5 yapım için otomatik kayan **Öne Çıkan Slider (`PageView.builder`)**
  - Yapım adı ve türe göre anlık **arama**
  - Sağ üstteki **Filtrele ve Sırala** penceresi ile tür filtresi (`Drama`, `Crime`, `Science-Fiction`, `Thriller`, `Comedy`, `Action`) ve sıralama (`En Yüksek Puan`, `En Yeni`, `A – Z`)
  - 2 sütunlu **`SliverGrid` / `GridView`** poster kartları ve `RefreshIndicator` ile yenileme
- **Yapım Detay Ekranı (`ShowDetailScreen`):**
  - **Named Routes (`/detail`) ve Route Arguments (`ShowDetailArgs`)** ile veri aktarımı
  - Karttan detaya akıcı **`Hero`** poster geçiş animasyonu
  - Tür ve yayın durumu etiketleri, **Puan / Yıl / Süre** bilgi kutuları ve HTML etiketlerinden temizlenmiş konu özeti
  - Alt çubuktan tek dokunuşla **İzlenecek / İzleniyor / İzlendi** durum seçimi
- **İzleme Listem (`WatchlistScreen`):**
  - **İzlenecek**, **İzleniyor** ve **İzlendi** olmak üzere 3 sekmeli liste (`ListView.separated`)
  - *İzlendi* olarak işaretlenen yapımlar için **5 yıldızlı puanlama penceresi** ve sonradan puan düzenleme
  - Her kartta durum değiştirme / puan düzenleme / listeden çıkarma için **Bottom Sheet** menüsü ve boş liste ekranı (`EmptyWatchlistBox`)
- **Ayarlar ve Tema (`SettingsScreen`):**
  - **Google Material 3 nötr koyu tema (`#121212` / `#1E1E1E`)** ve açık tema arasında anlık geçiş
  - İzleme listesi özeti, onaylı liste temizleme ve `SharedPreferences` ile tüm verilerin cihazda saklanması
- **Navigasyon:**
  - `IndexedStack` ile kaydırma durumunu koruyan 3 sekmeli özel alt navigasyon çubuğu (`Keşfet`, `Listem`, `Ayarlar`)

---

## Veri Akışı: HTTP İsteği ve Yerel Depolama

### HTTP İsteği (`lib/services/api_service.dart`)
- Uygulama açıldığında (veya Keşfet ekranında aşağı çekerek yenilendiğinde) `http` paketi ile `GET https://api.tvmaze.com/shows?page=0` isteği atılır.
- Dönen JSON cevabı `jsonDecode` ile çözülür ve her kayıt `Show.fromJson(...)` (`lib/models/show_model.dart`) ile Dart nesnesine dönüştürülür.
- `summary` alanındaki HTML etiketleri temizlenir, posteri veya puanı olmayan kayıtlar ayıklanır ve yapımlar puana göre sıralanarak Keşfet, Detay ve İzleme Listem ekranlarında kullanılır.

### Yerel Depolama (`lib/services/local_storage_service.dart`)
- `shared_preferences` paketi ile iki veri cihazda kalıcı olarak tutulur (uygulama kapatılıp açılsa da kaybolmaz):
  - **`cineshelf_watchlist_entries`:** İzleme listesine eklenen yapımların `showId`, durum (`planToWatch` / `watching` / `watched`) ve 5 üzerinden kişisel puan (`userRating`) bilgilerini JSON listesi olarak saklar.
  - **`cineshelf_dark_mode`:** Kullanıcının açık / karanlık tema tercihini (`bool`) saklar ve açılışta `CineShelfApp` tarafından otomatik yüklenir.

---

## Eğitim Kapsamına Uyum Özeti

| Kavram / Çıktı | Projede Karşılığı |
|---|---|
| `StatelessWidget` & `StatefulWidget` | Bileşenler `StatelessWidget`, ekran/durum yönetimi `StatefulWidget` + `setState` |
| Veri Modeli (`fromJson` / `toJson`) | `lib/models/show_model.dart` (`Show`), `lib/models/watchlist_entry.dart` (`WatchlistEntry`) |
| Canlı API & JSON Parse | `lib/services/api_service.dart` (`http` + `jsonDecode`) |
| Kalıcı Depolama | `lib/services/local_storage_service.dart` (`shared_preferences`) |
| Sayfa Geçişleri & Route Arguments | `lib/main.dart` (`onGenerateRoute`, `/detail`, `ShowDetailArgs`) + `Hero` |
| `GridView` & `ListView` | Keşfet ekranında 2 sütunlu grid kartlar, Listem ekranında `ListView.separated` |
| Arama, Filtreleme & State Güncelleme | Anlık arama, tür/sıralama filtresi, 3 durumlu izleme listesi ve 5 yıldızlı puanlama |
| Temiz Klasör Yapısı | `components/`, `models/`, `services/`, `theme/`, `views/` |

---

## Proje Klasör Yapısı

```text
cineshelf/
├── screenshots/                  # Uygulama ekran görüntüleri (01–10)
└── lib/
    ├── components/
    │   ├── app_toast.dart            # Temaya uyumlu bildirim (toast)
    │   ├── empty_watchlist_box.dart  # Boş izleme listesi görünümü
    │   ├── featured_carousel.dart    # Otomatik kayan öne çıkan slider
    │   ├── rating_dialog.dart        # 5 yıldızlı puanlama penceresi
    │   ├── show_actions_sheet.dart   # Durum / puan / silme bottom sheet
    │   ├── show_card_tile.dart       # Keşfet grid yapım kartı
    │   └── watchlist_tile.dart       # İzleme listesi satır kartı
    ├── models/
    │   ├── show_model.dart           # TVMaze Show modeli (fromJson / toJson)
    │   └── watchlist_entry.dart      # WatchStatus enum & WatchlistEntry modeli
    ├── services/
    │   ├── api_service.dart          # TVMaze API istemcisi (http)
    │   └── local_storage_service.dart # SharedPreferences kayıt servisi
    ├── theme/
    │   └── app_colors.dart           # Açık ve Google Material 3 nötr koyu tema paleti
    ├── views/
    │   ├── home_screen.dart          # Keşfet ekranı (arama, filtre, slider, grid)
    │   ├── main_shell.dart           # 3 sekmeli alt navigasyon kabuğu
    │   ├── settings_screen.dart      # Ayarlar ve tema ekranı
    │   ├── show_detail_screen.dart   # Yapım detay ekranı
    │   └── watchlist_screen.dart     # 3 sekmeli izleme listesi ekranı
    └── main.dart                     # Uygulama girişi, temalar ve Named Routes
```

---

## Ekran Görüntüleri

### Keşfet ve Detay

| Keşfet (Karanlık) | Keşfet (Açık) | Yapım Detayı | Durum & Bildirim |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/02-discover-dark.png" width="200" alt="Keşfet Karanlık" /> | <img src="screenshots/01-discover-light.png" width="200" alt="Keşfet Açık" /> | <img src="screenshots/03-show-detail.png" width="200" alt="Yapım Detayı" /> | <img src="screenshots/04-show-detail-toast.png" width="200" alt="Durum Bildirimi" /> |

### İzleme Listem (3 Durum & 5 Yıldızlı Puanlama)

| İzlenecek | İzleniyor | İzlendi (Açık) | İzlendi (Karanlık) |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/05-watchlist-plan-to-watch.png" width="200" alt="İzlenecek" /> | <img src="screenshots/06-watchlist-watching.png" width="200" alt="İzleniyor" /> | <img src="screenshots/07-watchlist-watched-light.png" width="200" alt="İzlendi Açık" /> | <img src="screenshots/08-watchlist-watched-dark.png" width="200" alt="İzlendi Karanlık" /> |

### Ayarlar ve Tema

| Ayarlar (Açık Tema) | Ayarlar (Karanlık Tema) |
| :---: | :---: |
| <img src="screenshots/09-settings-light.png" width="220" alt="Ayarlar Açık" /> | <img src="screenshots/10-settings-dark.png" width="220" alt="Ayarlar Karanlık" /> |

---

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

### Statik Analiz ve Testler

```bash
flutter analyze
flutter test
```
