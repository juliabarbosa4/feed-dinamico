import 'dart:convert';
import 'dart:html' as html;
import '../models/message.dart';

class CacheService {
  static const String _key = 'cached_products';

  Future<List<Message>> loadFromCache() async {
    try {
      final data = html.window.localStorage[_key];
      if (data == null || data.isEmpty) return [];
      final List list = jsonDecode(data);
      return list
          .map((item) => Message(
                id: item['id'],
                title: item['title'],
                preview: item['preview'],
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveToCache(List<Message> messages) async {
    final data = jsonEncode(messages
        .map((m) => {
              'id': m.id,
              'title': m.title,
              'preview': m.preview,
            })
        .toList());
    html.window.localStorage[_key] = data;
  }

  Future<void> clearCache() async {
    html.window.localStorage.remove(_key);
  }
}