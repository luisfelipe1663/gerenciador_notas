import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gerenciador_de_notas/providers/nota_providers.dart';
import 'package:gerenciador_de_notas/screen/nota_form_screen.dart';
import 'package:gerenciador_de_notas/service/nota_storage_service.dart';
import 'package:gerenciador_de_notas/modules/nota.dart';
import 'package:provider/provider.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();
    //read acessa o provider SEM observar as mudanças
    //aqui so quer iniciar o carregamento uma vez[
    //O Future é iniciad:interfaxe observa o resultado
   context.read<NotasProviders>().carregarNotas();
  }
  
void _abrirCadastro() async{
   Navigator.push<bool>(context,
  MaterialPageRoute(
    //cria a tela que sera exibida
    builder: (context) => const NotaFormScreen()
  )
  );
}


void _abrirFormulario({Nota? nota})async {
  Navigator.push(context,
  MaterialPageRoute(builder: (context) => NotaFormScreen(nota: nota)
  )
  );
}

Future<void> _confirmarExclusao(Nota nota) async{
  final bool? confirmou = await showDialog(
    context: context,
     builder: (context) => AlertDialog(
      title: const Text('Excluir nota?'),
      content: Text('Deseja excluir "${nota.titulo}"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context,false),
         child: const Text('Cancelar')
         ),

         TextButton(onPressed: () => Navigator.pop(context, true),
          child: const Text('Excluit'),
          ),
      ],
     )
     );

     if(!mounted || confirmou != true) return;

     final provider = context.read<NotasProviders>();

     try{
      await provider.excluirNota(nota.id);
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nota eccluidaa')),
      );
     }catch(e){
    if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao excluir nota')),
      );
     }
}
  @override

 
  Widget build(BuildContext context) { 
    
    //watch observa as alterações e recontroi essa biuld quando o provider chamar notifyListener();
    final estado = context.watch<NotasProviders>();
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Notas')),
      //A condição escolheo conteudo mostrado na home
      body:estado.carregando
      ?const Center(
        child: CircularProgressIndicator(),
      )
      :estado.erro != null
      ?Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(estado.erro!),
            TextButton(onPressed: (){
              context.read<NotasProviders>().carregarNotas();
            }, child: const Text('Tentar Novamente')
            )
          ],
        ),
      )
      :estado.notas.isEmpty
      //sem registro, mostramos uma mensagem
      ?const Center(child: Text('Nenhuma nota cadastrada.'))
      //ListView.builder crua um item
      : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: estado.notas.length,
        itemBuilder:(context,index){
          final nota = estado.notas[index];
          return Card(
            child: ListTile(
              title: Text(nota.titulo),
              subtitle: Text(nota.conteudo),
              leading: const Icon(Icons.description_outlined),

              trailing: Row(
                 mainAxisSize:MainAxisSize.min,
                 children: [
                  
                 IconButton(
                  tooltip: 'Editar nota',
                  onPressed: (){
                    _abrirFormulario(nota:nota);
                 },
                  icon: const Icon(Icons.edit_outlined)
                  ),

                  IconButton(
                  tooltip: 'Excluir nota',
                  onPressed: (){
                    _confirmarExclusao(nota);
                 },
                  icon: const Icon(Icons.delete_outlined)
                  )
                ],
                ),
            ),
          );
        }
    ),

    floatingActionButton: FloatingActionButton(
      onPressed: _abrirFormulario,
     tooltip: 'Cadastrar Nota',
    child: const Icon(Icons.add),
    ),
    );
    
  }
}
