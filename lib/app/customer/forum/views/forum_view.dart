import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../controllers/forum_controller.dart';
import '../models/forum_message.dart';

class ForumView extends StatefulWidget {
  const ForumView({super.key});

  @override
  State<ForumView> createState() => _ForumViewState();
}

class _ForumViewState extends State<ForumView> {
  final ForumController controller = Get.put(ForumController());
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final String? currentUserId =
      Supabase.instance.client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();

    /// AUTO SCROLL KE BAWAH SETIAP ADA PERUBAHAN PESAN
    ever(controller.messages, (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum Diskusi Boicell'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            /// ================= CHAT LIST =================
            Expanded(
              child: Obx(
                () => ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final ForumMessage msg =
                        controller.messages[index];
                    final bool isMe =
                        msg.userId == currentUserId;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        children: [
                          /// AVATAR USER LAIN
                          if (!isMe)
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: msg.avatarUrl != null
                                  ? NetworkImage(msg.avatarUrl!)
                                  : null,
                              child: msg.avatarUrl == null
                                  ? const Icon(Icons.person,
                                      size: 18)
                                  : null,
                            ),

                          if (!isMe) const SizedBox(width: 8),

                          /// CHAT BUBBLE
                          Container(
                            constraints:
                                const BoxConstraints(maxWidth: 260),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? cs.primary
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                /// NAMA USER (ORANG LAIN)
                                if (!isMe)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 4),
                                    child: Text(
                                      msg.userName,
                                      style: theme
                                          .textTheme.labelSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),

                                /// PESAN
                                Text(
                                  msg.message,
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(
                                    color: isMe
                                        ? cs.onPrimary
                                        : cs.onSurface,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                /// JAM + STATUS (AMAN WARNA)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _time(msg.createdAt),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: isMe
                                            ? cs.onPrimary
                                                .withValues(alpha: 0.7)
                                            : cs.onSurface
                                                .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    if (isMe) ...[
                                      const SizedBox(width: 4),
                                      _StatusIcon(
                                        msg.status,
                                        isDark: isDark,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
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
                    Expanded(
                      child: TextField(
                        controller: textController,
                        decoration: const InputDecoration(
                          hintText: 'Tulis pesan...',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: cs.primary),
                      onPressed: _send,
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

  void _send() {
    if (textController.text.trim().isEmpty) return;
    controller.send(textController.text.trim());
    textController.clear();
  }

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// ================= STATUS ICON (REALTIME & WHATSAPP STYLE) =================
class _StatusIcon extends StatelessWidget {
  final String status;
  final bool isDark;

  const _StatusIcon(this.status, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case 'sending':
        return Icon(
          Icons.access_time,
          size: 14,
          color: isDark ? Colors.white70 : Colors.grey,
        );
      case 'sent':
        return Icon(
          Icons.done,
          size: 16,
          color: isDark ? Colors.white70 : Colors.grey,
        );
      case 'delivered':
        return Icon(
          Icons.done_all,
          size: 16,
          color: isDark ? Colors.white70 : Colors.grey,
        );
      case 'read':
        return const Icon(
          Icons.done_all,
          size: 16,
          color: Colors.lightBlue,
        );
      case 'failed':
        return const Icon(
          Icons.error,
          size: 16,
          color: Colors.red,
        );
      default:
        return const SizedBox();
    }
  }
}
