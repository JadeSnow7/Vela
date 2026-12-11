import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

class _LiveHttpOverrides extends HttpOverrides {
  final _clients = <HttpClient>[];

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context)..idleTimeout = Duration.zero;
    _clients.add(client);
    return client;
  }

  void closeClients() {
    for (final client in _clients) {
      client.close(force: true);
    }
    _clients.clear();
  }
}

void useLiveHttp({bool entireSuite = false}) {
  final previous = HttpOverrides.current;
  final overrides = _LiveHttpOverrides();
  (entireSuite ? setUpAll : setUp)(() => HttpOverrides.global = overrides);
  (entireSuite ? tearDownAll : tearDown)(() {
    try {
      overrides.closeClients();
    } finally {
      HttpOverrides.global = previous;
    }
  });
}
