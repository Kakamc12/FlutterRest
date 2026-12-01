import 'package:flutter/material.dart';

class CadastroHortalicaPage extends StatefulWidget {
  final Map<String,String>? hortalica;
  const CadastroHortalicaPage({super.key, this.hortalica});

  @override
  State<CadastroHortalicaPage> createState() {
    return _CadastroHortalicaPageState();
  }

}

class _CadastroHortalicaPageState
    extends State<CadastroHortalicaPage> {

  final nomeController = TextEditingController();
  final origemController = TextEditingController();
  final precoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if(widget.hortalica != null){
      nomeController.text = widget.hortalica!['nome'] ?? '';
      origemController.text = widget.hortalica!['origem'] ?? '';
      precoController.text = widget.hortalica!['preco'] ?? '';
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    origemController.dispose();
    precoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Cadastro de Hortaliça'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [

            TextField(
              controller: nomeController,
              decoration: InputDecoration(
                labelText: 'Produto',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16.0),
            TextField(
              controller: origemController,
              decoration: InputDecoration(
                labelText: 'Origem',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16.0),
            TextField(
              controller: precoController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Preço/kg',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {

                String nome = nomeController.text;
                String origem = origemController.text;
                String preco = precoController.text.trim().replaceAll(',', '.');

                if(nome.trim().isEmpty ||
                    origem.trim().isEmpty ||
                    preco.isEmpty){
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Atenção! Todos os campos são obrigatórios!')
                    ),
                  );
                  return;
                }

                if(double.tryParse(preco) == null){
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Atenção! Informe um preço válido!')
                    ),
                  );
                  return;
                }

                Navigator.pop(context, {
                  'nome' : nome.trim(),
                  'origem' : origem.trim(),
                  'preco' : preco,
                });

              },
              child: const Text('Salvar'),
            ),

          ],
        ),
      ),
    );
  }
}