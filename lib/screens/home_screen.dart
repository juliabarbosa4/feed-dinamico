import 'package:flutter/material.dart';
import '../widgets/feed_item.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Feed'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          return FeedItem(
            title: 'Usuário ${index + 1}',
            subtitle: 'Prévia da mensagem ${index + 1}...',
          );
        },
      ),
    );
  }
}