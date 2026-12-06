import glob
p = glob.glob('android/app/build.gradle*')[0]
s = open(p).read()
if p.endswith('.kts'):
    s = 'import java.util.Properties\nimport java.io.FileInputStream\n' + s
    s = s.replace('android {', 'val keystoreProps = Properties().apply { load(FileInputStream(rootProject.file("key.properties"))) }\nandroid {', 1)
    s = s.replace('buildTypes {', 'signingConfigs {\n        create("release") {\n            keyAlias = keystoreProps["keyAlias"] as String\n            keyPassword = keystoreProps["keyPassword"] as String\n            storeFile = file(keystoreProps["storeFile"] as String)\n            storePassword = keystoreProps["storePassword"] as String\n        }\n    }\n    buildTypes {', 1)
    s = s.replace('signingConfigs.getByName("debug")', 'signingConfigs.getByName("release")')
open(p, 'w').write(s)
print('patched', p)
