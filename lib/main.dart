import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'screens/home_screen.dart';

// sqflite base
import 'package:sqflite/sqflite.dart';

// FFI para desktop
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// FFI para web
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// Checagem de plataforma sem importar dart:io no web (evita erro de build)
bool get _isDesktop {
  // macOS também pode usar FFI; se você estiver mirando só Windows/Linux, deixe assim.
  // Para diferenciar com precisão, pode usar conditional imports mais tarde.
  // Aqui usamos uma heurística simples: não-web + (Windows/Linux/macOS via defaultTargetPlatform)
  // Mas o mais importante: NÃO importar dart:io no web.
  return !kIsWeb; // Em ambientes mobile também retorna true, mas sqflite “puro” funciona; veremos abaixo.
}

Future<void> _initDbFactory() async {
  if (kIsWeb) {
    // Web: usa IndexedDB por baixo
    databaseFactory = databaseFactoryFfiWeb;
  } else {
    // Em mobile (Android/iOS) o sqflite padrão já funciona sem nada.
    // Em desktop, ativamos FFI pra garantir.
    // Como essa checagem é genérica, não quebra no mobile.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // OBS: Em Android/iOS, mesmo setando FFI, sqflite continua funcionando.
    // Se preferir, você pode especializar com conditional imports depois.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initDbFactory();
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cadastro de Pessoas',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
