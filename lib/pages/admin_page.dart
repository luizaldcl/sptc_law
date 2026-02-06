import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  bool _migrando = false;
  String _log = '';

  // Mapeamento de temas para categorias
  String _getCategoria(String tema) {
    final categorias = {
      'Veículos - Exames e procedimentos': 'Veículos e Viaturas',
      'Viaturas e seu uso': 'Veículos e Viaturas',
      'Escalas de trabalho': 'Escalas e Diárias',
      'Escala de trabalho': 'Escalas e Diárias',
      'Diárias': 'Escalas e Diárias',
      'Afastamento em eventos': 'Escalas e Diárias',
      'Recursos Humanos': 'Recursos Humanos',
      'Laudos': 'Perícias e Laudos',
      'Amostragem': 'Perícias e Laudos',
      'Atribuições do IC': 'Perícias e Laudos',
      'Balística': 'Balística',
      'Entorpecentes': 'Entorpecentes',
      'Equipamentos de Proteção Individual - EPIs': 'Equipamentos e Proteção',
      'Drones': 'Drones',
      'Requisições': 'Documentação e Requisições',
      'Envio ao NBB e Relatórios de Análises (RA)': 'Documentação e Requisições',
      'Procedimentos Operacionais Padrão - POPs': 'Procedimentos e Normas',
      'Ordens de Serviço SPTC': 'Procedimentos e Normas',
      'ORdens de Serviço SPTC': 'Procedimentos e Normas', // Typo no Firestore
      'Jogos de Azar': 'Jogos de Azar',
      'Transcrição de áudios e vídeos': 'Áudio e Vídeo',
      'SAEP': 'SAEP',
      'Outros documentos': 'Outros Documentos',
    };

    // Retorna a categoria mapeada ou 'Outros Documentos' se não encontrar
    final categoria = categorias[tema];
    if (categoria == null) {
      setState(() {
        _log += '⚠️  ATENÇÃO: Tema "$tema" não mapeado! Usando "Outros Documentos"\n';
      });
    }
    return categoria ?? 'Outros Documentos';
  }

  Future<void> _executarMigracao() async {
    setState(() {
      _migrando = true;
      _log = '🚀 Iniciando migração de categorias...\n\n';
    });

    try {
      // 1. Buscar todos os temas
      final temasSnapshot = await FirebaseFirestore.instance
          .collection('temas')
          .get();

      int totalResolucoes = 0;
      int sucessos = 0;
      int puladas = 0;
      int erros = 0;

      // 2. Para cada tema
      for (var temaDoc in temasSnapshot.docs) {
        final temaTitulo = temaDoc.data()['titulo'] ?? '';
        final categoria = _getCategoria(temaTitulo);

        setState(() {
          _log += '\n📁 Tema: $temaTitulo\n';
          _log += '   Categoria: $categoria\n';
        });

        // 3. Buscar resoluções do tema
        final resolucoesSnapshot = await FirebaseFirestore.instance
            .collection('temas')
            .doc(temaDoc.id)
            .collection('resolucoes')
            .get();

        // 4. Atualizar cada resolução
        for (var resolucaoDoc in resolucoesSnapshot.docs) {
          totalResolucoes++;

          try {
            final dados = resolucaoDoc.data();
            final categoriaExistente = dados['categoria'];

            // Se já tem categoria, pula
            if (categoriaExistente != null && categoriaExistente.toString().isNotEmpty) {
              puladas++;
              final idCurto = resolucaoDoc.id.length > 8
                  ? resolucaoDoc.id.substring(0, 8) + '...'
                  : resolucaoDoc.id;
              setState(() {
                _log += '   ⏭️  $idCurto já tem categoria (ignorando)\n';
              });
              continue;
            }

            // Se não tem categoria, adiciona
            await FirebaseFirestore.instance
                .collection('temas')
                .doc(temaDoc.id)
                .collection('resolucoes')
                .doc(resolucaoDoc.id)
                .update({
              'categoria': categoria,
              'temaTitulo': temaTitulo,
            });

            sucessos++;
            final idCurto = resolucaoDoc.id.length > 8
                ? resolucaoDoc.id.substring(0, 8) + '...'
                : resolucaoDoc.id;
            setState(() {
              _log += '   ✅ $idCurto atualizada\n';
            });

          } catch (e) {
            erros++;
            setState(() {
              _log += '   ❌ Erro: $e\n';
            });
          }
        }

        setState(() {
          _log += '   Total: ${resolucoesSnapshot.docs.length} resoluções\n';
        });
      }

      setState(() {
        _log += '\n🎉 Migração concluída!\n';
        _log += '📊 Estatísticas:\n';
        _log += '   - Total: $totalResolucoes resoluções\n';
        _log += '   - Atualizadas: $sucessos\n';
        _log += '   - Puladas: $puladas\n';
        _log += '   - Erros: $erros\n';
      });

    } catch (e) {
      setState(() {
        _log += '\n❌ Erro na migração: $e\n';
      });
    } finally {
      setState(() {
        _migrando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Migração'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Migração de Categorias',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Este processo adiciona o campo "categoria" nas resoluções que ainda não o possuem.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _migrando ? null : _executarMigracao,
              icon: _migrando
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.play_arrow),
              label: Text(_migrando ? 'Migrando...' : 'Executar Migração'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),

            const Text(
              'Log da Migração:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _log.isEmpty ? 'Aguardando execução...' : _log,
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}