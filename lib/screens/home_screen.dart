import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/message.dart';
import '../services/cache_service.dart';
import '../widgets/feed_item.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {
  List<Message> _messages = [];
  bool _isLoading = false;
  final CacheService _cache = CacheService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print('Bem-vindo de volta! Verificando atualizações...');
      _loadData();
    }
  }

  Future<void> _loadData() async {
  final cached = await _cache.loadFromCache();
  if (cached.isNotEmpty) {
    setState(() => _messages = cached);
  } else {
    setState(() => _isLoading = true);
  }

  try {
    final response = await http.get(
      Uri.parse('https://dummyjson.com/products'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List products = data['products'];
      final apiMessages = products
          .map((p) => Message(
                id: p['id'].toString(),
                title: p['title'],
                preview: 'R\$ ${p['price']}',
              ))
          .toList();

      // Mantém itens adicionados pelo usuário (IDs que não vieram da API)
      final apiIds = apiMessages.map((m) => m.id).toSet();
      final userAdded = cached.where((m) => !apiIds.contains(m.id)).toList();

      final merged = [...userAdded, ...apiMessages];
      await _cache.saveToCache(merged);
      setState(() => _messages = merged);
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você está vendo dados offline')),
      );
    }
  } finally {
    setState(() => _isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Feed'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading && _messages.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return FeedItem(
                  title: message.title,
                  subtitle: message.preview,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DetailScreen(),
                      settings: RouteSettings(arguments: message),
                    ),
                  ),
                );
              },
            ),
     floatingActionButton: FloatingActionButton(
  onPressed: () async {
    final result = await Navigator.pushNamed(context, '/add');
    if (result == true) {
      _loadData();
    }
  },
  child: const Icon(Icons.add),
),
    );
  }
}