import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/bnb_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({Key? key}) : super(key: key);

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  late Future<List<dynamic>> _futureBookings;
  bool _authReady = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _ensureAuthThenLoad();
  }

  Future<void> _ensureAuthThenLoad() async {
    setState(() {
      _authReady = false;
      _errorText = null;
    });

    final auth = context.read<AuthProvider>();
    if (auth.token == null) {
      final ok = await auth.devOneTap();
      if (!ok) {
        setState(() {
          _authReady = false;
          _errorText = '尚未登入（dev_one_tap 失敗）';
        });
        return;
      }
    }

    setState(() {
      _authReady = true;
      _futureBookings = context.read<BnbService>().getBookings();
    });
  }

  Future<void> _reload() async {
    setState(() {
      _futureBookings = context.read<BnbService>().getBookings();
    });
  }

  Future<void> _cancelBooking(int id) async {
    final ok = await context.read<BnbService>().cancelBooking(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? '訂單已取消' : '取消失敗')),
    );
    if (ok) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的訂單')),
      body: !_authReady
          ? _buildAuthPlaceholder()
          : FutureBuilder<List<dynamic>>(
              future: _futureBookings,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: SingleChildScrollView(
                      child: Text('讀取失敗：${snapshot.error}'),
                    ),
                  );
                }
                final list = snapshot.data ?? [];
                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('目前沒有訂單'),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _reload,
                          child: const Text('重新整理'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final m = list[i] as Map<String, dynamic>;
                      final bnbId = m['bnb_id'];
                      final ci = DateTime.parse(m['check_in_date']);
                      final co = DateTime.parse(m['check_out_date']);
                      final status = (m['status'] ?? '').toString();
                      final note = (m['special_requests'] ?? '').toString();

                      DateTime? createdAtLocal;
                      final raw = m['created_at']; // e.g. 2025-10-06T08:06:00Z
                      if (raw != null) createdAtLocal = DateTime.parse(raw).toLocal();

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface.withOpacity(.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('民宿 ID: $bnbId'),
                                  Text('入住: ${DateFormat('yyyy-MM-dd').format(ci)}'),
                                  Text('退房: ${DateFormat('yyyy-MM-dd').format(co)}'),
                                  if (note.isNotEmpty) Text('備註: $note'),
                                  Text('狀態: $status'),
                                  if (createdAtLocal != null)
                                    Text('下訂時間: ${DateFormat('yyyy-MM-dd HH:mm').format(createdAtLocal)}'),
                                ],
                              ),
                            ),
                            if (status == 'active')
                              IconButton(
                                icon: const Icon(Icons.cancel, color: Colors.redAccent),
                                onPressed: () => _cancelBooking(m['id'] as int),
                                tooltip: '取消訂單',
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _buildAuthPlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_errorText != null) ...[
            Text(_errorText!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: _ensureAuthThenLoad,
            icon: const Icon(Icons.bolt),
            label: const Text('一鍵登入（開發）並載入訂單'),
          ),
        ],
      ),
    );
  }
}
