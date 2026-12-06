import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// اهتزاز قصير حقيقي عبر هزّاز الجهاز.
///
/// لا يعتمد على إعداد "الاهتزاز عند اللمس" في النظام، بخلاف HapticFeedback.
class Haptics {
  static const MethodChannel _channel = MethodChannel('app.azkari/haptics');

  /// نبضة قصيرة بالميلي ثانية. تفشل بصمت إن لم يوجد هزّاز.
  static Future<void> pulse([int milliseconds = 35]) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('pulse', <String, dynamic>{'ms': milliseconds});
    } catch (_) {
      // لا هزّاز على هذا الجهاز أو القناة غير متاحة: نتجاهل بهدوء.
    }
  }
}
