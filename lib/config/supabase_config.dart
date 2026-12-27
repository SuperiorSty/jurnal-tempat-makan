/// Konfigurasi koneksi Supabase.
///
/// Isi dua konstanta di bawah, ATAU (disarankan) jalankan aplikasi dengan:
/// flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///             --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
///
/// Selalu pakai Publishable / anon key dari dashboard Supabase.
/// Jangan pernah menaruh secret / service_role key di aplikasi.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: '',
  );
}
