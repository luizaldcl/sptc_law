// constants/categorias.dart
// Arquivo para facilitar a manutenção das categorias

class CategoriasHelper {

  // Ícones sugeridos para cada categoria (opcional)
  static const Map<String, dynamic> iconesCategoria = {
    'Veículos e Viaturas': '🚗',
    'Escalas e Diárias': '📅',
    'Recursos Humanos': '👤',
    'Perícias e Laudos': '🔬',
    'Balística': '🔫',
    'Entorpecentes': '💊',
    'Equipamentos e Proteção': '🛡️',
    'Drones': '🚁',
    'Documentação e Requisições': '📝',
    'Procedimentos e Normas': '📊',
    'Jogos de Azar': '🎰',
    'Áudio e Vídeo': '🎥',
    'SAEP': '📋',
    'Outros Documentos': '📄',
  };

  // Mapeamento de temas para categorias
  static String getCategoria(String tema) {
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
      'Equipamentos de Proteção Individual - EPIs': 'Equipamentos e Proteção',

      // Drones
      'Drones': 'Drones',

      // Documentação e Requisições
      'Requisições': 'Documentação e Requisições',
      'Envio ao NBB e Relatórios de Análises (RA)': 'Documentação e Requisições',

      // Procedimentos e Normas
      'Procedimentos Operacionais Padrão - POPs': 'Procedimentos e Normas',
      'Ordens de Serviço SPTC': 'Procedimentos e Normas',
      'ORdens de Serviço SPTC': 'Procedimentos e Normas', // Typo no Firestore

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

  // Lista de todas as categorias (ordenada)
  static List<String> get todasCategorias => [
    'Áudio e Vídeo',
    'Balística',
    'Documentação e Requisições',
    'Drones',
    'Entorpecentes',
    'Equipamentos e Proteção',
    'Escalas e Diárias',
    'Jogos de Azar',
    'Perícias e Laudos',
    'Procedimentos e Normas',
    'Recursos Humanos',
    'SAEP',
    'Veículos e Viaturas',
    'Outros Documentos',
  ];
}