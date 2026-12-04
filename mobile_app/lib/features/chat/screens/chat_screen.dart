import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _activeRoomName = 'Ruang Informasi & Koordinasi SMK SAS';
  String? _activeRoomId;

  final List<Map<String, dynamic>> _messages = [
    {
      'id': 'm-1',
      'sender': 'Drs. H. Ahmad Dahlan, M.Pd.',
      'role': 'KEPALA SEKOLAH',
      'content': 'Assalamu’alaikum wr. wb. Bapak/Ibu dewan guru dan seluruh siswa, dimohon memperhatikan jadwal gladi bersih asesmen kompetensi minggu depan.',
      'waktu': '07:30 WIB',
      'isMe': false,
    },
    {
      'id': 'm-2',
      'sender': 'Budi Santoso, S.Kom.',
      'role': 'WAKA KURIKULUM',
      'content': 'Siap Bapak, seluruh server VHD ANBK dan perangkat CBT di laboratorium komputer 1 & 2 telah tersinkronisasi 100%.',
      'waktu': '07:35 WIB',
      'isMe': false,
    },
    {
      'id': 'm-3',
      'sender': 'Saya',
      'role': 'GURU / SISWA',
      'content': 'Terima kasih informasinya Pak, materi pembelajaran dan modul e-Learning telah diakses oleh siswa.',
      'waktu': '07:40 WIB',
      'isMe': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchRoomsAndMessages();
  }

  Future<void> _fetchRoomsAndMessages() async {
    try {
      final client = ref.read(apiClientProvider);
      final resRooms = await client.get('/chat/rooms');
      if (resRooms.data != null && resRooms.data['data'] != null && mounted) {
        final rooms = resRooms.data['data'] as List;
        if (rooms.isNotEmpty) {
          final firstRoom = rooms.first;
          final roomId = firstRoom['id']?.toString();
          if (!mounted) return;
          setState(() {
            _activeRoomId = roomId;
            _activeRoomName = firstRoom['nama']?.toString() ?? _activeRoomName;
          });

          if (roomId != null) {
            final resMsgs = await client.get('/chat/messages', queryParameters: {'roomId': roomId});
            if (resMsgs.data != null && resMsgs.data['data'] != null && mounted) {
              final msgs = resMsgs.data['data'] as List;
              if (msgs.isNotEmpty) {
                final mapped = msgs.map<Map<String, dynamic>>((m) {
                  final senderObj = m['sender'] is Map ? m['sender'] : {};
                  final username = senderObj['username']?.toString() ?? 'Pengguna';
                  final role = senderObj['role']?.toString() ?? 'MEMBER';
                  return {
                    'id': m['id']?.toString() ?? 'm-db',
                    'sender': username,
                    'role': role,
                    'content': m['content']?.toString() ?? '',
                    'waktu': m['createdAt'] != null
                        ? DateTime.tryParse(m['createdAt'].toString())?.toLocal().toString().substring(11, 16) ?? 'Terkirim'
                        : 'Terkirim',
                    'isMe': false,
                  };
                }).toList();

                if (!mounted) return;
                setState(() {
                  _messages.clear();
                  _messages.addAll(mapped);
                });
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetch chat messages: $e');
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final roomId = _activeRoomId;
    if (roomId != null) {
      try {
        final client = ref.read(apiClientProvider);
        client.post('/chat/messages', data: {
          'roomId': roomId,
          'content': text,
        });
      } catch (e) {
        debugPrint('Error send chat message: $e');
      }
    }

    setState(() {
      _messages.add({
        'id': 'm-${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'Saya',
        'role': 'PENGGUNA AKTIF',
        'content': text,
        'waktu': 'Baru saja',
        'isMe': true,
      });
      _msgController.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _activeRoomName,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const Text(
              '48 Anggota Terhubung • Forum Internal Resmi',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Banner Keamanan Chat Internal
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Colors.amber.shade50,
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 16, color: Colors.amber.shade900),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pesan internal terlindungi enkripsi dan terpantau etika kedisiplinan sekolah.',
                    style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
                  ),
                ),
              ],
            ),
          ),

          // Message List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] == true;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primaryNavy : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (!isMe) ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                msg['sender'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primaryNavy),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.brandBlue.withAlpha(20),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  msg['role'],
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.brandBlue),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          msg['content'],
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: isMe ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg['waktu'],
                          style: TextStyle(
                            fontSize: 10,
                            color: isMe ? Colors.white60 : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Message Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan koordinasi...',
                        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primaryNavy,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _sendMessage,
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
