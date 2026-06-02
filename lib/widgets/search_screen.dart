import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ldrt/models/disease.dart';
import 'package:ldrt/services/data_service.dart';
import 'package:ldrt/widgets/condition_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Disease> _allDiseases = [];
  List<Disease> _filteredDiseases = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchType = 'Doença';
  String _selectedCategory = 'Todos'; // Categoria padrão para o filtro

  // Cores para os dois modos de busca
  final Color _diseaseColor = const Color(0xFF1A237E); // Azul escuro para doenças
  final Color _riskFactorColor = const Color(0xFF006064); // Ciano escuro para fatores de risco

  Color get _currentModeColor => _searchType == 'Doença' ? _diseaseColor : _riskFactorColor;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final diseases = await DataService.loadDiseases();
    setState(() {
      _allDiseases = diseases;
      _filteredDiseases = diseases;
    });
  }

  // Função para remover acentos (diacríticos)
  String removeDiacritics(String str) {
    var withDia = 'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõöøùúûüýþÿ';
    var withoutDia = 'AAAAAAACEEEEIIIIDNOOOOOOUUUUYbsaaaaaaaceeeeiiiionoooooouuuuyty';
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

  void _filterSearchResults(String query) {
    if (query.isEmpty && _selectedCategory == 'Todos') {
      setState(() {
        _filteredDiseases = _allDiseases;
      });
      return;
    }

    final normalizedQuery = _normalizeText(query);
    List<Disease> filteredList = _allDiseases.where((disease) {
      final normalizedName = _normalizeText(disease.nomeCondicao);
      final normalizedCidSemPonto = _normalizeText(disease.cidSemPonto);
      final normalizedCidComPonto = _normalizeText(disease.cidComPonto);
      final normalizedRisk = _normalizeText(disease.fatorDeRisco);
      final normalizedCategory = _normalizeText(disease.categoria);

      // Aplicar filtro de categoria apenas para busca por Fator de Risco
      bool categoryMatch = _searchType == 'Fator de Risco' && _selectedCategory != 'Todos'
          ? normalizedCategory == _normalizeText(_selectedCategory)
          : true;

      if (_searchType == 'Doença') {
        return categoryMatch &&
            (normalizedName.contains(normalizedQuery) ||
                normalizedCidSemPonto.contains(normalizedQuery) ||
                normalizedCidComPonto.contains(normalizedQuery));
      } else {
        return categoryMatch && normalizedRisk.contains(normalizedQuery);
      }
    }).toList();

    setState(() {
      _filteredDiseases = filteredList;
    });
  }

  // Função para copiar texto para o clipboard
  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Texto copiado para a área de transferência'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Função para mostrar o diálogo de informações
void _showInfoDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Aplicativo para consulta rápida e eficiente da Lista de Doenças Relacionadas ao Trabalho (LDRT) baseado na PORTARIA GM/MS Nº 1.999, de 27 de novembro de 2023.',
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              const Text(
                'Recursos:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      '🔍 Busca bidirecional: Pesquise por uma doença para ver os agentes e fatores de risco associados, ou pesquise por um agente/fator de risco para descobrir as doenças relacionadas.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      '♾️ Navegação infinita: Toque em uma doença para ver seus agentes/fatores de risco. Depois, toque em qualquer um desses itens para ver outras doenças relacionadas – e continue explorando assim, sem limites.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      '📋 Cópia rápida: Toque e segure em um item para copiá-lo individualmente, ou toque no ícone de cópia para copiar todos os itens da lista de uma vez.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Desenvolvido por Hiago Wállacy Marques Silva (Médico – CEREST Botucatu), com revisão e divulgação realizados por equipe do CEREST Botucatu.',
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              const Text(
                'AVISOS LEGAIS (DISCLAIMER)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• Esse aplicativo não é oficial.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• Não substitui a consulta direta à portaria oficial do Ministério da Saúde.',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Aplicativo gratuito e sem anúncios, desenvolvido como ferramenta de utilidade pública para a saúde do trabalhador.',
                textAlign: TextAlign.justify,
                style: TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1A237E), // Define a cor do texto do botão
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Fechar'),
          ),
        ],
      );
    },
  );
}

  // Função para alternar entre "Doença" e "Fator de Risco"
  void _toggleSearchType() {
    setState(() {
      _searchType = _searchType == 'Doença' ? 'Fator de Risco' : 'Doença';
      _selectedCategory = 'Todos'; // Reseta o filtro ao alternar
      _filterSearchResults(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Criamos uma lista para armazenar os itens que serão mostrados
    List<dynamic> listItems = [];

    if (_searchType == 'Fator de Risco') {
      // Para fatores de risco, extraímos os fatores únicos da lista filtrada
      listItems = _filteredDiseases
          .map((d) => d.fatorDeRisco.trim())
          .toSet()
          .toList();
    } else {
      // Para doenças, criamos uma lista de pares únicos (nome_condicao, cid)
      final uniqueConditions = <String>{};
      final uniqueDiseases = <Disease>[];

      for (var disease in _filteredDiseases) {
        final key = '${disease.nomeCondicao.trim()}_${disease.cidComPonto.trim()}';
        if (!uniqueConditions.contains(key)) {
          uniqueConditions.add(key);
          uniqueDiseases.add(disease);
        }
      }

      listItems = uniqueDiseases;
    }

    // Cor de fundo com opacidade para o container de busca - Corrigido para usar valores inteiros
    final backgroundColor = Color.fromRGBO(
      _currentModeColor.r.toInt(),
      _currentModeColor.g.toInt(),
      _currentModeColor.b.toInt(),
      0.05,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Buscar - LDRT',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: _currentModeColor,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: _showInfoDialog,
            tooltip: 'Informações',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: backgroundColor,
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Buscar',
                          labelStyle: TextStyle(
                            color: _currentModeColor,
                          ),
                          hintText: _searchType == 'Doença'
                              ? 'Digite o nome da doença ou CID'
                              : 'Digite o agente ou fator de risco',
                          prefixIcon: Icon(
                            Icons.search,
                            color: _currentModeColor,
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: _currentModeColor),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: _currentModeColor, width: 2.0),
                          ),
                        ),
                        onChanged: _filterSearchResults,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Modo de busca:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: _currentModeColor),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: InkWell(
                          onTap: _toggleSearchType,
                          borderRadius: BorderRadius.circular(8.0),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _searchType == 'Doença'
                                      ? Icons.medical_services
                                      : Icons.warning,
                                  color: _currentModeColor,
                                ),
                                const SizedBox(width: 8.0),
                                Text(
                                  _searchType,
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: _currentModeColor,
                                  ),
                                ),
                                const SizedBox(width: 8.0),
                                Icon(
                                  Icons.swap_horiz,
                                  color: _currentModeColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Adicionado o filtro de categoria dentro do container principal
                if (_searchType == 'Fator de Risco')
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        // Texto "Categoria:" com o mesmo estilo de "Modo de busca:"
                        const Text(
                          'Categoria:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: _currentModeColor),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _selectedCategory,
                              underline: Container(),
                              // Estilo do texto igual ao do "Fator de Risco"
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: _currentModeColor,
                              ),
                              icon: Icon(
                                Icons.arrow_drop_down,
                                color: _currentModeColor,
                              ),
                              items: ['Todos', 'Físico', 'Químico', 'Biológico', 'Outro']
                                  .map(
                                    (String value) => DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategory = value!;
                                  _filterSearchResults(_searchController.text);
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: listItems.isEmpty
                ? const Center(
                    child: Text('Nenhum resultado encontrado'),
                  )
                : ListView.builder(
                    itemCount: listItems.length + 1, // +1 para incluir o container de dica
                    itemBuilder: (context, index) {
                      // Mostrar a dica primeiro (índice 0)
                      if (index == 0) {
                        return Container(
                          padding: const EdgeInsets.all(8.0),
                          margin: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(128, 128, 128, 0.1),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, size: 16),
                              const SizedBox(width: 8.0),
                              Expanded(
                                child: Text(
                                  _searchType == 'Doença'
                                      ? 'Toque em uma doença para listar os agentes e/ou fatores de risco relacionados.'
                                      : 'Toque em um agente ou fator de risco para listar as doenças relacionadas.',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      // Ajustar o índice para os itens reais da lista
                      final int itemIndex = index - 1;
                      
                      if (_searchType == 'Doença') {
                        final Disease disease = listItems[itemIndex];
                        final String displayText = '${disease.nomeCondicao.trim()} - ${disease.cidComPonto.trim()}';

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: ListTile(
                            title: Text(displayText),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ConditionDetailScreen(
                                    selectedItem: disease,
                                    searchType: 'Doença',
                                    allDiseases: _allDiseases,
                                  ),
                                ),
                              );
                            },
                            onLongPress: () => _copyToClipboard(displayText),
                          ),
                        );
                      } else {
                        final String factor = listItems[itemIndex];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: ListTile(
                            title: Text(factor),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              final Disease disease = _allDiseases.firstWhere(
                                (d) => _normalizeText(d.fatorDeRisco.trim()) ==
                                    _normalizeText(factor),
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ConditionDetailScreen(
                                    selectedItem: disease,
                                    searchType: 'Fator de Risco',
                                    allDiseases: _allDiseases,
                                  ),
                                ),
                              );
                            },
                            onLongPress: () => _copyToClipboard(factor),
                          ),
                        );
                      }
                    },
                  ),
          ),
        ],
      ),
    );
  }
}