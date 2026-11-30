import 'package:flutter/material.dart';
import 'package:gerenciador_de_notas/screen/nota_form_screen.dart';
import 'package:gerenciador_de_notas/service/nota_storage_service.dart';
import 'package:gerenciador_de_notas/modules/nota.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  //Intancia do serviço : a tela não acessa o pacote diretamente
  final NotaStorageService _storage = NotaStorageService();

//inicia uma lista vazia de notas
List<Nota> _notas = [];

//Indica que os dados ainda estão sendo carregados
bool _carregando = true;
  @override
  void initState() {
    super.initState();
    _carregarNotas(); //Inicia a leitura do nosso armazenamento
  }

Future<void> _carregarNotas() async{
  final notasSalvas = await _storage.listarNota();
  if(!mounted) return;

  setState(() {
    _notas = notasSalvas;
    _carregando = false;
  });
}

Future<void> _abrirCadastro() async{
  final bool? cadastrou = await Navigator.push<bool>(context,
  MaterialPageRoute(
    //cria a tela que sera exibida
    builder: (context) => const NotaFormScreen()
  )
  );
  if(!mounted) return;//verificando se existe a tela na arvore
  if(cadastrou == true){
    await _carregarNotas();// atualiza a nossa lista apos salvar
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Notas')),
      body:_carregando
      ?const Center(
        child: CircularProgressIndicator(),
      )
      :_notas.isEmpty
      ?const Center(child: Text('Nenhuma nota cadastrada.'))
      : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _notas.length,
        itemBuilder:(context,index){
          final nota = _notas[index];
          return Card(
            child: ListTile(
              title: Text(nota.titulo),
              subtitle: Text(nota.conteudo),
              leading: const Icon(Icons.description_outlined),
            ),
          );
        }
    ),

    floatingActionButton: FloatingActionButton(onPressed: _abrirCadastro,
    tooltip: 'Cadastrar Nota',
    child: const Icon(Icons.add),
    ),
    );
    
  }
}
