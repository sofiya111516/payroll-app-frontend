import 'package:flutter/material.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage>
    with SingleTickerProviderStateMixin {

  List<Map<String, String>> leaves = [
    {"name": "Rahul", "reason": "Medical"},
    {"name": "Amit", "reason": "Personal"},
  ];

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _controller.forward();
  }

  void approve(int index) {
    setState(() {
      leaves.removeAt(index);
    });
  }

  void reject(int index) {
    setState(() {
      leaves.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Scaffold(
      backgroundColor: const Color(0xffeef2f7),

      appBar: AppBar(
        title: const Text("Leave Applications"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Center(
        child: Container(
          width: isMobile ? double.infinity : 700, // 🔥 WIDTH CONTROL
          padding: const EdgeInsets.all(16),

          child: ListView.builder(
            itemCount: leaves.length,
            itemBuilder: (context, index) {

              final animation = Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                  parent: _controller,
                  curve: Interval(0.1 * index, 1,
                      curve: Curves.easeOut)));

              return SlideTransition(
                position: animation,
                child: FadeTransition(
                  opacity: _controller,
                  child: buildCard(leaves[index], index, isMobile),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// 🔥 UPDATED CARD (COMPACT + RESPONSIVE)
  Widget buildCard(Map leave, int index, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(14), // 🔥 SMALLER
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff36d1dc), Color(0xff5b86e5)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
          )
        ],
      ),

      child: Row(
        children: [

          /// 👤 SMALL AVATAR
          CircleAvatar(
            radius: isMobile ? 22 : 25,
            backgroundColor: Colors.white,
            child: Text(
              leave["name"]![0],
              style: const TextStyle(
                  fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(width: 12),

          /// 📝 TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leave["name"]!,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  leave["reason"]!,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          /// ✅ ❌ BUTTONS SMALL
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.check_circle,
                    color: Colors.greenAccent),
                onPressed: () => approve(index),
              ),
              IconButton(
                icon: const Icon(Icons.cancel,
                    color: Colors.redAccent),
                onPressed: () => reject(index),
              ),
            ],
          )
        ],
      ),
    );
  }
}