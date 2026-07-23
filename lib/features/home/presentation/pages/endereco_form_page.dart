import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/viewmodels/endereco_form_view_model.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

class EnderecoFormPage extends StatefulWidget {
  const EnderecoFormPage({
    required this.viaCepRepository,
    this.enderecoInicial,
    super.key,
  });

  final ViaCepRepository viaCepRepository;
  final Endereco? enderecoInicial;

  @override
  State<EnderecoFormPage> createState() => _EnderecoFormPageState();
}

class _EnderecoFormPageState extends State<EnderecoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final EnderecoFormViewModel _viewModel;
  late final TextEditingController _cepController;
  late final TextEditingController _logradouroController;
  late final TextEditingController _numeroController;
  late final TextEditingController _complementoController;
  late final TextEditingController _bairroController;
  late final TextEditingController _cidadeController;
  late final TextEditingController _ufController;

  @override
  void initState() {
    super.initState();
    final endereco = widget.enderecoInicial;
    _viewModel = EnderecoFormViewModel(widget.viaCepRepository)
      ..addListener(_reconstruir);
    _cepController = TextEditingController(text: endereco?.cep ?? '');
    _logradouroController = TextEditingController(text: endereco?.logradouro ?? '');
    _numeroController = TextEditingController(text: endereco?.numero ?? '');
    _complementoController = TextEditingController(text: endereco?.complemento ?? '');
    _bairroController = TextEditingController(text: endereco?.bairro ?? '');
    _cidadeController = TextEditingController(text: endereco?.cidade ?? '');
    _ufController = TextEditingController(text: endereco?.uf ?? '');
  }

  void _reconstruir() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _aoAlterarCep(String valor) async {
    final endereco = await _viewModel.atualizarCep(valor);
    if (!mounted || endereco == null || valor != _cepController.text) {
      return;
    }
    _aplicarEnderecoViaCep(endereco);
  }

  void _aplicarEnderecoViaCep(EnderecoViaCep endereco) {
    _cepController.text = endereco.cep;
    _logradouroController.text = endereco.logradouro;
    _complementoController.text = endereco.complemento;
    _bairroController.text = endereco.bairro;
    _cidadeController.text = endereco.cidade;
    _ufController.text = endereco.uf;
  }

  void _salvar() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      Endereco(
        cep: _cepController.text,
        logradouro: _logradouroController.text.trim(),
        numero: _numeroController.text.trim(),
        complemento: _complementoController.text.trim(),
        bairro: _bairroController.text.trim(),
        cidade: _cidadeController.text.trim(),
        uf: _ufController.text.trim().toUpperCase(),
      ),
    );
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_reconstruir)
      ..dispose();
    _cepController.dispose();
    _logradouroController.dispose();
    _numeroController.dispose();
    _complementoController.dispose();
    _bairroController.dispose();
    _cidadeController.dispose();
    _ufController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro de endereço')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _campoCep(),
                  if (_viewModel.consultando)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(),
                    ),
                  if (_viewModel.erro != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _viewModel.erro!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _campo(_logradouroController, 'Logradouro', obrigatorio: true),
                  const SizedBox(height: 16),
                  _campo(_numeroController, 'Número',
                      obrigatorio: true, teclado: TextInputType.streetAddress),
                  const SizedBox(height: 16),
                  _campo(_complementoController, 'Complemento'),
                  const SizedBox(height: 16),
                  _campo(_bairroController, 'Bairro', obrigatorio: true),
                  const SizedBox(height: 16),
                  _campo(_cidadeController, 'Cidade', obrigatorio: true),
                  const SizedBox(height: 16),
                  _campo(_ufController, 'UF',
                      obrigatorio: true,
                      limite: 2,
                      acao: TextInputAction.done),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _salvar,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Salvar endereço'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _campoCep() {
    return TextFormField(
      controller: _cepController,
      decoration: const InputDecoration(labelText: 'CEP'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(8),
      ],
      onChanged: _aoAlterarCep,
      validator: (valor) {
        final cep = valor?.replaceAll(RegExp(r'\D'), '') ?? '';
        return cep.length == 8 ? null : 'Informe um CEP com 8 dígitos.';
      },
    );
  }

  Widget _campo(
    TextEditingController controller,
    String label, {
    bool obrigatorio = false,
    TextInputType teclado = TextInputType.text,
    int? limite,
    TextInputAction acao = TextInputAction.next,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: teclado,
      textInputAction: acao,
      textCapitalization: TextCapitalization.words,
      inputFormatters: limite == null ? null : [LengthLimitingTextInputFormatter(limite)],
      validator: !obrigatorio
          ? null
          : (valor) => valor == null || valor.trim().isEmpty
              ? 'Informe $label.'
              : null,
    );
  }
}
