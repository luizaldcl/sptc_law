import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/sptc_app_bar.dart';
import 'pdf_view_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _allResolucoes = [];
  List<Map<String, dynamic>> _filteredResolucoes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllResolucoes();
  }

  Future<void> _loadAllResolucoes() async {
    try {
      // Carrega todos os temas
      final temasSnapshot = await FirebaseFirestore.instance
          .collection('temas')
          .get();

      List<Map<String, dynamic>> todasResolucoes = [];

      // Para cada tema, carrega suas resoluções
      for (var temaDoc in temasSnapshot.docs) {
        final resolucoesSnapshot = await FirebaseFirestore.instance
            .collection('temas')
            .doc(temaDoc.id)
            .collection('resolucoes')
            .get();

        for (var resolucaoDoc in resolucoesSnapshot.docs) {
          final data = resolucaoDoc.data();
          data['id'] = resolucaoDoc.id;
          data['temaId'] = temaDoc.id;
          data['temaTitulo'] = temaDoc.data()['titulo'] ?? '';
          todasResolucoes.add(data);
        }
      }

      // Ordena por data (mais recente primeiro)
      todasResolucoes.sort((a, b) {
        final aTime = a['dataTime'] as Timestamp?;
        final bTime = b['dataTime'] as Timestamp?;
        if (aTime == null || bTime == null) return 0;
        return bTime.compareTo(aTime);
      });

      setState(() {
        _allResolucoes = todasResolucoes;
        _filteredResolucoes = todasResolucoes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar dados: $e')),
        );
      }
    }
  }

  void _filterResolucoes(String query) {
    if (query.isEmpty) {
      setState(() => _filteredResolucoes = _allResolucoes);
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredResolucoes = _allResolucoes.where((resolucao) {
        final titulo = (resolucao['titulo'] ?? '').toString().toLowerCase();
        final subtitulo = (resolucao['subtitulo'] ?? '').toString().toLowerCase();
        final tema = (resolucao['temaTitulo'] ?? '').toString().toLowerCase();

        return titulo.contains(lowerQuery) ||
            subtitulo.contains(lowerQuery) ||
            tema.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: const SptcAppBar(),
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
          // Conteúdo
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Campo de busca
                TextField(
                  controller: _searchController,
                  onChanged: _filterResolucoes,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _filterResolucoes('');
                      },
                    ),
                    hintText: 'Palavras-chave',
                  ),
                ),
                const SizedBox(height: 20),

                // Contador de resultados
                if (!_isLoading && _searchController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${_filteredResolucoes.length} resultado(s) encontrado(s)',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                // Lista de resultados
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredResolucoes.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchController.text.isEmpty
                              ? Icons.search
                              : Icons.search_off,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Digite algo para pesquisar'
                              : 'Nenhum resultado encontrado',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    itemCount: _filteredResolucoes.length,
                    itemBuilder: (context, index) {
                      final resolucao = _filteredResolucoes[index];
                      final titulo = (resolucao['titulo'] ?? 'Sem título').toString();
                      final subtitulo = (resolucao['subtitulo'] ?? '').toString();
                      final url = (resolucao['url'] ?? '').toString();
                      final temaTitulo = (resolucao['temaTitulo'] ?? '').toString();

                      return Card(
                        elevation: 6,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            color: Colors.black54,
                            width: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: ListTile(
                          title: Text(
                            titulo,
                            style: const TextStyle(fontSize: 20),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitulo.isNotEmpty)
                                Text(subtitulo),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.folder_outlined,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      temaTitulo,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () {
                            if (url.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('PDF não disponível'),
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
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}