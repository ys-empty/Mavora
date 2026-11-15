import 'package:flutter/material.dart';

import 'dart:io';

const Color chatBlue = Color(0xFF0875E8);
const Color chatLightBlue = Color(0xFFDCEEFF);
const Color chatBackground = Color(0xFFF7FAFE);

// Penyimpanan Chat Sementara
class ChatData {
  static final List<Map<String, dynamic>> conversations = [];

  static Map<String, dynamic> bukaAtauBuatChat({
    required String seller,
    required String product,
    required String productId,
    String? sellerPhoto,
  }) {
    final index = conversations.indexWhere(
      (chat) => chat['productId'] == productId,
    );

    if (index != -1) {
      final chat = conversations.removeAt(index);
      conversations.insert(0, chat);
      return chat;
    }

    final chat = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'productId': productId,
      'name': seller,
      'product': product,
      'sellerPhoto': sellerPhoto ?? '',
      'message': 'Mulai percakapan',
      'time': 'Baru',
      'unread': false,
      'messages': <Map<String, dynamic>>[],
    };

    conversations.insert(0, chat);
    return chat;
  }

  static void perbaruiChat(Map<String, dynamic> chat) {
    conversations.remove(chat);
    conversations.insert(0, chat);
  }
}

// HALAMAN DAFTAR CHAT
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> bukaPercakapan(Map<String, dynamic> chat) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatConversationPage(chat: chat)),
    );

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final keyword = searchController.text.toLowerCase();

    final filteredChats = ChatData.conversations.where((chat) {
      return chat['name'].toString().toLowerCase().contains(keyword) ||
          chat['product'].toString().toLowerCase().contains(keyword) ||
          chat['message'].toString().toLowerCase().contains(keyword);
    }).toList();

    return Scaffold(
      backgroundColor: chatBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Pesan',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(18, 5, 18, 18),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama, produk, atau isi pesan...',
                hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: chatBlue),
                filled: true,
                fillColor: chatLightBlue.withOpacity(0.5),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredChats.isEmpty
                ? _buildEmptyState(keyword.isNotEmpty)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredChats.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 20, color: Colors.grey.shade200),
                    itemBuilder: (context, index) {
                      return _buildChatItem(filteredChats[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isSearching) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                color: chatLightBlue.withOpacity(0.65),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: chatBlue,
                size: 57,
              ),
            ),
            const SizedBox(height: 25),
            Text(
              isSearching ? 'PESAN TIDAK DITEMUKAN' : 'BELUM ADA PESAN',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isSearching ? 'Coba gunakan kata kunci pencarian lainnya.' : 'Mulai obrolan dengan penjual untuk bertanya tentang produk yang kamu minati.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatItem(Map<String, dynamic> chat) {
    final messages = chat['messages'] as List;
    final unread = chat['unread'] == true;
    final foto = chat['sellerPhoto'].toString();

    return InkWell(
      onTap: () => bukaPercakapan(chat),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: chatLightBlue,
              backgroundImage: foto.isNotEmpty && File(foto).existsSync()
                  ? FileImage(File(foto))
                  : null,
              child: foto.isEmpty || !File(foto).existsSync()
                  ? const Icon(Icons.store, color: chatBlue, size: 29)
                  : null,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat['name'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    chat['product'].toString(),
                    style: const TextStyle(color: chatBlue, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    messages.isEmpty
                        ? 'Mulai percakapan'
                        : chat['message'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: unread ? Colors.black87 : Colors.grey,
                      fontWeight: unread ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              chat['time'].toString(),
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// Navigasi Chat
class ChatConversationPage extends StatefulWidget {
  final Map<String, dynamic> chat;

  const ChatConversationPage({super.key, required this.chat});

  @override
  State<ChatConversationPage> createState() => _ChatConversationPageState();
}

class _ChatConversationPageState extends State<ChatConversationPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<Map<String, dynamic>> get messages =>
      (widget.chat['messages'] as List).cast<Map<String, dynamic>>();

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void kirimPesan() {
    final isi = messageController.text.trim();

    if (isi.isEmpty) return;

    setState(() {
      messages.add({'text': isi, 'isMe': true, 'time': _waktuSekarang()});

      widget.chat['message'] = isi;
      widget.chat['time'] = _waktuSekarang();
      widget.chat['unread'] = false;

      ChatData.perbaruiChat(widget.chat);
    });

    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _waktuSekarang() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final foto = widget.chat['sellerPhoto'].toString();

    return Scaffold(
      backgroundColor: chatBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: chatBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: chatLightBlue,
              backgroundImage: foto.isNotEmpty && File(foto).existsSync()
                  ? FileImage(File(foto))
                  : null,
              child: foto.isEmpty || !File(foto).existsSync()
                  ? const Icon(Icons.store, color: chatBlue)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat['name'].toString(),
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.chat['product'].toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: chatBlue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            color: chatLightBlue.withOpacity(0.55),
            child: Text(
              'Percakapan mengenai ${widget.chat['product']}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada pesan.\nMulai percakapan sekarang!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, height: 1.6),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message['isMe'] == true;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? chatBlue : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                message['text'].toString(),
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                message['time'].toString(),
                                style: TextStyle(
                                  color: isMe ? Colors.white70 : Colors.grey,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        filled: true,
                        fillColor: chatBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => kirimPesan(),
                    ),
                  ),
                  const SizedBox(width: 9),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: chatBlue,
                    child: IconButton(
                      onPressed: kirimPesan,
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
