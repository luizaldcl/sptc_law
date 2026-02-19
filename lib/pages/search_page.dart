import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../widgets/sptc_app_bar.dart';
import 'pdf_view_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  // Remove acentos para melhorar a busca
  String _removeAccents(String str) {
    const withAccents = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
    const withoutAccents = 'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

    String result = str;
    for (int i = 0; i < withAccents.length; i++) {
      result = result.replaceAll(withAccents[i], withoutAccents[i]);
    }
    return result;
  }

  void _onSearchChanged() {
    // Cancela o timer anterior se existir
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Cria novo timer de 500ms
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text);
    });
  }

  Future<void> _performSearch(String query) async {
    // Limpa resultados se query estiver vazia ou muito curta
    if (query.trim().isEmpty || query.trim().length < 3) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Remove acentos e converte para minúsculas
      final lowerQuery = _removeAccents(query.toLowerCase().trim());

      // Busca TODAS as resoluções de uma vez
      final snapshot = await FirebaseFirestore.instance
          .collection('resolucoes')
          .get();

      // Usa um Set para evitar duplicatas (baseado no ID do documento)
      Map<String, Map<String, dynamic>> resultsMap = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Remove acentos de todos os campos antes de comparar
        final titulo = _removeAccents((data['titulo'] ?? '').toString().toLowerCase());
        final subtitulo = _removeAccents((data['subtitulo'] ?? '').toString().toLowerCase());
        final tema = _removeAccents((data['tema'] ?? '').toString().toLowerCase());
        final categoria = _removeAccents((data['categoria'] ?? '').toString().toLowerCase());

        // Busca em todos os campos
        if (titulo.contains(lowerQuery) ||
            subtitulo.contains(lowerQuery) ||
            tema.contains(lowerQuery) ||
            categoria.contains(lowerQuery)) {

          // Usa o ID do documento como chave para evitar duplicatas
          resultsMap[doc.id] = {
            ...data,
            'id': doc.id,
          };
        }
      }

      // Converte de Map para List
      List<Map<String, dynamic>> results = resultsMap.values.toList();

      // Ordena por data (mais recente primeiro)
      results.sort((a, b) {
        final aTime = a['dataTime'] as Timestamp?;
        final bTime = b['dataTime'] as Timestamp?;

        // Se ambos não têm data, ordena por título
        if (aTime == null && bTime == null) {
          final aTitle = (a['titulo'] ?? '').toString();
          final bTitle = (b['titulo'] ?? '').toString();
          return aTitle.compareTo(bTitle);
        }

        // Se só um tem data, o que tem data vem primeiro
        if (aTime == null) return 1;
        if (bTime == null) return -1;

        // Ambos têm data, ordena por data (mais recente primeiro)
        return bTime.compareTo(aTime);
      });

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao buscar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final queryLength = _searchController.text.trim().length;
    final showMinCharsMessage = queryLength > 0 && queryLength < 3;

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
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                        : null,
                    hintText: 'Digite pelo menos 3 caracteres...',
                    helperText: 'Busca por título, subtítulo, tema ou categoria',
                    helperStyle: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Mensagem de caracteres mínimos
                if (showMinCharsMessage)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Colors.orange[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Digite mais ${3 - queryLength} caractere(s) para buscar',
                            style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Contador de resultados
                if (!_isLoading && queryLength >= 3)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${_searchResults.length} resultado(s) encontrado(s)',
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
                      : _buildResultsView(queryLength),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView(int queryLength) {
    if (queryLength < 3) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Digite pelo menos 3 caracteres\npara iniciar a busca',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhum resultado encontrado',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tente usar outras palavras-chave',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final resolucao = _searchResults[index];
        final titulo = (resolucao['titulo'] ?? 'Sem título').toString();
        final subtitulo = (resolucao['subtitulo'] ?? '').toString();
        final url = (resolucao['url'] ?? '').toString();
        final tema = (resolucao['tema'] ?? '').toString();
        final categoria = (resolucao['categoria'] ?? '').toString();

        return Card(
          elevation: 6,
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              color: Colors.black54,
              width: 0.5,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              titulo,
              style: const TextStyle(fontSize: 20),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitulo.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(subtitulo),
                ],
                const SizedBox(height: 8),
                // Mostra tema e categoria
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
                        categoria.isNotEmpty ? '$tema › $categoria' : tema,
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
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
}