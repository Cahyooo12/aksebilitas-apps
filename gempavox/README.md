# GEMPAVOX — Audio-First Earthquake Preparedness App

> Aplikasi kesiapsiagaan gempa berbasis **audio-first** untuk tunanetra
> dan kelompok rentan. Dirancang dengan prinsip Clean Architecture + MVVM ringan + Riverpod.

---

## 🚀 Cara Menjalankan

```bash
# 1. Install dependencies
flutter pub get

# 2. Jalankan di emulator / perangkat
flutter run

# 3. (Opsional) Generate TypeAdapter Hive & Riverpod code
dart run build_runner build --delete-conflicting-outputs
```

> **Catatan:** Pastikan Flutter SDK ≥ 3.22.0 sudah terpasang.

---

## 📁 Struktur Proyek

```
lib/
├── main.dart                          # Entry point, inisialisasi Hive + app
├── core/
│   ├── audio/
│   │   ├── tts_service.dart           # Wrapper flutter_tts (narasi layar)
│   │   ├── stt_service.dart           # Wrapper speech_to_text (input suara)
│   │   └── voice_command_parser.dart  # Kosakata tetap MVP (buka/mulai/kembali...)
│   ├── constants/
│   │   └── app_dimens.dart            # Touch target 88dp, spacing, radius
│   ├── router/
│   │   └── app_router.dart            # go_router, navigasi flat maks. 2 level
│   └── theme/
│       ├── app_colors.dart            # Palet premium PRD 8.1
│       ├── app_text_styles.dart       # Tipografi accessible (NotoSans, ≥14sp)
│       └── app_theme.dart             # Material 3 dark/light theme
├── domain/
│   └── entities/
│       ├── user_profile_entity.dart   # Profil + preferensi TTS pengguna
│       ├── module_progress_entity.dart# Progres 4 modul belajar
│       └── simulation_session_entity.dart # Sesi simulasi gempa (5 level)
├── data/
│   └── local/
│       └── hive_boxes.dart            # Penyimpanan lokal offline-first
└── presentation/
    ├── home/
    │   └── home_screen.dart           # Beranda (5 menu utama)
    ├── learning/
    │   └── learning_screen.dart       # Belajar Mitigasi (4 modul)
    ├── simulation/
    │   └── simulation_screen.dart     # Simulasi Gempa (L1-2 aktif)
    ├── progress/
    │   └── progress_screen.dart       # Hasil & Progress
    ├── info_center/
    │   └── info_center_screen.dart    # Pusat Informasi & kontak darurat
    ├── settings/
    │   └── settings_screen.dart       # Pengaturan aksesibilitas TTS
    └── shared/widgets/
        ├── gempavox_scaffold.dart     # Scaffold auto-narasi setiap layar
        └── gempavox_menu_button.dart  # Tombol 88dp dengan nomor urut
```

---

## ✅ Yang Sudah Diimplementasikan

| Komponen | Status | Catatan |
|---|---|---|
| **AppColors** | ✅ Lengkap | Deep Charcoal Navy + Muted Bronze Gold + Deep Teal |
| **AppTextStyles** | ✅ Lengkap | NotoSans, semua ukuran ≥ 14sp |
| **AppTheme** | ✅ Lengkap | Dark (default) + Light, Material 3 |
| **AppDimens** | ✅ Lengkap | Touch target 88dp, spacing 8px grid |
| **TtsService** | ✅ Lengkap | flutter_tts, id-ID, interrupt queue |
| **SttService** | ✅ Lengkap | speech_to_text, id-ID, partial results |
| **VoiceCommandParser** | ✅ Lengkap | 7 perintah + fuzzy matching |
| **AppRouter** | ✅ Lengkap | go_router, 6 rute flat |
| **HiveBoxes** | ✅ Lengkap | 3 box, JSON serialization |
| **Entities** | ✅ Lengkap | UserProfile, ModuleProgress, SimulationSession |
| **GempavoxScaffold** | ✅ Lengkap | Auto-narasi + tombol ulangi |
| **GempavoxMenuButton** | ✅ Lengkap | 88dp, scale animation, Semantics |
| **HomeScreen** | ✅ Lengkap | 5 menu + header |
| **LearningScreen** | ✅ Skeleton | 4 modul, status tiles, sequential unlock |
| **SimulationScreen** | ✅ Skeleton | 5 level, L3-5 "Segera Hadir" |
| **ProgressScreen** | ✅ Skeleton | Stats cards + placeholder data |
| **InfoCenterScreen** | ✅ Lengkap | 6 tips accordion + 6 kontak darurat |
| **SettingsScreen** | ✅ Lengkap | Slider TTS + toggle kontras |

---

## 📋 TODO (lihat komentar `// TODO` di kode)

### Prioritas V1.1 (Sprint Berikutnya)

1. **Konten audio** — Rekam/generate narasi 4 modul & skenario L1-2.
   Taruh di `assets/audio/` dan daftarkan di `pubspec.yaml`.

2. **Engine skenario bercabang** — State machine keputusan di `SimulationScreen`
   dengan voice command handling (ucapkan "ya" / "tidak" di tiap pilihan).

3. **Kuis suara** — Kuis di akhir tiap modul (pertanyaan narasi + jawaban suara).

4. **Provider + Repository** — Hubungkan `ModuleProgressEntity` &
   `SimulationSessionEntity` ke `HiveBoxes` via Riverpod `AsyncNotifier`.

5. **Toggle kontras** — Implementasi `ThemeMode` switch via provider +
   persist ke `UserProfileEntity` di Hive.

### Prioritas V2

- NLP custom / Wit.ai untuk perintah suara bebas (PRD 5.2)
- Level Simulasi 3, 4, 5
- Peta risiko gempa (BMKG WebView)
- Notifikasi pengingat belajar
- Backend sync (PRD 9 — Supabase)

---

## 🎨 Design System (PRD Bagian 8)

| Token | Nilai | Keterangan |
|---|---|---|
| `primary` | `#1A2332` | Deep Charcoal Navy — latar utama |
| `secondary` | `#C9A84C` | Muted Bronze Gold — CTA & aksen |
| `tertiary` | `#1B6B5A` | Deep Teal — status & progres |
| `error` | `#D94040` | Warm Alert Red — darurat |
| Touch target | **88 dp** | Minimum untuk semua elemen interaktif |
| Font | **NotoSans** | ≥ 14sp, line height 1.5× |

---

## 📚 Referensi

Semua keputusan arsitektur dan desain di proyek ini mengacu langsung ke:
- `GEMPAVOX_PRD.docx` — Bagian 5, 6, 7, 8, 9, 11, 14
- [WCAG 2.1 AA](https://www.w3.org/TR/WCAG21/) — Standar aksesibilitas
- [Material Design 3](https://m3.material.io/) — Komponen UI

---

*GEMPAVOX — Siap Siaga Gempa, Dengan Suara.*
