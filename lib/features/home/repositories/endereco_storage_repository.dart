import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';

abstract class EnderecoStorageRepository {
  Future<Endereco?> lerEndereco();

  Future<void> salvarEndereco(Endereco endereco);
}

class SharedPreferencesEnderecoStorageRepository
    implements EnderecoStorageRepository {
  SharedPreferencesEnderecoStorageRepository(this._preferences);

  static const _chaveEndereco = 'teste_pacote_codex_ggwp.home.endereco';

  final SharedPreferencesAsync _preferences;

  @override
  Future<Endereco?> lerEndereco() async {
    final valor = await _preferences.getString(_chaveEndereco);
    if (valor == null) {
      return null;
    }

    final decoded = jsonDecode(valor);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Endereço persistido inválido.');
    }
    return Endereco.fromJson(decoded);
  }

  @override
  Future<void> salvarEndereco(Endereco endereco) {
    return _preferences.setString(_chaveEndereco, jsonEncode(endereco.toJson()));
  }
}
