import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> allowed({bool request = false}) async {
  if (request && web.Notification.permission == 'default') {
    await web.Notification.requestPermission().toDart;
  }
  return web.Notification.permission == 'granted';
}

void show(int id, String title, String body) {
  web.Notification(
    title,
    web.NotificationOptions(
      body: body,
      icon: 'icons/Icon-192.png',
      tag: 'bandung-weather-$id',
    ),
  );
}
