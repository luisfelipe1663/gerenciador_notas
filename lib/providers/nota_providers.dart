import 'package:flutter/material.dart';
import 'package:gerenciador_de_notas/service/nota_storage_service.dart';
import 'package:gerenciador_de_notas/modules/nota.dart';
//Significa que NotaProviders herda os recursos de ChanceNotifier,inclusive notifyListeners();
class NotasProviders extends ChangeNotifier{

  final NotaStorageService  _storage = NotaStorageService();
  //Lista privada: outras tela não devem modifica-lás diretamente
  List<Nota> _notas = [];
   //indica se a primeira leitura do dispositivo esta em  andamento
  bool _carregando = false;
  //guarda mensagem de erro
  String? _erro;

//Getters permiti consultar o estado sem expor as variaveis
//List.unmodifiable impede alterações externas por add/remove 
  List<Nota> get notas => List.unmodifiable(_notas);
  bool get carregando =>  _carregando;
  String? get erro => _erro;

  Future<void> carregarNotas()async{
    //muda o estado Antes de começar a leitura
    _carregando = true;
    _erro = null;
    //avisa a home para exibir o indicador de carregamento
    notifyListeners();

    try{
      //Esperar o aramazenamento responder, sem travar a UI
      _notas = await _storage.listarNotas();
    }catch(e){
      //informamos uma mensagem para a tela exibir ao usuario
      _erro = 'Não foi possivel carregar as notas';
    }finally{
      //Finnally exevuta tanto quando tiver sucesso tanto em caso de erro
      _carregando = false;

      //avisamos que terminou a leitura e a interface pode atualizar
      notifyListeners();
    }
  } 

//Recebe uma nota pronta e tenta persisti-la (salvar) no dispositivo
  Future<void> adicionarNota(Nota novaNota) async {
//primeiro grava no dispositivo. Se falhar, a lisata visual não sera alterada, evidanto mostrar algo que não foi salvo
    await _storage.adicionarNota(novaNota);
    //após gravar, busca a versão atualizada dos registros
    _notas = await _storage.listarNotas();
    _erro = null;

    //notificamos os widgets que usam context.watch ou Consumer
    notifyListeners();
  }

//UPDADE: Solicita a gravação dos novos dados da nota existente
  Future<void> atualizarNota(Nota notaAtualizada) async{
    await _storage.atualizarNota(notaAtualizada);
    _notas = await _storage.listarNotas(); //busca a lista atualizada
    _erro = null;
    notifyListeners(); //atualiza a home sem recarregar a tela
  }

//DELETE: Solicita ao serviço a remoção da nota escolhida
  Future<void> excluirNota(String id) async{
    await _storage.excluirNota(id);
    _notas = await _storage.listarNotas();
    _erro = null;
    notifyListeners(); //a lista visual deixa de mostrar a nota
  }
}