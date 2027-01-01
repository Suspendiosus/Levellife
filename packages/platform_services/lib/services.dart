import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;
export 'package:path_provider/path_provider.dart'
    show getApplicationSupportDirectory;

Future<bool> exportFile(String name, String value) async =>
    await FilePicker.platform.saveFile(
      fileName: 'levellife-$name.json',
      bytes: Uint8List.fromList(utf8.encode(value)),
    ) !=
    null;
Future<String?> importFile() async {
  final result = await FilePicker.platform.pickFiles(withData: false);
  if (result == null) return null;
  final f = result.files.single;
  if (f.path == null || f.size > 8000000) throw const FormatException();
  return File(f.path!).readAsString();
}

class Reminder {
  final plugin = FlutterLocalNotificationsPlugin();
  Future<void> init() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<void> stop() async {
    await init();
    await plugin.cancel(id: 1);
  }

  Future<bool> schedule(int minutes, String name) async {
    await init();
    final allowed = Platform.isAndroid
        ? await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission()
        : await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true);
    if (allowed != true) return false;
    zones.initializeTimeZones();
    final loc = tz.getLocation(
      (await FlutterTimezone.getLocalTimezone()).identifier,
    );
    final now = tz.TZDateTime.now(loc);
    tz.TZDateTime at(int day) => tz.TZDateTime(
      loc,
      now.year,
      now.month,
      day,
      minutes ~/ 60,
      minutes % 60,
    );
    await plugin.zonedSchedule(
      id: 1,
      title: name,
      body: 'Есть минутка на новый навык?',
      scheduledDate: at(now.day).isAfter(now) ? at(now.day) : at(now.day + 1),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('daily', 'Навык дня'),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    return true;
  }
}
