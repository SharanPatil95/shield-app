import 'package:flutter/material.dart';
import '../services/call_blocker_service.dart';
import '../models/blocked_call.dart';
import '../widgets/call_tile.dart';

class BlockedScreen extends StatefulWidget {
  const BlockedScreen({super.key});

  @override
  State<BlockedScreen> createState() => _BlockedScreenState();
}

class _BlockedScreenState extends State<BlockedScreen> {
  final _service = CallBlockerService.instance;
  CallType? _filter;

  @override
  Widget build(BuildContext context) {
    final all = _service.blockedCalls;
    final filtered = _filter == null ? all : all.where((c) => c.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blocked calls'),
        actions: [
          if (all.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(context: context, builder: (ctx) => AlertDialog(
                  title: const Text('Clear all?'),
                  content: const Text('This will delete all blocked call history.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () {
                      _service.clearBlockedCalls();
                      setState(() {});
                      Navigator.pop(ctx);
                    }, child: const Text('Clear', style: TextStyle(color: Colors.red))),
                  ],
                ));
              },
              child: const Text('Clear all'),
            ),
        ],
      ),
      backgroundColor: const Color(0xFFF5F5F0),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('All', null),
                  const SizedBox(width: 8),
                  _filterChip('Scam', CallType.scam),
                  const SizedBox(width: 8),
                  _filterChip('Promo', CallType.promo),
                  const SizedBox(width: 8),
                  _filterChip('Robocall', CallType.robocall),
                  const SizedBox(width: 8),
                  _filterChip('Unknown', CallType.unknown),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.block, size: 56, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No blocked calls', style: TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(),
                    itemBuilder: (context, index) {
                      final call = filtered[index];
                      return Dismissible(
                        key: Key(call.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          _service.deleteBlockedCall(call.id);
                          setState(() {});
                        },
                        child: CallTile(call: call, showActions: true),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, CallType? type) {
    final selected = _filter == type;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = type),
      selectedColor: const Color(0xFFE6F1FB),
      checkmarkColor: const Color(0xFF185FA5),
      labelStyle: TextStyle(
        color: selected ? const Color(0xFF185FA5) : const Color(0xFF1A1A1A),
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
