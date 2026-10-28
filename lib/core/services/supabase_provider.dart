import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../error/exceptions.dart';

/// تهيئة Supabase بشكل كسول (Lazy).
///
/// مش بنهيّئ الباك إند مع فتح التطبيق؛ أول طبقة بيانات تحتاج العميل
/// هي اللي بتشغّل التهيئة. لو فشلت (شبكة/إعدادات) الخطأ بيرجع للشاشة
/// اللي طلبته، وأول محاولة جديدة بتحاول تاني — من غير ما نقفل التطبيق
/// أو نعرض شاشة "إعادة المحاولة".
class SupabaseProvider {
  SupabaseProvider();

  Future<SupabaseClient>? _pending;

  Future<SupabaseClient> get client async {
    final current = _pending ??= _initialize();
    try {
      return await current;
    } catch (_) {
      if (identical(_pending, current)) _pending = null;
      rethrow;
    }
  }

  Future<SupabaseClient> _initialize() async {
    final url = AppConfig.supabaseUrl;
    final key = AppConfig.supabaseAnonKey;
    if (url.isEmpty || key.isEmpty) {
      throw const AppException(
        'إعدادات Supabase ناقصة. ضيف SUPABASE_URL و SUPABASE_ANON_KEY في ملف .env.',
      );
    }

    await Supabase.initialize(url: url, publishableKey: key);
    return Supabase.instance.client;
  }
}
