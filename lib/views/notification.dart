import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/controller/bookingApi.dart';
import 'package:eventhub/widgets/page_content.dart' show SectionTitle;
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<String> messages = [];

  int nextPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  String notificationText(dynamic row) {
    if (row is! Map) return '';

    final message = row['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }

    final body = row['body'];
    if (body is String && body.trim().isNotEmpty) {
      return body.trim();
    }

    final title = row['title'];
    if (title is String) return title.trim();

    return '';
  }

  Future<void> loadNotifications() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
      failed = false;
    });

    const limit = 20;
    final url = '${ApiConstants.notifications}?page=$nextPage&limit=$limit';
    String errorMessage = 'Could not load notifications.';

    try {
      final data = await BookingApi.request(url);
      if (!mounted) return;

      final rows = data is Map ? (data['items'] ?? data['notifications']) : data;

      if (rows is List) {
        final newMessages = rows.map(notificationText).toList();

        if (!newMessages.contains('')) {
          setState(() {
            messages.addAll(newMessages);
            nextPage++;
            hasMore = rows.length == limit;
            isLoading = false;
          });
          return;
        }

        errorMessage = 'Could not read the notification text.';
      } else if (data != null) {
        errorMessage = 'Could not read the notification list.';
      }
    } catch (error) {
      debugPrint('Load notifications: $error');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
      failed = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),

          // Pehli row heading hai. Aakhri row status ya button ke liye hai.
          itemCount: messages.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: SectionTitle('Recent updates'),
              );
            }

            if (index <= messages.length) {
              final message = messages[index - 1];

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_none_outlined),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          message,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (isLoading) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (failed) {
              return Center(
                child: TextButton(
                  onPressed: loadNotifications,
                  child: const Text('Try again'),
                ),
              );
            }

            if (messages.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.notifications_none_outlined),
                    SizedBox(height: 8),
                    Text('No notifications yet'),
                  ],
                ),
              );
            }

            if (hasMore) {
              return TextButton(
                onPressed: loadNotifications,
                child: const Text('Load more'),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}