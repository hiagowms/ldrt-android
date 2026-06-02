import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ldrt/models/disease.dart';

class ConditionDetailScreen extends StatefulWidget {
  final Disease selectedItem;
  final String searchType; // 'Doença' ou 'Fator de Risco'
  final List<Disease> allDiseases;

  const ConditionDetailScreen({
    super.key,
    required this.selectedItem,
    required this.searchType,
    required this.allDiseases,
  });

  @override
  ConditionDetailScreenState createState() => ConditionDetailScreenState();
  }


class ConditionDetailScreenState extends State<ConditionDetailScreen> {
  // Mapa contendo os textos adicionais para determinados fatores de risco.
  final Map<String, String> expansionTexts = {
    "Fatores psicossociais relacionados a: gestão organizacional":
        "Deficiências na administração de recursos humanos, que incluem estilo de comando, modalidades de pagamento e contratação [terceirização, trabalho intermitente, MEI, pejotização e uberização], participação, acesso a integração e treinamento, serviços de assistência social, mecanismos de avaliação de desempenho e estratégias para gerenciar mudanças que afetam as pessoas, entre outros",
    "Fatores psicossociais relacionados a: contexto da organização do trabalho":
        "Deficiência nas formas de comunicação, tecnologia, modalidade de organização do trabalho e demandas qualitativas e quantitativas do trabalho, entre outros",
    "Fatores psicossociais relacionados a: característica das relações sociais no trabalho":
        "Deficiência no clima das relações, coesão e qualidade das interações, inclusive trabalho em equipe, assédio psicológico, entre outros",
    "Fatores psicossociais relacionados a: conteúdo das tarefas do trabalho":
        "Exigências de carga mental (velocidade, complexidade, atenção, profundidade, variedade e restrição de tempo); o próprio conteúdo da tarefa que é definida através do nível de responsabilidade direta (por bens, pela segurança de outros, por informações confidenciais, pela vida e saúde de outros, por orientação e resultados); demandas emocionais (pelo atendimento ao cliente); especificação de sistemas de controle e definição de funções, entre outros",
    "Fatores psicossociais relacionados a: condição do ambiente de trabalho":
        "Deficiência em aspectos físicos (temperatura, ruído, iluminação, ventilação, vibração); químicos; biológicos; projeto de trabalho e saneamento, como fatores psicossociais agravantes ou coadjuvantes",
    "Fatores psicossociais relacionados a: interação pessoa-tarefa":
        "Avaliar a relevância do conhecimento e das habilidades que a pessoa possui em relação às demandas da tarefa, os níveis de iniciativa e autonomia permitidos e de reconhecimento, bem como a identificação da pessoa com a tarefa e com a organização",
    "Fatores psicossociais relacionados a: jornada de trabalho":
        "Problemas na organização e duração da jornada de trabalho; existência ou ausência de pausas durante o dia, diferente da hora das refeições; trabalho em turno e noturno; tipo e frequência de rotação dos turnos; número e frequência de horas extras mensais e duração e frequência de intervalos semanais; Trabalho intermitente",
    "Fatores psicossociais relacionados a: risco de morte e trauma no trabalho":
        "Amputações e esmagamentos, queimaduras, choques elétricos de alta tensão, acidentes de trânsito, queda de alturas, explosões, afogamentos e outros; assaltos, assaltos/ataques à integridade física, entre outros"
  };

  // Set para controlar quais itens (fatores de risco) estão expandidos.
  final Set<String> _expandedItems = {};

  // Variável para controlar se o título está expandido
  bool _isTitleExpanded = false;
  
  // Método para verificar se um fator de risco pode ser expandido
  bool _canExpand(String text) {
    return expansionTexts.containsKey(text.trim());
  }

  // Cores para os dois modos
  final Color _diseaseColor = const Color(0xFF1A237E); // Azul escuro para doenças
  final Color _riskFactorColor = const Color(0xFF006064); // Ciano escuro para fatores de risco

  Color get _currentModeColor => widget.searchType == 'Doença' ? _diseaseColor : _riskFactorColor;

  // Função para remover acentos (diacríticos)
  String removeDiacritics(String str) {
    var withDia =
        'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõöøùúûüýþÿ';
    var withoutDia =
        'AAAAAAACEEEEIIIIDNOOOOOOUUUUYbsaaaaaaaceeeeiiiionoooooouuuuyty';
    String result = '';
    for (int i = 0; i < str.length; i++) {
      int index = withDia.indexOf(str[i]);
      if (index >= 0) {
        result += withoutDia[index];
      } else {
        result += str[i];
      }
    }
    return result;
  }

  String _normalizeText(String text) {
    return removeDiacritics(text.toLowerCase()).trim();
  }

  // Retorna uma lista única dos itens associados.
  List<String> _getUniqueItems() {
    if (widget.searchType == 'Doença') {
      final Set<String> items = {};
      for (var d in widget.allDiseases) {
        if (_normalizeText(d.nomeCondicao) ==
            _normalizeText(widget.selectedItem.nomeCondicao)) {
          items.add(d.fatorDeRisco.trim());
        }
      }
      return items.toList();
    } else {
      final Set<String> items = {};
      for (var d in widget.allDiseases) {
        if (_normalizeText(d.fatorDeRisco) ==
            _normalizeText(widget.selectedItem.fatorDeRisco)) {
          items.add('${d.nomeCondicao.trim()} - ${d.cidComPonto.trim()}');
        }
      }
      return items.toList();
    }
  }

  void _onItemTap(BuildContext context, String item) {
    if (widget.searchType == 'Doença') {
      final riskDisease = widget.allDiseases.firstWhere(
          (d) => _normalizeText(d.fatorDeRisco.trim()) == _normalizeText(item));
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConditionDetailScreen(
            selectedItem: riskDisease,
            searchType: 'Agente e/ou Fator de Risco',
            allDiseases: widget.allDiseases,
          ),
        ),
      );
    } else {
      final nameFromItem = item.split(' - ').first.trim();
      final conditionDisease = widget.allDiseases.firstWhere(
          (d) =>
              _normalizeText(d.nomeCondicao.trim()) ==
              _normalizeText(nameFromItem));
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConditionDetailScreen(
            selectedItem: conditionDisease,
            searchType: 'Doença',
            allDiseases: widget.allDiseases,
          ),
        ),
      );
    }
  }

  void _copyToClipboard(String text, {bool showSnackbar = true, String? itemKey}) {
    String textToCopy = text;
    if (itemKey != null && _expandedItems.contains(itemKey) && expansionTexts.containsKey(itemKey)) {
      textToCopy = '$text\n\n${expansionTexts[itemKey]!}';
    }
    Clipboard.setData(ClipboardData(text: textToCopy));
    if (showSnackbar) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Texto copiado para a área de transferência'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _copyTitle() {
    final String headerText = widget.searchType == 'Doença'
        ? '${widget.selectedItem.nomeCondicao.trim()} - ${widget.selectedItem.cidComPonto.trim()}'
        : widget.selectedItem.fatorDeRisco.trim();
    final String titleText = widget.searchType == 'Doença'
        ? widget.selectedItem.nomeCondicao.trim()
        : widget.selectedItem.fatorDeRisco.trim();
    String textToCopy = headerText;
    
    // Se o título estiver expandido e tiver texto de expansão, incluir o texto expandido
    if (_canExpand(titleText) && _isTitleExpanded) {
      textToCopy = '$headerText\n\n${expansionTexts[titleText]!}';
    }
    
    Clipboard.setData(ClipboardData(text: textToCopy));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Texto copiado para a área de transferência'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyAllContent() {
    final String headerText = widget.searchType == 'Doença'
        ? '${widget.selectedItem.nomeCondicao.trim()} - ${widget.selectedItem.cidComPonto.trim()}'
        : widget.selectedItem.fatorDeRisco.trim();
    final String titleText = widget.searchType == 'Doença'
        ? widget.selectedItem.nomeCondicao.trim()
        : widget.selectedItem.fatorDeRisco.trim();
    final uniqueItems = _getUniqueItems();
    String allText = '';
    
    // Se o título tiver texto de expansão e estiver expandido, inclui o texto
    if (_canExpand(titleText) && _isTitleExpanded) {
      allText = '$headerText\n${expansionTexts[titleText]!}\n\n';
    } else {
      allText = '$headerText:\n\n';
    }
    
    for (var item in uniqueItems) {
      allText += '- $item';
      if (_expandedItems.contains(item) && expansionTexts.containsKey(item)) {
        allText += '\n  ${expansionTexts[item]!}';
      }
      allText += '\n';
    }
    Clipboard.setData(ClipboardData(text: allText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Texto copiado para a área de transferência'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _navigateToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final String headerText = widget.searchType == 'Doença'
        ? '${widget.selectedItem.nomeCondicao.trim()} - ${widget.selectedItem.cidComPonto.trim()}'
        : widget.selectedItem.fatorDeRisco.trim();
    final String titleText = widget.searchType == 'Doença'
        ? widget.selectedItem.nomeCondicao.trim()
        : widget.selectedItem.fatorDeRisco.trim();
    final bool titleCanExpand = _canExpand(titleText);
    final uniqueItems = _getUniqueItems();

    final String appBarTitle = widget.searchType == 'Doença'
        ? ''
        : '';

    // Corrigindo a string para sempre mostrar "Agente e/ou Fator de Risco"
    final String displayType = widget.searchType == 'Doença' 
        ? 'Doença'
        : 'Agente e/ou Fator de Risco';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appBarTitle,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: _currentModeColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy, color: Colors.white),
            onPressed: _copyAllContent,
            tooltip: 'Copiar tudo',
          ),
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: _navigateToHome,
            tooltip: 'Página Inicial',
          ),
        ],
      ),
      body: ListView(
        // Adicionando padding inferior para evitar que o último item fique parcialmente
        // coberto pela barra de navegação do Android
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 64.0),
        children: [
          // Banner com o tipo de visualização
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: _currentModeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(
                color: _currentModeColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  widget.searchType == 'Doença' ? Icons.medical_services : Icons.warning,
                  color: _currentModeColor,
                ),
                const SizedBox(width: 8.0),
                Text(
                  'Visualizando $displayType',
                  style: TextStyle(
                    color: _currentModeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cabeçalho com o título principal
          Card(
            elevation: 4,
            color: _currentModeColor.withValues(alpha: 0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
              side: BorderSide(
                color: _currentModeColor.withValues(alpha: 0.3),
              ),
            ),
            child: InkWell(
              onLongPress: _copyTitle,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            headerText,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _currentModeColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (titleCanExpand)
                          IconButton(
                            icon: Icon(
                              _isTitleExpanded ? Icons.expand_less : Icons.expand_more,
                              color: _currentModeColor,
                            ),
                            onPressed: () {
                              setState(() {
                                _isTitleExpanded = !_isTitleExpanded;
                              });
                            },
                            tooltip: _isTitleExpanded ? 'Mostrar menos' : 'Mostrar mais',
                          ),
                      ],
                    ),
                    if (_isTitleExpanded && titleCanExpand)
                      Container(
                        margin: const EdgeInsets.only(top: 8.0),
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: Text(
                          expansionTexts[titleText]!,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Dica sobre interação
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    widget.searchType == 'Doença'
                        ? 'Toque em um agente ou fator de risco para ver outras doenças relacionadas. Segure para copiar.'
                        : 'Toque em uma doença para ver outros agentes e fatores de risco relacionados. Segure para copiar.',
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lista dos itens relacionados
          Text(
            widget.searchType == 'Doença'
                ? 'Agentes e/ou fatores de risco relacionados:'
                : 'Doenças relacionadas:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _currentModeColor,
            ),
          ),
          const SizedBox(height: 8),

          // Lista dos itens
          ...uniqueItems.map((item) {
            final bool canExpand = widget.searchType == 'Doença' && expansionTexts.containsKey(item);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: InkWell(
                onTap: () => _onItemTap(context, item),
                onLongPress: () => _copyToClipboard(item, itemKey: item),
                borderRadius: BorderRadius.circular(8.0),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (canExpand)
                            IconButton(
                              icon: Icon(
                                _expandedItems.contains(item) ? Icons.expand_less : Icons.expand_more,
                                color: _currentModeColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (_expandedItems.contains(item)) {
                                    _expandedItems.remove(item);
                                  } else {
                                    _expandedItems.add(item);
                                  }
                                });
                              },
                              tooltip: _expandedItems.contains(item) ? 'Mostrar menos' : 'Mostrar mais',
                            ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward),
                            color: _currentModeColor,
                            onPressed: () => _onItemTap(context, item),
                            tooltip: widget.searchType == 'Doença'
                                ? 'Ver doenças relacionadas a este agente/fator'
                                : 'Ver agentes e fatores relacionados a esta doença',
                          ),
                        ],
                      ),
                      if (_expandedItems.contains(item) && expansionTexts.containsKey(item))
                        Container(
                          margin: const EdgeInsets.only(top: 8.0),
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: Text(
                            expansionTexts[item]!,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}