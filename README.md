# 📚 Book - Audio & PDF Kitoblar Ilovasi

**Book** — Flutter freymvorki yordamida yaratilgan, audio kitoblarni tinglash va PDF kitoblarni o'qish uchun mo'ljallangan zamonaviy va qulay mobil ilova.

---

## 🌟 Asosiy Xususiyatlar (Features)

- 🔐 **Autentifikatsiya va Xavfsizlik**:
  - Email va parol orqali ro'yxatdan o'tish hamda tizimga kirish.
  - Google Sign-In orqali bir bosing bilan kirish.
  - Supabase va Firebase Auth integratsiyasi.
- 🎧 **Audio Kitob Pleyeri (Background Playback)**:
  - Audio kitoblarni onlayn tinglash.
  - Ilova yopilgan yoki ekran o'chirilgan holatda ham fonda tinglash (`just_audio_background` & `audio_service`).
  - Bildirishnomalar panelidan (Notification bar) audio ijrosini boshqarish (Play, Pause, Seek).
- 📖 **PDF Kitoblar Mutolaasi**:
  - PDF kitoblarni ilova ichida qulay ko'rish (`syncfusion_flutter_pdfviewer`).
  - Sahifalarni varaqlash va mutolaa qilish.
- 🔍 **Qidiruv Tizimi**:
  - Kitoblarni nomi, muallifi va kategoriyalari bo'yicha tezkor qidirish.
- 📚 **Kutubxona va Xatcho'plar (Library & Bookmarks)**:
  - Yoqtirilgan va saqlangan kitoblar ro'yxati.
  - Mahalliy kesh va ma'lumotlarni saqlash (`Hive`).
- 👤 **Shaxsiy Profil**:
  - Foydalanuvchi ma'lumotlarini ko'rish va profilni boshqarish.
  - Tizimdan chiqish (Logout).

---

## 🛠 Texnologiyalar to'plami (Tech Stack)

- **Freymvork**: [Flutter](https://flutter.dev/) (Dart SDK `^3.13.7`)
- **Arxitektura**: Clean Architecture + BLoC Pattern
- **Holatni boshqarish (State Management)**: `flutter_bloc`
- **Backend & Baza**: 
  - [Firebase](https://firebase.google.com/) (Firebase Core, Firebase Auth, Cloud Firestore)
  - [Supabase](https://supabase.com/) (`supabase_flutter`)
- **Audio boshqaruvi**: `just_audio`, `just_audio_background`, `audio_service`
- **Mahalliy Xotira**: `hive_ce_flutter`, `shared_preferences`
- **PDF Ko'rish**: `syncfusion_flutter_pdfviewer`
- **UI & Effektlar**: `shimmer`, `animated_bottom_navigation_bar`, `cupertino_icons`

---

## 📁 Loyiha Strukturasi (Project Structure)

```text
lib/
├── data/
│   ├── local/          # Hive va SharedPreferences yordamchilari
│   ├── model/          # Data modellar (BookData, UserData, Result)
│   └── repository/     # Data repozitoriyalar va ularning realizatsiyalari (Impl)
├── presentation/
│   ├── dialog/         # Muloqot oynalari (Logout dialog va boshqalar)
│   ├── screen/         # Ilova ekranlari
│   │   ├── book_reader/# PDF o'qish ekrani
│   │   ├── home/       # Bosh sahifa (BLoC)
│   │   ├── library/    # Saqlanganlar / Kutubxona (BLoC)
│   │   ├── login/      # Kirish ekrani (BLoC)
│   │   ├── main/       # Asosiy navigatsiya ekrani
│   │   ├── now_playing/# Audio pleyer ekrani
│   │   ├── profile/    # Profil ekrani (BLoC)
│   │   ├── register/   # Ro'yxatdan o'tish ekrani (BLoC)
│   │   ├── search/     # Qidiruv ekrani (BLoC)
│   │   └── splash/     # Splash ekrani
│   ├── theme/          # Ranglar va dizayn uslublari
│   └── widget/         # Qayta ishlatiluvchi UI widgetlar
├── util/               # AudioPlayerService va boshqa yordamchilar
├── firebase_options.dart
└── main.dart           # Ilovani ishga tushirish nuqtasi
```

---

## 🚀 Ishga Tushirish (Getting Started)

### Talablar (Prerequisites)

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.13.7`)
- Android Studio yoki Visual Studio Code (Flutter & Dart plaginlari bilan)
- Android SDK / iOS Xcode (iOS uchun)

### Qadamba-qadam o'rnatish

1. **Repozitoriyani klonlang:**
   ```bash
   git clone https://github.com/your-username/book.git
   cd book
   ```

2. **Kutubxona bog'liqliklarini yuklab oling:**
   ```bash
   flutter pub get
   ```

3. **Firebase va Supabase sozlamalari:**
   - `lib/firebase_options.dart` faylida o'zingizning Firebase loyihangiz ma'lumotlari mavjudligiga ishonch hosil qiling.
   - `lib/main.dart` faylida Supabase `url` va `publishableKey` kalitlarini sozlang.

4. **Ilovani ishga tushiring:**
   ```bash
   flutter run
   ```

---

## 📱 Ekran Ko'rinishlari (Screenshots)

*(Kelajakda ilovaning ekran ko'rinishlari (screenshot) va animatsiyalari shu yerga joylashtiriladi)*

---

## 📄 Litsenziya

Ushbu loyiha shaxsiy va ta'lim maqsadida yaratilgan.
