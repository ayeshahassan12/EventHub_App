import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/eventDetails.dart';
import 'package:eventhub/views/notification.dart';
import 'package:eventhub/widgets/event_card.dart' show EventPhoto;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int pageSize = 20;

  List<Eventmodel> events = [];
  bool loadingEvents = true;
  bool eventError = false;
  bool expanded = false;
  bool more = false;

  int page = 1;
  int failedPage = 1;
  int request = 0;

  @override
  void initState() {
    super.initState();
    loadEvents();
  }

  Future<void> loadEvents({int nextPage = 1}) async {
    final currentRequest = ++request;

    setState(() {
      loadingEvents = true;
      eventError = false;
    });

    try {
      final url = Uri.parse(ApiConstants.events).replace(
        queryParameters: {
          'page': '$nextPage',
          'limit': '$pageSize',
        },
      );

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Could not load events');
      }

      final result = jsonDecode(response.body);

      if (result['success'] != true) {
        throw Exception('Could not load events');
      }

      final rows = List<Map<String, dynamic>>.from(result['data']);
      final loadedEvents = rows.map(Eventmodel.fromJson).toList();

      if (!mounted || currentRequest != request) return;

      setState(() {
        if (nextPage == 1) {
          events = loadedEvents;
        } else {
          events.addAll(loadedEvents);
        }

        page = nextPage;
        more = rows.length == pageSize;
        loadingEvents = false;
      });
    } catch (_) {
      if (!mounted || currentRequest != request) return;

      setState(() {
        loadingEvents = false;
        eventError = true;
        failedPage = nextPage;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load events. Please try again.'),
        ),
      );
    }
  }

  void openEvent(Eventmodel event) {
    Get.to(() => EventDetails(event: event));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final featured = events.isEmpty ? null : events.first;
    final remaining = events.skip(1);
    final visibleEvents = (expanded ? remaining : remaining.take(3)).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('EventHub'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () => Get.to(() => const NotificationsScreen()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => loadEvents(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Discover events',
                  style: theme.textTheme.headlineSmall?.merge(const TextStyle(
                    fontWeight: FontWeight.bold,
                  )),
                ),
                const SizedBox(height: 4),
                Text(
                  'Find something worth going to.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),

                // Featured event
                if (featured != null) ...[
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color ?? colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => openEvent(featured),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 190,
                              child: EventPhoto(featured),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Featured event',
                                          style: theme.textTheme.labelLarge
                                              ?.merge(TextStyle(color: colors.primary)),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          featured.event,
                                          style: theme.textTheme.titleLarge,
                                        ),
                                        if (featured.venue.isNotEmpty)
                                          Text(
                                            featured.venue,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: colors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // More events
                if (remaining.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'More events',
                          style: theme.textTheme.titleMedium?.merge(const TextStyle(
                            fontWeight: FontWeight.w700,
                          )),
                        ),
                      ),
                      if (remaining.length > 3)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              expanded = !expanded;
                            });
                          },
                          child: Text(expanded ? 'Show less' : 'See all'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleEvents.length,
                  itemBuilder: (context, index) {
                    final event = visibleEvents[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => openEvent(event),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 76,
                                height: 76,
                                child: EventPhoto(event),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(event.event, style: theme.textTheme.titleMedium),
                                    if (event.venue.isNotEmpty)
                                      Text(event.venue, style: theme.textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: colors.primary),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                if (loadingEvents)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (eventError)
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off_outlined),
                        const SizedBox(height: 8),
                        const Text('Could not load events'),
                        TextButton(
                          onPressed: () => loadEvents(nextPage: failedPage),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  )
                else if (events.isEmpty)
                  const Center(
                    child: Column(
                      children: [
                        Icon(Icons.event_busy_outlined),
                        SizedBox(height: 8),
                        Text('No events available yet'),
                      ],
                    ),
                  )
                else if (expanded && more)
                  Center(
                    child: TextButton(
                      onPressed: () => loadEvents(nextPage: page + 1),
                      child: const Text('Load more'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}