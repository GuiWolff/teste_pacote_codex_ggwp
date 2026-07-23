import 'package:flutter/material.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';

class EnderecoCard extends StatelessWidget {
  const EnderecoCard({required this.endereco, super.key});

  final Endereco endereco;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final detalhes = <String>[
      if (endereco.complemento.isNotEmpty) endereco.complemento,
      if (endereco.bairro.isNotEmpty) endereco.bairro,
      if (endereco.cidadeEUf.isNotEmpty) endereco.cidadeEUf,
      if (endereco.cepFormatado.isNotEmpty) 'CEP ${endereco.cepFormatado}',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: 'Endereço salvo',
              child: Icon(Icons.location_on_outlined, color: colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    endereco.logradouroENumero,
                    style: textTheme.titleMedium,
                  ),
                  if (detalhes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final detalhe in detalhes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(detalhe, style: textTheme.bodyMedium),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
