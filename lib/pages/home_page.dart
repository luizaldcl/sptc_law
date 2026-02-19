import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/sptc_app_bar.dart';
import 'search_page.dart';
import  'resolucoes_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  // Busca todos os temas únicos
  Future<Map<String, Map<String, int>>> _buscarTemasECategorias() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('resolucoes')
        .get();

    // Estrutura: tema -> categoria -> quantidade
    Map<String, Map<String, int>> estrutura = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final tema = (data['tema'] ?? 'Sem tema').toString().trim();
      final categoria = (data['categoria'] ?? '').toString().trim();

      if (!estrutura.containsKey(tema)) {
        estrutura[tema] = {};
      }

      if (categoria.isEmpty) {
        // Resolução sem categoria
        estrutura[tema]!['_sem_categoria'] =
            (estrutura[tema]!['_sem_categoria'] ?? 0) + 1;
      } else {
        // Resolução com categoria
        estrutura[tema]![categoria] =
            (estrutura[tema]![categoria] ?? 0) + 1;
      }
    }

    return estrutura;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SptcAppBar(
        leading: IconButton(
          icon: const Icon(Icons.search, size: 30, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            );
          },
        ),
      ),
      body: FutureBuilder<Map<String, Map<String, int>>>(
        future: _buscarTemasECategorias(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar dados.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final estrutura = snapshot.data!;
          final temasOrdenados = estrutura.keys.toList()..sort();

          return ListView.builder(
            itemCount: temasOrdenados.length,
            itemBuilder: (context, index) {
              final tema = temasOrdenados[index];
              final categorias = estrutura[tema]!;

              // Conta total de resoluções do tema
             // final totalResolucoes = categorias.values.fold(0, (sum, count) => sum + count);

              // Separa categorias nomeadas de resoluções sem categoria
              final categoriasNomeadas = Map.fromEntries(
                  categorias.entries.where((e) => e.key != '_sem_categoria')
              );
              final semCategoria = categorias['_sem_categoria'] ?? 0;

              // Se não tem nenhuma categoria nomeada, mostra card simples
              if (categoriasNomeadas.isEmpty) {
                return Card(
                  color: Colors.grey[800],
                  child: ListTile(
                    title: Text(
                      tema,
                      style: const TextStyle(fontSize: 22, color: Colors.white),
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResolucoesPage(
                            tema: tema,
                            categoria: null,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }

              // Se tem categorias, mostra expansível
              return Card(
                color: Colors.grey[800],
                child: ExpansionTile(
                  title: Text(
                    tema,
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  iconColor: Colors.white,
                  collapsedIconColor: Colors.white,
                  children: [
                    // Lista as categorias
                    ...categoriasNomeadas.entries.map((entry) {
                      final nomeCategoria = entry.key;

                      return ListTile(
                        contentPadding: const EdgeInsets.only(left: 32, right: 16),
                        leading: const Icon(Icons.folder_outlined, color: Colors.white70),
                        title: Text(
                          nomeCategoria,
                          style: const TextStyle(fontSize: 18, color: Colors.white70),
                        ),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResolucoesPage(
                                tema: tema,
                                categoria: nomeCategoria,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),

                    // Se tem resoluções sem categoria, mostra no final
                    if (semCategoria > 0)
                      ListTile(
                        contentPadding: const EdgeInsets.only(left: 32, right: 16),
                        leading: const Icon(Icons.description_outlined, color: Colors.white70),
                        title: Text(
                          'Outras resoluções',
                          style: const TextStyle(fontSize: 18, color: Colors.white70, fontStyle: FontStyle.italic),
                        ),
                        subtitle: Text(
                          '$semCategoria resolução${semCategoria != 1 ? 'ões' : ''}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResolucoesPage(
                                tema: tema,
                                categoria: '', // String vazia = sem categoria
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}