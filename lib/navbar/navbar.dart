import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bai_thi/pages/home.dart';
import 'package:bai_thi/pages/category.dart';
import 'package:bai_thi/pages/cart.dart';
import 'package:bai_thi/pages/profile.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;
  bool _isChatOpen = false;
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<Map<String, String>> _messages = [
    {"sender": "AI", "text": "Xin chào! Tôi là trợ lý Reptile AI. Tôi có thể giúp gì cho bạn?"},
  ];
  bool _isTyping = false;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // HÀM GỬI TIN NHẮN ĐÃ ĐƯỢC CẬP NHẬT THEO CURL CỦA BẠN
  Future<void> _sendChatToGemini(String message) async {
    const apiKey = "AIzaSyA3EAJc80-eTh0kAJQiJOQvhZH2gTHUAmI"; 
    
    const url = "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent";

    if (!mounted) return;
    setState(() {
      _messages.add({"sender": "Bạn", "text": message});
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey, 
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": "Bạn là trợ lý cửa hàng Reptile Exotic. Trả lời ngắn gọn: $message"
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final String reply = data['candidates'][0]['content']['parts'][0]['text'];
          setState(() => _messages.add({"sender": "AI", "text": reply.trim()}));
        }
      } else {
        print("Lỗi API: ${response.body}");
        setState(() => _messages.add({
          "sender": "AI", 
          "text": "Lỗi ${response.statusCode}. (Gợi ý: Nếu lỗi 404, hãy đổi model sang gemini-1.5-flash)"
        }));
      }
    } catch (e) {
      setState(() => _messages.add({"sender": "AI", "text": "Lỗi kết nối: $e"}));
    } finally {
      if (mounted) {
        setState(() => _isTyping = false);
        _scrollToBottom();
      }
    }
  }

  void _handleSend() {
    final text = _chatController.text.trim();
    if (text.isNotEmpty) {
      _sendChatToGemini(text);
      _chatController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(),
      CategoryPage(),
      CartPage(),
      ProfilePage(),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF4FACFE),
        elevation: 0,
        centerTitle: true,
        title: const Text("REPTILE EXOTIC", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          IndexedStack(index: _selectedIndex, children: pages),
          if (_isChatOpen)
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                setState(() => _isChatOpen = false);
              },
              child: Container(color: Colors.black54),
            ),
          if (_isChatOpen)
            Align(
              alignment: Alignment.center,
              child: _buildChatBox(),
            ),
        ],
      ),
      floatingActionButton: _isChatOpen ? null : FloatingActionButton(
        backgroundColor: const Color(0xFF4FACFE),
        child: const Icon(Icons.auto_awesome, color: Colors.white),
        onPressed: () => setState(() => _isChatOpen = true),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF4FACFE),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Category'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildChatBox() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)]),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.smart_toy, color: Colors.white),
                const SizedBox(width: 10),
                const Text("Hỗ trợ AI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => setState(() => _isChatOpen = false),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final isMe = _messages[i]['sender'] == "Bạn";
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFF4FACFE).withOpacity(0.1) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: isMe ? Border.all(color: const Color(0xFF4FACFE)) : null,
                    ),
                    child: Text(
                      "${_messages[i]['sender']}: ${_messages[i]['text']}",
                      style: TextStyle(color: isMe ? const Color(0xFF007AFF) : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isTyping) const LinearProgressIndicator(minHeight: 2),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: InputDecoration(
                      hintText: "Nhập câu hỏi...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    ),
                    onSubmitted: (val) => _handleSend(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF4FACFE)),
                  onPressed: _handleSend,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}