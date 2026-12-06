"""Add the VIBRATE permission and a short-pulse vibrator channel to the
generated Android project. Runs in CI after `flutter create`."""
import glob, os, re, sys

MANIFEST = 'android/app/src/main/AndroidManifest.xml'
s = open(MANIFEST, encoding='utf8').read()
if 'android.permission.VIBRATE' not in s:
    s = s.replace('<application', '<uses-permission android:name="android.permission.VIBRATE"/>\n    <application', 1)
    open(MANIFEST, 'w', encoding='utf8').write(s)
    print('VIBRATE permission added')
else:
    print('VIBRATE permission already present')

paths = glob.glob('android/app/src/main/kotlin/**/MainActivity.kt', recursive=True)
if not paths:
    sys.exit('MainActivity.kt not found')
path = paths[0]
package = '.'.join(os.path.relpath(os.path.dirname(path), 'android/app/src/main/kotlin').split(os.sep))
source = '''package %s

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.azkari/haptics")
            .setMethodCallHandler { call, result ->
                if (call.method == "pulse") {
                    val ms = (call.argument<Int>("ms") ?: 35).toLong()
                    try {
                        pulse(ms)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("vibrate_failed", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun pulse(ms: Long) {
        val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        if (vibrator == null || !vibrator.hasVibrator()) {
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(ms)
        }
    }
}
''' % package
open(path, 'w', encoding='utf8').write(source)
print('wrote', path, 'package', package)
