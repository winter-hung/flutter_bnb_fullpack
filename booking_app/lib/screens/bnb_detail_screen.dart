import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../app_config.dart';
import '../providers/auth_provider.dart';
import '../utils/date_utils.dart';

class BnbDetailScreen extends StatefulWidget {
  final Map<String, dynamic> bnb; // 上一頁傳入的民宿資料
  const BnbDetailScreen({Key? key, required this.bnb}) : super(key: key);

  @override
  State<BnbDetailScreen> createState() => _BnbDetailScreenState();
}

class _BnbDetailScreenState extends State<BnbDetailScreen> {
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 2;
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  /// 在 [start .. lastDate] 間找到第一個「未禁用」的日期；若整段不可選，回 null
  DateTime? _firstEnabled(DateTime start, Set<DateTime> disabled, DateTime lastDate) {
    DateTime d = DateTime(start.year, start.month, start.day);
    final end = DateTime(lastDate.year, lastDate.month, lastDate.day);
    while (!d.isAfter(end)) {
      final key = DateTime(d.year, d.month, d.day);
      if (!disabled.contains(key)) return key;
      d = d.add(const Duration(days: 1));
    }
    return null;
  }

  Future<void> _pickCheckIn() async {
    final last = DateTime.now().add(const Duration(days: 365));
    final disabled = await fetchDisabledDates(
      bnbId: widget.bnb['id'] as int,
      apiBase: apiBase,
    );

    final init = _firstEnabled(DateTime.now(), disabled, last);
    if (init == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('這間民宿未來一年都滿房，無可選日期')),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: init, // ✅ 確保是可選日
      firstDate: DateTime.now(),
      lastDate: last,
      selectableDayPredicate: (day) {
        final key = DateTime(day.year, day.month, day.day);
        return !disabled.contains(key);
      },
    );

    if (picked != null) {
      setState(() => _checkIn = DateTime(picked.year, picked.month, picked.day));
      if (_checkOut != null && !_checkOut!.isAfter(_checkIn!)) {
        setState(() => _checkOut = null);
      }
    }
  }

  Future<void> _pickCheckOut() async {
    if (_checkIn == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請先選擇入住日期')),
      );
      return;
    }

    final first = _checkIn!.add(const Duration(days: 1)); // 退房必須晚於入住
    final last = DateTime.now().add(const Duration(days: 365));
    final disabled = await fetchDisabledDates(
      bnbId: widget.bnb['id'] as int,
      apiBase: apiBase,
    );

    final init = _firstEnabled(first, disabled, last);
    if (init == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('沒有可選的退房日期，請換入住日')),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: init, // ✅ 確保是可選日
      firstDate: first,
      lastDate: last,
      selectableDayPredicate: (day) {
        final key = DateTime(day.year, day.month, day.day);
        return !disabled.contains(key);
      },
    );

    if (picked != null) {
      setState(() => _checkOut = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _submit() async {
    if (_checkIn == null || _checkOut == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請先選擇入住與退房日期')),
      );
      return;
    }
    setState(() => _submitting = true);

    try {
      // 確保已登入（開發便捷：一鍵登入）
      final auth = context.read<AuthProvider>();
      if (auth.token == null) {
        await auth.devOneTap();
      }

      final body = {
        'bnb_id': widget.bnb['id'],
        'check_in_date': DateFormat('yyyy-MM-dd').format(_checkIn!),
        'check_out_date': DateFormat('yyyy-MM-dd').format(_checkOut!),
        'guests_count': _guests,
        'special_requests': _noteCtrl.text.trim(),
      };

      final resp = await http.post(
        Uri.parse('$apiBase/bookings'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (!mounted) return;

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('預訂成功')),
        );
        _noteCtrl.clear();
      } else if (resp.statusCode == 409) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('日期已被預訂，請改選其他日期')),
        );
      } else if (resp.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('請先登入再預訂')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('預訂失敗 (${resp.statusCode})')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('預訂失敗：$e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bnb;
    return Scaffold(
      appBar: AppBar(title: Text(b['name'] ?? '民宿')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${b['location']}｜\$${b['price']}/晚｜可住${b['capacity']}人'),
            const SizedBox(height: 16),

            // 入住／退房日期
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickCheckIn,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '入住日期',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(_checkIn == null
                          ? '請選擇'
                          : DateFormat('yyyy-MM-dd').format(_checkIn!)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickCheckOut,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '退房日期',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(_checkOut == null
                          ? '請選擇'
                          : DateFormat('yyyy-MM-dd').format(_checkOut!)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 人數
            Row(
              children: [
                const Text('入住人數：'),
                IconButton(
                  onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_guests'),
                IconButton(
                  onPressed: () => setState(() => _guests++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 備註
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: '特殊需求 / 備註',
                hintText: '例如：高樓層、安靜房、加嬰兒床…',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // 送出
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: const Icon(Icons.check),
                label: Text(_submitting ? '送出中…' : '確認預訂'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
