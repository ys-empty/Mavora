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
    String? productImage,
    String? productPrice,
    String? productRegion,
    String? productCondition,
  }) {
    final index = conversations.indexWhere(
      (chat) => chat['productId'] == productId,
    );

    if (index != -1) {
      final chat = conversations.removeAt(index);
      chat['name'] = seller;
      chat['product'] = product;
      chat['sellerPhoto'] = sellerPhoto ?? chat['sellerPhoto'] ?? '';
      chat['productImage'] = productImage ?? chat['productImage'] ?? '';
      chat['productPrice'] = productPrice ?? chat['productPrice'] ?? '';
      chat['productRegion'] = productRegion ?? chat['productRegion'] ?? '';
      chat['productCondition'] =
          productCondition ?? chat['productCondition'] ?? '';
      conversations.insert(0, chat);
      return chat;
    }

    final chat = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'productId': productId,
      'name': seller,
      'product': product,
      'sellerPhoto': sellerPhoto ?? '',
      'productImage': productImage ?? '',
      'productPrice': productPrice ?? '',
      'productRegion': productRegion ?? '',
      'productCondition': productCondition ?? '',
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
  final TextEditingController chatSearchController = TextEditingController();
  final List<GlobalKey> messageKeys = [];
  bool isSearching = false;
  List<int> searchMatches = [];
  int activeMatchIndex = 0;

  @override
  void initState() {
    super.initState();
    // Pesan pembuka disiapkan seperti referensi; pengguna tetap bisa mengubahnya.
    if (messages.isEmpty) {
      messageController.text = 'Apakah produk ini masih tersedia?';
    }
  }

  List<Map<String, dynamic>> get messages =>
      (widget.chat['messages'] as List).cast<Map<String, dynamic>>();

  @override
  void dispose() {
    messageController.dispose();
    chatSearchController.dispose();
    scrollController.dispose();
    super.dispose();
  }


  void bukaPencarian() {
    setState(() {
      isSearching = true;
      chatSearchController.clear();
      searchMatches = [];
      activeMatchIndex = 0;
    });
  }

  void tutupPencarian() {
    setState(() {
      isSearching = false;
      chatSearchController.clear();
      searchMatches = [];
      activeMatchIndex = 0;
    });
  }

  void cariPesan(String keyword) {
    final q = keyword.trim().toLowerCase();
    setState(() {
      searchMatches = q.isEmpty
          ? []
          : List<int>.generate(messages.length, (i) => i)
              .where((i) =>
                  messages[i]['text'].toString().toLowerCase().contains(q))
              .toList();
      activeMatchIndex = 0;
    });
    if (searchMatches.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && searchMatches.isNotEmpty) {
          _lompatKeHasil(searchMatches.first);
        }
      });
    }
  }

  void _lompatKeHasil(int messageIndex) {
    if (messageIndex < 0 || messageIndex >= messageKeys.length) return;
    final keyContext = messageKeys[messageIndex].currentContext;
    if (keyContext == null) return;
    Scrollable.ensureVisible(
      keyContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.35,
    );
  }

  void hasilSebelumnya() {
    if (searchMatches.isEmpty) return;
    setState(() {
      activeMatchIndex = (activeMatchIndex - 1 + searchMatches.length) %
          searchMatches.length;
    });
    _lompatKeHasil(searchMatches[activeMatchIndex]);
  }

  void hasilBerikutnya() {
    if (searchMatches.isEmpty) return;
    setState(() {
      activeMatchIndex = (activeMatchIndex + 1) % searchMatches.length;
    });
    _lompatKeHasil(searchMatches[activeMatchIndex]);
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

  Widget _buildWelcomePanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: chatBlue.withOpacity(0.12)),
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              size: 55,
              color: chatBlue,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Mulai Percakapan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          const Text(
            'Kirim pesan pertama untuk memulai\npercakapan dengan penjual.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE7DCCB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1E9DF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.info_outline, color: Color(0xFF76513E)),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Batasan Chat MAVORA',
                        style: TextStyle(
                          color: Color(0xFF76513E),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Mohon maaf, saat ini chat MAVORA hanya mendukung komunikasi berbasis teks. Pengiriman foto, video, pesan suara, telepon, dan fitur panggilan belum tersedia.',
                  style: TextStyle(color: Colors.black54, fontSize: 11, height: 1.5),
                ),
                const SizedBox(height: 12),
                _buildSafetyTip(
                  Icons.storefront_outlined,
                  'Pastikan informasi, harga, dan kondisi barang sudah sesuai dengan Detail Produk.',
                ),
                const SizedBox(height: 8),
                _buildSafetyTip(
                  Icons.chat_bubble_outline,
                  'Untuk mengirim foto, video, atau melakukan panggilan, lanjutkan melalui WhatsApp.',
                ),
                const SizedBox(height: 8),
                _buildSafetyTip(
                  Icons.shield_outlined,
                  'Periksa kembali nomor tujuan. Jangan pernah memberikan OTP, PIN, password, atau kode keamanan.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTip(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF76513E)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 10.5, height: 1.4, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard() {
    final imagePath = (widget.chat['productImage'] ?? '').toString();
    final hasImage = imagePath.isNotEmpty && File(imagePath).existsSync();
    final productName = (widget.chat['product'] ?? 'Produk').toString();
    final productPrice = (widget.chat['productPrice'] ?? '').toString();
    final productCondition =
        (widget.chat['productCondition'] ?? '').toString();
    final productRegion = (widget.chat['productRegion'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 58,
              height: 58,
              child: hasImage
                  ? Image.file(File(imagePath), fit: BoxFit.cover)
                  : Container(
                      color: chatLightBlue,
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: chatBlue,
                        size: 28,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TANYA PRODUK',
                  style: TextStyle(
                    color: chatBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (productPrice.isNotEmpty)
                  Text(
                    productPrice,
                    style: const TextStyle(
                      color: Color(0xFFC94E24),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (productCondition.isNotEmpty || productRegion.isNotEmpty)
                  Text(
                    [productCondition, productRegion]
                        .where((value) => value.isNotEmpty)
                        .join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final foto = widget.chat['sellerPhoto'].toString();

    return Scaffold(
      backgroundColor: chatBackground,
      appBar: AppBar(
        backgroundColor: chatBlue,
        foregroundColor: Colors.white,
        surfaceTintColor: chatBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: isSearching
            ? TextField(
                controller: chatSearchController,
                autofocus: true,
                onChanged: cariPesan,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'Cari di percakapan...',
                  hintStyle: const TextStyle(color: Colors.white70, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                ),
              )
            : Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: Colors.white,
                    backgroundImage: foto.isNotEmpty && File(foto).existsSync()
                        ? FileImage(File(foto))
                        : null,
                    child: foto.isEmpty || !File(foto).existsSync()
                        ? const Icon(Icons.store, color: chatBlue, size: 21)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.chat['name'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.chat['product'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          if (isSearching) ...[
            if (chatSearchController.text.isNotEmpty)
              IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
                onPressed: () {
                  chatSearchController.clear();
                  cariPesan('');
                },
              ),
            IconButton(
              tooltip: 'Tutup pencarian',
              icon: const Icon(Icons.check),
              onPressed: tutupPencarian,
            ),
          ] else
            IconButton(
              tooltip: 'Cari di percakapan',
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: bukaPencarian,
            ),
        ],
      ),
      body: Column(
        children: [
          if (isSearching && chatSearchController.text.trim().isNotEmpty)
            Container(
              width: double.infinity,
              color: chatLightBlue,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      searchMatches.isEmpty
                          ? 'Pesan tidak ditemukan'
                          : '${activeMatchIndex + 1} dari ${searchMatches.length} hasil',
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Hasil sebelumnya',
                    onPressed: searchMatches.isEmpty ? null : hasilSebelumnya,
                    icon: const Icon(Icons.keyboard_arrow_up),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Hasil berikutnya',
                    onPressed: searchMatches.isEmpty ? null : hasilBerikutnya,
                    icon: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),
          Expanded(
            child: messages.isEmpty
                ? _buildWelcomePanel()
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      while (messageKeys.length < messages.length) {
                        messageKeys.add(GlobalKey());
                      }
                      final message = messages[index];
                      final isMe = message['isMe'] == true;
                      final isMatch = searchMatches.contains(index);
                      final isActiveMatch = searchMatches.isNotEmpty &&
                          searchMatches[activeMatchIndex] == index;

                      return Container(
                        key: messageKeys[index],
                        child: Align(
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
                            color: isActiveMatch
                                ? const Color(0xFFFFE59A)
                                : (isMatch
                                    ? const Color(0xFFFFF3CD)
                                    : (isMe ? chatBlue : Colors.white)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                message['text'].toString(),
                                style: TextStyle(
                                  color: (isMatch) ? Colors.black87 : (isMe ? Colors.white : Colors.black87),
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
                      ),
                      );
                    },
                  ),
          ),
          if (messages.isEmpty) _buildProductCard(),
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
