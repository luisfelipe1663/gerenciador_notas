
import 'package:flutter/material.dart';
import 'package:gerenciador_de_notas/providers/nota_providers.dart';
import 'package:gerenciador_de_notas/screen/splash_screen.dart';
import 'package:provider/provider.dart';
// import 'package:gerenciador_de_notas/screen/nota_form_screen.dart';

//Main é o ponto de entrada do app
void main (){
  //runApp coloca o primeiro widget na tela
  runApp(
    //create cria UMA instancia de NotasProvider para o app
    //quando não for mais necessaria, o provider a descarta
    ChangeNotifierProvider(
      create:(context) => NotasProviders(),
      //child recebe a arvore que poderá acessar esse estado 
    child:const GerenciadorNotasApp()
    ),
  );
}

class GerenciadorNotasApp extends StatelessWidget{
  const GerenciadorNotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciador de Notas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo
        ),
        useMaterial3: true
      ),
      home:const SplashScreen()
        //  home:const NotaFormScreen()

    );
  }
}

