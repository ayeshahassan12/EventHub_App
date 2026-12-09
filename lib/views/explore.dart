import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/controller/exploreController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/eventDetails.dart';
import 'package:eventhub/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ExploreEvents extends StatefulWidget {
  const ExploreEvents({super.key});

  @override
  State<ExploreEvents> createState() => _ExploreEventsState();
}

class _ExploreEventsState extends State<ExploreEvents> {
  final search = TextEditingController();
  final exploreController = Get.put(ExploreController());

  String query = '';
  String selected = 'all';
  String lastMessage = '';

  final List<String> categoryNames = [
    'Arts',
    'Business',
    'Music',
    'Sports',
    'Tech',
    'Workshops',
  ];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (lastMessage == message) return;
    lastMessage = message;

    Future(() {
      if (!mounted || lastMessage != message) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    });
  }

  String categoryKey(String name) {
    final key = name.trim().toLowerCase();

    if (key == 'tech event') return 'tech';
    if (key == 'workshop') return 'workshops';

    return key;
  }

  Future<void> loadCategories() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.categories),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body);
      if (body is! Map || body['data'] is! List) return;

      final names = (body['data'] as List)
          .whereType<Map>()
          .map((row) => row['name'])
          .whereType<String>();

      if (!mounted) return;

      setState(() {
        categoryNames.addAll(names);
      });
    } catch (error) {
      debugPrint('Explore categories: $error');
    }
  }

  List<Eventmodel> filteredEvents() {
    final term = query.trim().toLowerCase();
    final seenIds = <String>{};

    return exploreController.events.where((event) {
      final category = categoryKey(event.category);

      if (selected != 'all' && selected != category) return false;

      final matchesSearch = [
        event.event,
        event.category,
        category,
        event.venue,
      ].any((text) => text.toLowerCase().contains(term));

      if (!matchesSearch) return false;

      final id = event.id;
      return id == null || seenIds.add(id);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: search,
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  hintText: 'Search by event, category or venue',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 48,
                child: Obx(() {
                  final labels = <String, String>{'all': 'All'};
                  final names = [
                    ...categoryNames,
                    ...exploreController.events.map((event) => event.category),
                  ];

                  names.forEach((name) {
                    final key = categoryKey(name);
                    if (key.isNotEmpty) {
                      labels.putIfAbsent(key, () => name.trim());
                    }
                  });

                  final categories = labels.entries.toList();

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selected == category.key;

                      return TextButton(
                        onPressed: () {
                          setState(() => selected = category.key);
                        },
                        child: Text(
                          category.value,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            decoration: isSelected
                                ? TextDecoration.underline
                                : TextDecoration.none,
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: Obx(() {
                  if (exploreController.isLoading.value) {
                    lastMessage = '';
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (exploreController.errorMessage.value.isNotEmpty) {
                    showMessage('Could not load events');

                    return Center(
                      child: TextButton(
                        onPressed: exploreController.fetchEvents,
                        child: const Text('Try again'),
                      ),
                    );
                  }

                  final events = filteredEvents();

                  if (events.isEmpty) {
                    showMessage('No events match your search');
                    return const SizedBox.shrink();
                  }

                  lastMessage = '';

                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];

                      return EventCard(
                        event: event,
                        onTap: () => Get.to(() => EventDetails(event: event)),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}