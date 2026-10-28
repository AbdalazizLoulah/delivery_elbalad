// اختبار قراءة إعدادات Supabase من ملف .env.
import 'package:delivery_elbalad/core/config/app_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(dotenv.clean);

  test('AppConfig بيقرأ إعدادات Supabase من .env', () {
    dotenv.loadFromString(envString: '''
SUPABASE_URL=https://example.supabase.co
SUPABASE_ANON_KEY=publishable-test-key
''');

    expect(AppConfig.supabaseUrl, 'https://example.supabase.co');
    expect(AppConfig.supabaseAnonKey, 'publishable-test-key');
    expect(AppConfig.hasSupabase, isTrue);
    expect(AppConfig.isDemoMode, isFalse);
  });

  test('من غير مفاتيح Supabase التطبيق بيرجع للوضع التجريبي', () {
    expect(AppConfig.hasSupabase, isFalse);
    expect(AppConfig.isDemoMode, isTrue);
  });
}
