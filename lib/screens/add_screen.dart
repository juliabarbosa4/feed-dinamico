import 'package:flutter/material.dart';

class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Mensagem'),
        backgroundColor: Colors.deepPurple[100],
      ),
      body: const Center(
        child: Text('Formulário de nova mensagem em breve!'),
      ),
    );
  }
}