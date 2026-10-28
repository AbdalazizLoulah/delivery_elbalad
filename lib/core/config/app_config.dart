import 'package:flutter_dotenv/flutter_dotenv.dart';

/// إعدادات التطبيق العامة.
///
/// القيم الحساسة (Supabase / Google Maps) بتتقرأ بالترتيب من:
/// 1. `--dart-define` أو `--dart-define-from-file` (أولوية أعلى).
/// 2. ملف `.env` في جذر المشروع (بيتحمّل في `main`).
/// لو القيم ناقصة التطبيق بيشتغل تلقائيًا في "الوضع التجريبي" بالبيانات المحلية.
class AppConfig {
  const AppConfig._();

  static const String appName = 'ديليفاري البلد';
  static const String appVersion = '1.0.0';

  // قيم وقت البناء (اختيارية) — لو موجودة بتتغلب على قيم `.env`.
  static const String _buildSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _buildSupabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _buildGoogleMapsApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  /// رابط مشروع Supabase من `--dart-define` أو `.env`.
  static String get supabaseUrl => _value('SUPABASE_URL', _buildSupabaseUrl);

  /// المفتاح العام (anon / publishable) من `--dart-define` أو `.env`.
  static String get supabaseAnonKey =>
      _value('SUPABASE_ANON_KEY', _buildSupabaseAnonKey);

  /// مفتاح Google Maps (لو هيتستخدم في الخرائط جوّه التطبيق).
  static String get googleMapsApiKey =>
      _value('GOOGLE_MAPS_API_KEY', _buildGoogleMapsApiKey);

  /// بيقرأ القيمة من `--dart-define` الأول، وبعدها من `.env`.
  static String _value(String key, String buildValue) {
    final fromBuild = buildValue.trim();
    if (fromBuild.isNotEmpty) return fromBuild;

    // `dotenv.env` بيرمي استثناء لو الملف لسه ما اتحمّلش، فبنتأكد الأول.
    if (!dotenv.isInitialized) return '';
    return dotenv.env[key]?.trim() ?? '';
  }

  /// المتجر الافتراضي للتطبيق (جنيه مصري).
  static const String currency = 'ج.م';

  /// أقصى مسافة (كم) تظهر لطيار الدليفاري كطلب "قريب".
  static const double courierSearchRadiusKm = 25;

  /// مصاريف الدليفاري: قيمة ثابتة + سعر لكل كيلومتر.
  static const double baseDeliveryFee = 10;
  static const double perKmDeliveryFee = 3;
  static const double maxDeliveryFee = 80;

  /// إجبار الوضع التجريبي (للاختبارات والتجربة من غير إنترنت).
  static bool _forceDemoMode = false;
  static void forceDemoMode(bool value) => _forceDemoMode = value;

  /// إجبار الوضع التجريبي وقت البناء:
  /// flutter build web --dart-define=FORCE_DEMO=true
  static const bool _forceDemoBuild = bool.fromEnvironment('FORCE_DEMO');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// هل التطبيق شغال بالبيانات التجريبية (من غير باك إند حقيقي).
  static bool get isDemoMode => _forceDemoMode || _forceDemoBuild || !hasSupabase;

  static const String demoNotice =
      'الوضع التجريبي: البيانات محلية. ضيف SUPABASE_URL و SUPABASE_ANON_KEY في ملف .env لتشغيل الباك إند.';
}
