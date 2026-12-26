/// Konfigurasi backend online (Supabase — jalur Kelompok 5 / ganjil).
///
/// Cara mengaktifkan mode Supabase:
/// 1. Jalankan skrip `supabase/schema.sql` di Supabase SQL Editor.
/// 2. Buat akun admin di Authentication -> Users, lalu masukkan ke `public.users`.
/// 3. Jalankan aplikasi dengan `--dart-define`:
///    ```
///    flutter run -d chrome \
///      --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///      --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
///    ```
///    atau isi nilai default di bawah (hanya Publishable Key, BUKAN secret key).
class AppConfig {
  static const String appName = 'Klinik Sehati';
  static const String clinicAddress = 'Jl. Sehat No. 10, Solo, Jawa Tengah';
  static const String clinicHours = 'Senin–Sabtu : 08.00–20.00';
  static const String clinicPhone = '(0271) 7654 3210';
  static const String clinicPhoneDial = '027176543210';
  static const String clinicEmail = 'halo@klinikku.id';
  static const String clinicMapsUrl =
      'https://www.google.com/maps/search/?api=1&query=Jl.+Sehat+No.+10,+Surakarta,+Jawa+Tengah';
  static const String emergencyNumber = '119';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: '',
  );

  static bool get useSupabase =>
      supabaseUrl.trim().isNotEmpty && supabasePublishableKey.trim().isNotEmpty;
}
