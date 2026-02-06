import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/sptc_app_bar.dart';
import 'pdf_view_page.dart';

class ResolucoesPage extends StatelessWidget {
  final String idTema;

  const ResolucoesPage({
    Key? key, required this.idTema,
  }) : super(key: key);


  Stream<QuerySnapshot<Map<String, dynamic>>> _resolucoesStream() {
    return FirebaseFirestore.instance
        .collection("temas")
        .doc(idTema)
        .collection("resolucoes")
        .orderBy("dataTime")
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: const SptcAppBar(
        titleText: 'Legislações',
        backgroundColor: Colors.black,
        titleColor: Colors.white,
        titleFontSize: 35,
      ),
      body: Stack(
        children: [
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
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _resolucoesStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Erro ao carregar dados.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data();
                  final titulo = (data['titulo'] ?? '').toString();
                  final subtitulo = (data['subtitulo'] ?? '').toString();
                  final url = (data['url'] ?? '').toString();

                  return Card(
                    elevation: 6,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.black54, width: 0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ListTile(
                      title: Text(titulo, style: const TextStyle(fontSize: 20)),
                      subtitle: Text(subtitulo),
                      onTap: () {
                        if (url.isEmpty) return;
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
