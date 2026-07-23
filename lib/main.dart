import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/pages/home_page.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    this.enderecoStorageRepository,
    this.viaCepRepository,
    super.key,
  });

  final EnderecoStorageRepository? enderecoStorageRepository;
  final ViaCepRepository? viaCepRepository;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  http.Client? _clientProprio;
  late final EnderecoStorageRepository _enderecoStorageRepository;
  late final ViaCepRepository _viaCepRepository;

  @override
  void initState() {
    super.initState();
    _enderecoStorageRepository =
        widget.enderecoStorageRepository ??
        SharedPreferencesEnderecoStorageRepository(SharedPreferencesAsync());
    _viaCepRepository = widget.viaCepRepository ?? _criarViaCepRepository();
  }

  ViaCepRepository _criarViaCepRepository() {
    final client = http.Client();
    _clientProprio = client;
    return ViaCepHttpRepository(client);
  }

  @override
  void dispose() {
    _clientProprio?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu endereço',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage(
        enderecoStorageRepository: _enderecoStorageRepository,
        viaCepRepository: _viaCepRepository,
      ),
    );
  }
}
