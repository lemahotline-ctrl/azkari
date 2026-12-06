"""Android bits the generated project needs: VIBRATE + notification permissions,
the flutter_local_notifications receivers, core library desugaring, and a small
platform channel for the haptic pulse and the notification settings screen.
Runs in CI after `flutter create`."""
import glob, os, re, sys

MANIFEST = 'android/app/src/main/AndroidManifest.xml'
PERMISSIONS = [
    'android.permission.VIBRATE',
    'android.permission.POST_NOTIFICATIONS',
    'android.permission.SCHEDULE_EXACT_ALARM',
    'android.permission.RECEIVE_BOOT_COMPLETED',
]

s = open(MANIFEST, encoding='utf8').read()
added = []
for perm in PERMISSIONS:
    if perm not in s:
        s = s.replace('<application',
                      '<uses-permission android:name="%s"/>\n    <application' % perm, 1)
        added.append(perm)
receivers = ''
if 'ScheduledNotificationReceiver' not in s:
    receivers = '''
    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
        <intent-filter>
            <action android:name="android.intent.action.BOOT_COMPLETED"/>
            <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            <action android:name="android.intent.action.QUICKBOOT_POWERON" />
            <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
        </intent-filter>
    </receiver>
'''
    s = s.replace('</application>', receivers + '    </application>', 1)
open(MANIFEST, 'w', encoding='utf8').write(s)
print('permissions added:', added, '| receivers added:', bool(receivers))

# Core library desugaring, required by flutter_local_notifications.
gradle = glob.glob('android/app/build.gradle.kts') + glob.glob('android/app/build.gradle')
if gradle:
    g = gradle[0]
    text = open(g, encoding='utf8').read()
    if 'coreLibraryDesugaring' not in text:
        if g.endswith('.kts'):
            text = text.replace('compileOptions {',
                                'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', 1)
            text += '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
        else:
            text = text.replace('compileOptions {',
                                'compileOptions {\n        coreLibraryDesugaringEnabled true', 1)
            text += '\n\ndependencies {\n    coreLibraryDesugaring "com.android.tools:desugar_jdk_libs:2.1.4"\n}\n'
        open(g, 'w', encoding='utf8').write(text)
        print('desugaring enabled in', g)
else:
    sys.exit('app build.gradle not found')

paths = glob.glob('android/app/src/main/kotlin/**/MainActivity.kt', recursive=True)
if not paths:
    sys.exit('MainActivity.kt not found')
path = paths[0]
package = '.'.join(os.path.relpath(os.path.dirname(path), 'android/app/src/main/kotlin').split(os.sep))
source = '''package %s

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.azkari/haptics")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pulse" -> {
                        val ms = (call.argument<Int>("ms") ?: 55).toLong()
                        try {
                            pulse(ms)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("vibrate_failed", e.message, null)
                        }
                    }
                    "openNotificationSettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("settings_failed", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun vibrator(): Vibrator? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private fun pulse(ms: Long) {
        val vibrator = vibrator() ?: return
        if (!vibrator.hasVibrator()) {
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = if (vibrator.hasAmplitudeControl()) {
                VibrationEffect.createWaveform(longArrayOf(0, ms), intArrayOf(0, 230), -1)
            } else {
                VibrationEffect.createOneShot(ms + 5, VibrationEffect.DEFAULT_AMPLITUDE)
            }
            vibrator.vibrate(effect)
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(ms)
        }
    }
}
''' % package
open(path, 'w', encoding='utf8').write(source)
print('wrote', path)
