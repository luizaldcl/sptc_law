import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/sptc_app_bar.dart';
import 'search_page.dart';
import 'resolucoes_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  // Mapeamento de temas para categorias
  String _getCategoriaPorTema(String tema) {
    final categorias = {
      // Veículos e Viaturas
      'Veículos - Exames e procedimentos': 'Veículos e Viaturas',
      'Uso de Viatura': 'Veículos e Viaturas',

      // Escalas e Diárias
      'Escalas de trabalho': 'Escalas e Diárias',
      'Escala de trabalho': 'Escalas e Diárias',
      'Diárias': 'Escalas e Diárias',
      'Afastamento em eventos': 'Escalas e Diárias',

      // Recursos Humanos
      'Recursos Humanos': 'Recursos Humanos',

      // Perícias e Laudos
      'Laudos': 'Perícias e Laudos',
      'Amostragem': 'Perícias e Laudos',
      'Atribuições do IC': 'Perícias e Laudos',

      // Balística
      'Balística': 'Balística',

      // Entorpecentes
      'Entorpecentes': 'Entorpecentes',

      // Equipamentos e Proteção
      'Equipamentos de Proteção Individual - EPIs': 'Uso de EPI',

      // Drones
      'Drones': 'Drones',

      // Documentação e Requisições
      'Requisições': 'Documentação e Requisições',

      //NBB
      'Núcleo de Biologia e Bioquímica': 'Núcleo de Biologia e Bioquímica',

      // Procedimentos e Normas
      'Procedimentos Operacionais Padrão - POPs': 'Procedimentos e Normas',

      //ORDENS DE SERVIÇO
      'Ordens de Serviço SPTC': 'Ordens de Serviço',


      // Jogos de Azar
      'Jogos de Azar': 'Jogos de Azar',

      // Áudio e Vídeo
      'Transcrição de áudios e vídeos': 'Áudio e Vídeo',

      // SAEP
      'SAEP': 'SAEP',

      // Outros Documentos
      'Outros documentos': 'Outros Documentos',
    };

    return categorias[tema] ?? 'Outros Documentos';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _temasStream() {
    return FirebaseFirestore.instance
        .collection("temas")
        .orderBy('titulo')
        .snapshots();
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
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _temasStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar dados.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // Agrupar temas por categoria
          Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>> categorias = {};

          for (var doc in docs) {
            final titulo = (doc.data()['titulo'] ?? '').toString();
            final categoria = _getCategoriaPorTema(titulo);

            if (!categorias.containsKey(categoria)) {
              categorias[categoria] = [];
            }
            categorias[categoria]!.add(doc);
          }

          // Ordenar categorias alfabeticamente
          final categoriasOrdenadas = categorias.keys.toList()..sort();

          return ListView.builder(
            itemCount: categoriasOrdenadas.length,
            itemBuilder: (context, catIndex) {
              final categoria = categoriasOrdenadas[catIndex];
              final temasDaCategoria = categorias[categoria]!;

              // Se só tem 1 tema na categoria, mostra direto sem expansão
              if (temasDaCategoria.length == 1) {
                final doc = temasDaCategoria[0];
                final titulo = (doc.data()['titulo'] ?? '').toString();

                return Card(
                  color: Colors.grey[800],
                  child: ListTile(
                    title: Text(
                      categoria,
                      style: const TextStyle(fontSize: 22, color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResolucoesPage(idTema: doc.id),
                        ),
                      );
                    },
                  ),
                );
              }

              // Se tem mais de 1 tema, mostra expansível
              return Card(
                color: Colors.grey[800],
                child: ExpansionTile(
                  title: Text(
                    categoria,
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${temasDaCategoria.length} temas',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                  iconColor: Colors.white,
                  collapsedIconColor: Colors.white,
                  children: temasDaCategoria.map((doc) {
                    final titulo = (doc.data()['titulo'] ?? '').toString();
                    return ListTile(
                      contentPadding: const EdgeInsets.only(left: 32, right: 16),
                      title: Text(
                        titulo,
                        style: const TextStyle(fontSize: 18, color: Colors.white70),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResolucoesPage(idTema: doc.id),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}