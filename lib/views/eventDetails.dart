import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/bookTickets.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class EventDetails extends StatefulWidget {
  final Eventmodel? event;

  const EventDetails({super.key, this.event});

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  Eventmodel? event;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    final selected = widget.event;
    Eventmodel? loadedEvent;
    String message = '';

    try {
      if (selected == null) {
        message = 'Open an event from Explore.';
      } else {
        final id = selected.id;

        if (id == null) {
          loadedEvent = selected;
        } else {
          final url = Uri.parse(
            '${ApiConstants.events}/${Uri.encodeComponent(id)}',
          );

          final response = await http.get(
            url,
            headers: {
              'Accept': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
          ).timeout(const Duration(seconds: 15));

          if (response.statusCode == 404) {
            message = 'This published event is unavailable.';
          } else if (response.statusCode != 200) {
            message = 'Could not load event (${response.statusCode}).';
          } else {
            final body = jsonDecode(response.body);

            if (body is Map &&
                body['success'] == true &&
                body['data'] is Map<String, dynamic>) {
              loadedEvent = Eventmodel.fromJson(body['data']);
            } else {
              message = 'Unexpected event response.';
            }
          }
        }
      }
    } catch (error) {
      debugPrint('Event details: $error');
      message = 'Could not load event details.';
    }

    if (!mounted) return;

    setState(() {
      event = loadedEvent;
      isLoading = false;
    });

    if (message.isNotEmpty) {
      // Pehli baar screen khulte waqt bhi SnackBar dikha sakte hain.
      Future(() {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      });
    }
  }

  String dateLabel(DateTime? start) {
    if (start == null) return 'Date unavailable';

    final local = start.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '$day/$month/${local.year} • $time (local time)';
  }

  Widget infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentEvent = event;
    final theme = Theme.of(context);
    Widget content;

    if (isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (currentEvent == null) {
      if (widget.event == null) {
        content = const Center(child: Text('Open an event from Explore.'));
      } else {
        content = Center(
          child: TextButton(
            onPressed: () {
              setState(() => isLoading = true);
              loadDetails();
            },
            child: const Text('Try again'),
          ),
        );
      }
    } else {
      final available = currentEvent.availableQuantity;
      final soldOut = available == 0;
      final canBook = !soldOut && currentEvent.id != null;

      content = Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 230,
                    child: EventPhoto(currentEvent),
                  ),
                  const SizedBox(height: 20),

                  if (currentEvent.category.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        currentEvent.category,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  Text(
                    currentEvent.event,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Column(
                      children: [
                        infoRow(
                          Icons.calendar_today_outlined,
                          dateLabel(currentEvent.startsAt),
                        ),
                        if (currentEvent.venue.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: infoRow(
                              Icons.location_on_outlined,
                              currentEvent.venue,
                            ),
                          ),
                        if (available != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: infoRow(
                              Icons.confirmation_number_outlined,
                              '$available tickets available',
                            ),
                          ),
                      ],
                    ),
                  ),

                  if (currentEvent.description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'About this event',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(currentEvent.description),
                  ],
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    currentEvent.displayPrice,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: canBook
                        ? () => Get.to(
                              () => BookTickets(event: currentEvent),
                              arguments: currentEvent.id,
                            )
                        : null,
                    child: Text(soldOut ? 'Sold out' : 'Book tickets'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: SafeArea(child: content),
    );
  }
}