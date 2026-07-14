import 'package:flutter/material.dart';

class ChatTeknisiView extends StatelessWidget {
  const ChatTeknisiView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const SizedBox(width: 8),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blueGrey,
              child: Icon(Icons.engineering, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Teknisi Boicell',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  'Online',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      /// ================= BODY =================
      body: SafeArea(
        child: Column(
          children: [
            /// ================= CHAT LIST (DUMMY) =================
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  _ChatBubble(
                    isMe: false,
                    message:
                        'Halo 👋\nAda yang bisa kami bantu terkait perangkat Anda?',
                    time: '09:12',
                  ),
                  _ChatBubble(
                    isMe: true,
                    message:
                        'Halo kak, layar HP saya tiba-tiba tidak responsif.',
                    time: '09:13',
                  ),
                  _ChatBubble(
                    isMe: false,
                    message:
                        'Baik kak 👍\nBoleh diinformasikan tipe HP dan sejak kapan terjadi?',
                    time: '09:14',
                  ),
                  _ChatBubble(
                    isMe: true,
                    message:
                        'Samsung A52, sejak pagi tadi setelah jatuh.',
                    time: '09:15',
                  ),
                ],
              ),
            ),

            /// ================= INPUT MELAYANG =================
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.35 : 0.12,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Tulis pesan ke teknisi...',
                          border: InputBorder.none,
                        ),
                        enabled: false, // VIEW ONLY
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: cs.primary),
                      onPressed: null, // VIEW ONLY
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// CHAT BUBBLE
//////////////////////////////////////////////////
class _ChatBubble extends StatelessWidget {
  final bool isMe;
  final String message;
  final String time;

  const _ChatBubble({
    required this.isMe,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            const CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blueGrey,
              child: Icon(
                Icons.engineering,
                size: 16,
                color: Colors.white,
              ),
            ),

          if (!isMe) const SizedBox(width: 8),

          Container(
            constraints: const BoxConstraints(maxWidth: 260),
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isMe ? cs.primary : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isMe ? cs.onPrimary : cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    time,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isMe
                          ? cs.onPrimary.withValues(alpha: 0.7)
                          : cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
