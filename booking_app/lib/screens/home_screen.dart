import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../app_config.dart';
import 'bnb_detail_screen.dart';
import 'my_bookings_screen.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> _futureBnbs;

  @override
  void initState() {
    super.initState();
    _futureBnbs = _loadBnbs();
  }

  Future<List<dynamic>> _loadBnbs() async {
    final resp = await http.get(Uri.parse('$apiBase/bnbs'));
    if (resp.statusCode != 200) {
      throw Exception('讀取民宿清單失敗：${resp.statusCode}');
    }
    return jsonDecode(resp.body) as List<dynamic>;
  }

  Future<void> _devLoginIfNeeded() async {
    final auth = context.read<AuthProvider>();
    if (auth.token == null) {
      await auth.devOneTap(); // 開發用一鍵登入；失敗也不影響瀏覽清單
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('民宿清單'),
        actions: [
          IconButton(
            tooltip: '我的訂單',
            icon: const Icon(Icons.receipt_long),
            onPressed: () async {
              await _devLoginIfNeeded();
              if (!context.mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureBnbs,
        builder: (context, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(child: Text('讀取失敗：${s.error}'));
          }
          final items = s.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('目前沒有房源'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final m = items[i] as Map<String, dynamic>;
              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BnbDetailScreen(bnb: m),
                    ),
                  );
                },
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: m['image'] != null
                          ? NetworkImage(m['image'])
                          : null,
                      child: m['image'] == null ? const Icon(Icons.home) : null,
                    ),
                    title: Text(m['name'] ?? '民宿'),
                    subtitle: Text('${m['location']}｜\$${m['price']}/晚｜可住${m['capacity']}人'),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
