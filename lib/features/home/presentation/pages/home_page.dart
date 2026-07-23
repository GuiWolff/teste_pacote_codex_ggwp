import 'package:flutter/material.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/pages/endereco_form_page.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/viewmodels/home_view_model.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/widgets/endereco_card.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.enderecoStorageRepository,
    required this.viaCepRepository,
    super.key,
  });

  final EnderecoStorageRepository enderecoStorageRepository;
  final ViaCepRepository viaCepRepository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(widget.enderecoStorageRepository)
      ..addListener(_reconstruir);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.carregar();
    });
  }

  void _reconstruir() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _abrirFormulario([Endereco? endereco]) async {
    final resultado = await Navigator.of(context).push<Endereco>(
      MaterialPageRoute(
        builder: (_) => EnderecoFormPage(
          viaCepRepository: widget.viaCepRepository,
          enderecoInicial: endereco,
        ),
      ),
    );
    if (!mounted || resultado == null) {
      return;
    }

    final salvo = await _viewModel.salvar(resultado);
    if (!mounted || salvo) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível salvar o endereço.')),
    );
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_reconstruir)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu endereço')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _conteudo(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _conteudo() {
    switch (_viewModel.status) {
      case HomeStatus.inicial:
      case HomeStatus.carregando:
        return const Center(child: CircularProgressIndicator());
      case HomeStatus.falha:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_viewModel.erro ?? 'Não foi possível carregar o endereço.'),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: _viewModel.carregar,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        );
      case HomeStatus.vazio:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_outlined, size: 48),
              const SizedBox(height: 16),
              const Text('Você ainda não cadastrou um endereço.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _abrirFormulario,
                icon: const Icon(Icons.add),
                label: const Text('Novo endereço'),
              ),
            ],
          ),
        );
      case HomeStatus.sucesso:
        final endereco = _viewModel.endereco;
        if (endereco == null) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EnderecoCard(endereco: endereco),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _viewModel.salvando
                  ? null
                  : () => _abrirFormulario(endereco),
              icon: const Icon(Icons.edit_outlined),
              label: Text(_viewModel.salvando ? 'Salvando...' : 'Editar endereço'),
            ),
          ],
        );
    }
  }
}
