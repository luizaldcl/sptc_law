import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/sptc_app_bar.dart';
import 'pdf_view_page.dart';

class ResolucoesPage extends StatelessWidget {
  final String tema;
  final String? categoria; // null = todas, '' = sem categoria, 'nome' = categoria específica

  const ResolucoesPage({
    Key? key,
    required this.tema,
    this.categoria,
  }) : super(key: key);

  Stream<QuerySnapshot<Map<String, dynamic>>> _resolucoesStream() {
    var query = FirebaseFirestore.instance
        .collection("resolucoes")
        .where('tema', isEqualTo: tema);

    // Se categoria for null, mostra TODAS as resoluções do tema
    if (categoria == null) {
      return query.orderBy("data"
          "", descending: true).snapshots();
    }

    // Se categoria for string vazia, mostra só resoluções SEM categoria
    if (categoria == '') {
      return query
          .where('categoria', isEqualTo: '')
          .orderBy("data", descending: true)
          .snapshots();
    }

    // Se categoria tiver nome, filtra por essa categoria específica
    return query
        .where('categoria', isEqualTo: categoria)
        .orderBy("data", descending: true)
        .snapshots();
  }

  String _getTitulo() {
    if (categoria == null) {
      return tema;
    }
    if (categoria == '') {
      return '$tema - Outras';
    }
    return '$tema - $categoria';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: SptcAppBar(
        titleText: _getTitulo(),
        backgroundColor: Colors.black,
        titleColor: Colors.white,
        titleFontSize: 24,
      ),
      body: Stack(
        children: [
          // Brasão de fundo
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage("lib/images/brasao_sptc.jpg"),
                colorFilter: ColorFilter.mode(
                  Colors.white.withOpacity(0.15),
                  BlendMode.dstATop,
                ),
              ),
            ),
          ),
          // Lista de resoluções
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _resolucoesStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Erro ao carregar dados: ${snapshot.error}'),
                    ],
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.description_outlined, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhuma resolução encontrada',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data();
                  final titulo = (data['titulo'] ?? 'Sem título').toString();
                  final subtitulo = (data['subtitulo'] ?? '').toString();
                  final url = (data['url'] ?? '').toString();

                  return Card(
                    elevation: 6,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.black54, width: 0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (subtitulo.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitulo,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ],
                      ),

                      onTap: () {
                        if (url.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PDF não disponível'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PdfViewPage(pdfUrl: url),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}