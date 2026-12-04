import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;

import 'application.dart';

Future<HttpServer> startServer() async {

  final rawPort = Platform.environment['PORT'] ?? '8080';
  final port = int.tryParse(rawPort);

  if (port == null || port < 1 || port > 65535) {
    throw FormatException('Puerto no válido: $rawPort');
  }

  final handler = createHandler();

  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    port,
  );

  server.autoCompress = true;

  stdout.writeln(
    'API escuchando en ${server.address.address}:${server.port}',
  );

  return server;
}