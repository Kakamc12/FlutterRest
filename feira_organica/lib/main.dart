import 'package:flutter/material.dart';
import 'cadastro_hortalica_page.dart';
import 'services/hortalica_service.dart';
import 'dart:convert';

final navigatorKey = GlobalKey<NavigatorState>();

final List<Map<String,String>> hortalicas = [];

class FeiraPage extends StatefulWidget {
  const FeiraPage({super.key});

  @override
  State<FeiraPage> createState() {
    return _FeiraPageState();
  }

}

class _FeiraPageState extends State<FeiraPage> {

  @override
  void initState() {
    super.initState();
    testarAPI();
  }

  void mostrarErro(String mensagem) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> testarAPI() async {

    try {
      final response = await HortalicaService.listarHortalicas();
      debugPrint('Status: ${response.statusCode}');
      debugPrint('JSON: ${response.body}');

      if(response.statusCode == 200){

        final dados = jsonDecode(response.body);
        final lista = dados is List ? dados : dados['response'];
        debugPrint('Quantidade de hortaliças: ${lista.length}');

        final hortalicasConvertidas = (lista as List).map((item){
          return <String,String>{
            'id' : item['id'].toString(),
            'nome' : item['nome']?.toString() ?? '',
            'origem' : item['origem']?.toString() ?? '',
            'preco' : item['preco']?.toString() ?? '',
          };
        }).toList();
        debugPrint('Hortaliças convertidas: $hortalicasConvertidas');

        if(!mounted) return;
        setState(() {
          hortalicas.clear();
          hortalicas.addAll(hortalicasConvertidas);
        });

      } else {
        mostrarErro('Erro ao listar hortaliças (status ${response.statusCode}).');
      }
    } catch (e) {
      debugPrint('ERRO REAL: $e');
      mostrarErro('Falha ao conectar com a API.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Feira Orgânica"),
      ),
      body: ListView.builder(
        itemCount: hortalicas.length,
        itemBuilder: (context, index) {
          return ListTile(

            onTap: () async {
              final hortalicaEditada = await Navigator.push<Map<String,String>>(
                navigatorKey.currentContext!,
                MaterialPageRoute(
                  builder: (context) => CadastroHortalicaPage(hortalica: hortalicas[index]),
                ),
              );
              if(hortalicaEditada != null && mounted){
                final id = hortalicas[index]['id']!;
                final dadosAPI = {
                  'nome' : hortalicaEditada['nome']!,
                  'origem' : hortalicaEditada['origem']!,
                  'preco' : double.parse(hortalicaEditada['preco']!),
                };
                debugPrint('Dados para UPDATE: $dadosAPI');

                try {
                  final response = await HortalicaService.atualizarHortalica(id, dadosAPI);
                  debugPrint('Status: ${response.statusCode}');
                  debugPrint('JSON: ${response.body}');
                  if(response.statusCode == 200 || response.statusCode == 201){
                    await testarAPI();
                  } else {
                    mostrarErro('Erro ao alterar hortaliça (status ${response.statusCode}).');
                  }
                } catch (e) {
                  debugPrint('ERRO REAL: $e');
                  mostrarErro('Falha ao conectar com a API.');
                }
              }
            },

            leading: const Icon(Icons.eco),
            title: Text(hortalicas[index]['nome']!),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hortalicas[index]['origem']!),
                Text('R\$ ${hortalicas[index]['preco']!}/kg'),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Excluir Hortaliça'),
                    content: Text('Deseja excluir ${hortalicas[index]['nome']!}?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () async {
                          final id = hortalicas[index]['id']!;
                          Navigator.pop(context);
                          try {
                            final response = await HortalicaService.excluirHortalica(id);
                            debugPrint('Status: ${response.statusCode}');
                            debugPrint('JSON: ${response.body}');
                            if(response.statusCode == 200 || response.statusCode == 204){
                              await testarAPI();
                            } else {
                              mostrarErro('Erro ao excluir hortaliça (status ${response.statusCode}).');
                            }
                          } catch (e) {
                            debugPrint('ERRO REAL: $e');
                            mostrarErro('Falha ao conectar com a API.');
                            }
                        },
                        child: Text('Excluir'),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final novaHortalica = await Navigator.push<Map<String,String>>(
            navigatorKey.currentContext!,
            MaterialPageRoute(
              builder: (context) => CadastroHortalicaPage(),
            ),
          );
          debugPrint('Hortaliça recebida $novaHortalica');
          if(novaHortalica != null){
            final dadosAPI = {
              'nome' : novaHortalica['nome']!,
              'origem' : novaHortalica['origem']!,
              'preco' : double.parse(novaHortalica['preco']!),
            };
            debugPrint('Dados para API: $dadosAPI');
            try {
              final response = await HortalicaService.cadastrarHortalica(dadosAPI);
              debugPrint('Status: ${response.statusCode}');
              debugPrint('JSON: ${response.body}');
              if(response.statusCode == 200 || response.statusCode == 201){
                await testarAPI();
              } else {
                mostrarErro('Erro ao cadastrar hortaliça (status ${response.statusCode}).');
              }
            } catch (e) {
            debugPrint('ERRO REAL: $e');
            mostrarErro('Falha ao conectar com a API.');
            }
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

void main(){
  runApp(MaterialApp(
    navigatorKey: navigatorKey,
    debugShowCheckedModeBanner: false,
    home: const FeiraPage(),
  ));
}