import 'package:flutter/material.dart';
import '../services/call_blocker_service.dart';

class AllowlistScreen extends StatefulWidget {
  const AllowlistScreen({super.key});

  @override
  State<AllowlistScreen> createState() => _AllowlistScreenState();
}

class _AllowlistScreenState extends State<AllowlistScreen> {
  final _service = CallBlockerService.instance;
  final _controller = TextEditingController();

  void _addNumber() {
    final number = _controller.text.trim();
    if (number.isEmpty) return;
    _service.addToAllowlist(number);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final allowlist = _service.settings.allowlist.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Allowlist')),
      backgroundColor: const Color(0xFFF5F5F0),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Trusted numbers', style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 4),
                const Text('Numbers on this list will never be blocked.', style: TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: '+91 XXXXX XXXXX',
                          filled: true,
                          fillColor: const Color(0xFFF5F5F0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        onSubmitted: (_) => _addNumber(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _addNumber,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF185FA5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: allowlist.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline, size: 56, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No trusted numbers yet', style: TextStyle(fontSize: 16, color: Colors.grey)),
                        SizedBox(height: 4),
                        Text('Add numbers you never want blocked', style: TextStyle(fontSize: 13, color: Colors.grey)),
                      ],
                    ),
                  )
                : Container(
                    color: Colors.white,
                    child: ListView.separated(
                      itemCount: allowlist.length,
                      separatorBuilder: (_, __) => const Divider(height: 0, indent: 16),
                      itemBuilder: (ctx, i) {
                        final number = allowlist[i];
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFEAF3DE),
                            child: Icon(Icons.check, color: Color(0xFF3B6D11), size: 20),
                          ),
                          title: Text(number, style: const TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: const Text('Always allowed', style: TextStyle(fontSize: 12)),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                            onPressed: () {
                              _service.removeFromAllowlist(number);
                              setState(() {});
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
