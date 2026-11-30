// One-step branding and configuration of the Field Service app. Pure Dart (dart:io only, no packages needed):
//
//   dart run tools/setup.dart --url https://odoo.example.com --package com.acme.fieldservice \
//       [--name "Acme Field Service"] [--color "#0f766e"] [--icon path/to/icon.png]
//
// It
//   * writes your Odoo address (default of the SITE_URL define) and the brand colour into
//     lib/core/constants/app_config.dart,
//   * sets the Android application id / namespace / Kotlin package and the iOS bundle id,
//   * sets the name shown under the launcher icon (Android and iOS),
//   * optionally copies your icon (1024x1024 PNG) and regenerates the launcher icons and the native splash screen,
//   * prints the commands to run next.
//
// Run it from the project folder. It is safe to run again at any time (every step is idempotent).

import 'dart:io';

const _help = '''
Usage: dart run tools/setup.dart --url <https://your-odoo.com> --package <com.company.app> [options]

  --url       Address of your Odoo server (the one with the "Taqnix Field Service" module installed).
  --package   Application id for Google Play and bundle id for the App Store, e.g. com.acme.fieldservice
              (lower case letters, digits and underscores, at least two parts).
  --name      Name shown under the launcher icon. Default: keep the current name.
  --color     Brand colour as #RRGGBB (Material 3 colours are generated from it). Default: keep the current colour.
  --icon      Path of a square PNG (1024x1024 recommended). It is copied to assets/branding/ and the launcher
              icons and the splash screen are regenerated.
  --help      Show this text.
''';

const _options = {'url', 'package', 'name', 'color', 'icon'};

Future<void> main(List<String> args) async {
  final options = parseArgs(args);
  if (options == null) {
    stdout.write(_help);
    exit(args.contains('--help') || args.contains('-h') ? 0 : 64);
  }

  final root = Directory.current;
  if (!File('${root.path}/pubspec.yaml').existsSync() || !File('${root.path}/lib/core/constants/app_config.dart').existsSync()) {
    _fail('Run this command from the project folder (the one that contains pubspec.yaml).');
  }

  final url = options['url']!;
  final package = options['package']!;
  final name = options['name'];
  final color = options['color'];

  writeSiteUrl(url);
  if (color != null) {
    writeSeedColor(color);
    writePubspecColors(color);
  }
  final oldPackage = setAndroidPackage(package);
  setIosBundleId(package);
  replacePackageReferences(oldPackage, package);
  if (name != null) {
    setAndroidName(name);
    setIosName(name);
  }

  var iconDone = false;
  if (options['icon'] != null) {
    iconDone = await installIcon(options['icon']!);
  }

  stdout.writeln('');
  stdout.writeln('Done.');
  stdout.writeln('  Odoo address : $url');
  stdout.writeln('  Package / ID : $package${oldPackage == package ? '' : '  (was $oldPackage)'}');
  if (name != null) stdout.writeln('  App name     : $name');
  if (color != null) stdout.writeln('  Brand colour : $color');
  stdout.writeln('');
  stdout.writeln('Next steps:');
  stdout.writeln('  flutter pub get');
  if (!iconDone) {
    stdout.writeln('  dart run flutter_launcher_icons          # after putting your icon in assets/branding/icon.png');
    stdout.writeln('  dart run flutter_native_splash:create');
  }
  stdout.writeln('  flutter build appbundle --release        # Android (Google Play)');
  stdout.writeln('  flutter build ipa --release              # iOS (App Store), needs a Mac with Xcode');
  stdout.writeln('');
  stdout.writeln('Before the first release read README.md and docs/native-setup.md: signing keys, Firebase push, store texts.');
}

// ---------------------------------------------------------------- arguments

/// Parses and validates the command line. Returns null (after printing the reason) when it is not valid.
Map<String, String>? parseArgs(List<String> args) {
  final values = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '--help' || a == '-h') return null;
    final eq = a.indexOf('=');
    String key;
    String? value;
    if (a.startsWith('--') && eq > 0) {
      key = a.substring(2, eq);
      value = a.substring(eq + 1);
    } else if (a.startsWith('--')) {
      key = a.substring(2);
      value = i + 1 < args.length ? args[++i] : null;
    } else {
      stderr.writeln('Unexpected argument: $a');
      return null;
    }
    if (!_options.contains(key)) {
      stderr.writeln('Unknown option: --$key');
      return null;
    }
    if (value == null || value.trim().isEmpty) {
      stderr.writeln('Option --$key needs a value.');
      return null;
    }
    values[key] = value.trim();
  }

  final url = values['url'];
  final package = values['package'];
  if (url == null || package == null) {
    stderr.writeln('--url and --package are required.');
    return null;
  }
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
    stderr.writeln('--url must be a web address such as https://odoo.example.com');
    return null;
  }
  if (uri.scheme == 'http' && !const ['localhost', '127.0.0.1', '10.0.2.2'].contains(uri.host)) {
    stderr.writeln('Warning: http:// is only fine for testing. Phones and the stores expect https:// for a real server.');
  }
  values['url'] = url.replaceAll(RegExp(r'/+$'), '');

  if (!isValidPackage(package)) {
    stderr.writeln('--package "$package" is not valid. Use lower case letters, digits and underscores in at least two parts, '
        'each starting with a letter and not a reserved word, e.g. com.acme.fieldservice');
    return null;
  }
  final color = values['color'];
  if (color != null) {
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(color)) {
      stderr.writeln('--color must look like #0f766e (six hex digits).');
      return null;
    }
    values['color'] = color.toUpperCase();
  }
  final icon = values['icon'];
  if (icon != null && !File(icon).existsSync()) {
    stderr.writeln('--icon: the file "$icon" does not exist.');
    return null;
  }
  final name = values['name'];
  if (name != null && name.length > 30) {
    stderr.writeln('--name is longer than 30 characters: launchers will cut it.');
  }
  return values;
}

const _reserved = {
  'abstract', 'as', 'break', 'case', 'class', 'continue', 'default', 'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', 'for',
  'if', 'import', 'in', 'interface', 'is', 'new', 'null', 'package', 'private', 'public', 'return', 'static', 'super', 'switch', 'this',
  'throw', 'true', 'try', 'void', 'while',
};

bool isValidPackage(String package) =>
    RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(package) && !package.split('.').any(_reserved.contains);

// ---------------------------------------------------------------- project files

/// Replaces the first match of [pattern] in [path]; stops with a clear message when the file does not look as expected.
String _edit(String path, RegExp pattern, String Function(Match) replace, {String? what}) {
  final file = File(path);
  if (!file.existsSync()) _fail('$path was not found. Run the script from the project folder.');
  final text = file.readAsStringSync();
  final match = pattern.firstMatch(text);
  if (match == null) _fail('Could not find ${what ?? pattern.pattern} in $path.');
  file.writeAsStringSync(text.replaceFirst(pattern, replace(match)));
  return match.group(1) ?? '';
}

void writeSiteUrl(String url) {
  _edit(
    'lib/core/constants/app_config.dart',
    RegExp(r"('SITE_URL',\s*defaultValue:\s*')([^']*)(')"),
    (m) => '${m.group(1)}$url${m.group(3)}',
    what: 'the SITE_URL default',
  );
  stdout.writeln('Odoo address set in lib/core/constants/app_config.dart');
}

void writeSeedColor(String color) {
  final hex = color.replaceFirst('#', '').toUpperCase();
  _edit(
    'lib/core/constants/app_config.dart',
    RegExp(r'(seedColorValue\s*=\s*)(0x[0-9A-Fa-f]{8})'),
    (m) => '${m.group(1)}0xFF$hex',
    what: 'seedColorValue',
  );
  stdout.writeln('Brand colour set to $color');
}

/// Keeps the launcher icon background and the splash colour in sync with the brand colour.
void writePubspecColors(String color) {
  final file = File('pubspec.yaml');
  var text = file.readAsStringSync();
  text = text.replaceAllMapped(RegExp(r'(adaptive_icon_background:\s*)"#[0-9a-fA-F]{3,8}"'), (m) => '${m.group(1)}"$color"');
  final start = text.indexOf('flutter_native_splash:');
  if (start >= 0) {
    final head = text.substring(0, start);
    final tail = text.substring(start).replaceAllMapped(RegExp(r'(color:\s*)"#[0-9a-fA-F]{3,8}"'), (m) => '${m.group(1)}"$color"');
    text = '$head$tail';
  }
  file.writeAsStringSync(text);
}

/// Returns the previous application id.
String setAndroidPackage(String package) {
  const gradle = 'android/app/build.gradle.kts';
  final old = _edit(gradle, RegExp(r'applicationId\s*=\s*"([^"]+)"'), (m) => 'applicationId = "$package"', what: 'applicationId');
  _edit(gradle, RegExp(r'namespace\s*=\s*"([^"]+)"'), (m) => 'namespace = "$package"', what: 'namespace');

  final kotlinRoot = Directory('android/app/src/main/kotlin');
  final oldFile = File('${kotlinRoot.path}/${old.replaceAll('.', '/')}/MainActivity.kt');
  final newDir = Directory('${kotlinRoot.path}/${package.replaceAll('.', '/')}')..createSync(recursive: true);
  final newFile = File('${newDir.path}/MainActivity.kt');
  if (oldFile.existsSync() && oldFile.path != newFile.path) {
    oldFile.renameSync(newFile.path);
    // Remove the empty folders of the old package.
    var dir = oldFile.parent;
    while (dir.path != kotlinRoot.path && dir.existsSync() && dir.listSync().isEmpty) {
      final parent = dir.parent;
      dir.deleteSync();
      dir = parent;
    }
  } else if (!newFile.existsSync()) {
    newFile.writeAsStringSync('package $package\n\nimport io.flutter.embedding.android.FlutterActivity\n\nclass MainActivity : FlutterActivity()\n');
  }
  newFile.writeAsStringSync(newFile.readAsStringSync().replaceFirst(RegExp(r'^package\s+[\w.]+', multiLine: true), 'package $package'));
  stdout.writeln('Android package set to $package');
  return old;
}

void setAndroidName(String name) {
  _edit('android/app/src/main/res/values/strings.xml', RegExp(r'<string name="app_name">([^<]*)</string>'), (m) => '<string name="app_name">${_xml(name).replaceAll("'", "\\'")}</string>', what: 'app_name');
  stdout.writeln('Android app name set to "$name"');
}

void setIosBundleId(String package) {
  const path = 'ios/Runner.xcodeproj/project.pbxproj';
  final file = File(path);
  if (!file.existsSync()) _fail('$path was not found.');
  var text = file.readAsStringSync();
  final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);').allMatches(text).map((m) => m.group(1)!.trim()).toSet();
  final app = ids.where((id) => !id.endsWith('.RunnerTests')).toList();
  if (app.isEmpty) _fail('Could not find the bundle identifier in $path.');
  for (final old in app) {
    text = text.replaceAll('PRODUCT_BUNDLE_IDENTIFIER = $old;', 'PRODUCT_BUNDLE_IDENTIFIER = $package;');
    text = text.replaceAll('PRODUCT_BUNDLE_IDENTIFIER = $old.RunnerTests;', 'PRODUCT_BUNDLE_IDENTIFIER = $package.RunnerTests;');
  }
  file.writeAsStringSync(text);
  stdout.writeln('iOS bundle id set to $package');
}

void setIosName(String name) {
  const plist = 'ios/Runner/Info.plist';
  for (final key in ['CFBundleDisplayName', 'CFBundleName']) {
    final file = File(plist);
    final text = file.readAsStringSync();
    final pattern = RegExp('(<key>$key</key>\\s*<string>)([^<]*)(</string>)');
    if (pattern.hasMatch(text)) file.writeAsStringSync(text.replaceFirstMapped(pattern, (m) => '${m.group(1)}${_xml(name)}${m.group(3)}'));
  }
  stdout.writeln('iOS app name set to "$name"');
}

/// A few fallbacks in the source mention the application id (background task id, map user agent). Keep them in sync.
void replacePackageReferences(String oldPackage, String newPackage) {
  if (oldPackage == newPackage) return;
  const files = [
    'lib/core/services/background_sync.dart',
    'lib/features/job_detail/widgets/job_map.dart',
    'ios/Runner/AppDelegate.swift',
  ];
  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final text = file.readAsStringSync();
    if (text.contains(oldPackage)) file.writeAsStringSync(text.replaceAll(oldPackage, newPackage));
  }
}

/// Copies the icon into assets/branding/ and regenerates launcher icons and splash. Returns true when both ran.
Future<bool> installIcon(String path) async {
  final bytes = File(path).readAsBytesSync();
  const png = [0x89, 0x50, 0x4E, 0x47];
  if (bytes.length < 8 || !List.generate(4, (i) => bytes[i] == png[i]).every((e) => e)) {
    _fail('$path is not a PNG image.');
  }
  final dir = Directory('assets/branding')..createSync(recursive: true);
  for (final target in ['icon.png', 'icon_foreground.png', 'splash.png']) {
    File('${dir.path}/$target').writeAsBytesSync(bytes);
  }
  stdout.writeln('Copied $path to assets/branding/ (icon.png, icon_foreground.png, splash.png).');
  stdout.writeln('Tip: for a nicer Android adaptive icon and splash use a transparent PNG with the logo in the middle 60 %.');
  var ok = true;
  for (final command in [
    ['dart', 'run', 'flutter_launcher_icons'],
    ['dart', 'run', 'flutter_native_splash:create'],
  ]) {
    try {
      final result = await Process.run(command.first, command.sublist(1));
      if (result.exitCode != 0) {
        ok = false;
        stderr.writeln('${command.join(' ')} failed:\n${result.stdout}${result.stderr}');
      } else {
        stdout.writeln('Ran ${command.join(' ')}');
      }
    } on ProcessException catch (e) {
      ok = false;
      stderr.writeln('Could not run ${command.join(' ')}: ${e.message}. Run it yourself after "flutter pub get".');
    }
  }
  return ok;
}

// ---------------------------------------------------------------- helpers

String _xml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

Never _fail(String message) {
  stderr.writeln('Error: $message');
  exit(1);
}
