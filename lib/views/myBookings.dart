import 'package:eventhub/controller/bookingApi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

class Mybookings extends StatefulWidget {
  const Mybookings({super.key});

  @override
  State<Mybookings> createState() => _MybookingsState();
}

class _MybookingsState extends State<Mybookings> {
  String period = 'upcoming';
  List<Map> bookings = [];

  int page = 1;
  int requestNumber = 0;

  bool loading = true;
  bool failed = false;
  bool hasMore = false;
  bool retryAppend = false;

  late final Worker bookingUpdates;

  @override
  void initState() {
    super.initState();
    bookingUpdates = ever(BookingApi.changes, (_) => loadBookings());
    loadBookings();
  }

  @override
  void dispose() {
    bookingUpdates.dispose();
    super.dispose();
  }

  Future<void> loadBookings({bool append = false}) async {
    if (append && loading) return;

    final currentRequest = ++requestNumber;
    final nextPage = append ? page + 1 : 1;

    setState(() {
      loading = true;
      failed = false;
    });

    try {
      final data = await BookingApi.request(
        '${BookingApi.base}?page=$nextPage&limit=20&period=$period',
      );

      if (!mounted || currentRequest != requestNumber) return;

      if (data is List) {
        final newBookings = data.whereType<Map>().toList();

        setState(() {
          if (append) {
            bookings.addAll(newBookings);
          } else {
            bookings = newBookings;
          }

          page = nextPage;
          hasMore = data.length == 20;
          loading = false;
        });
        return;
      }
    } catch (error) {
      debugPrint('Load bookings: $error');
    }

    if (!mounted || currentRequest != requestNumber) return;

    setState(() {
      loading = false;
      failed = true;
      retryAppend = append;
    });

    Get.snackbar('My Bookings', 'Could not load bookings. Try again.');
  }

  void changePeriod(String value) {
    if (period == value) return;

    setState(() {
      period = value;
      bookings = [];
      hasMore = false;
    });

    loadBookings();
  }

  void showTickets(String bookingId) {
    showDialog<void>(
      context: context,
      builder: (_) => _TicketsDialog(bookingId: bookingId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your tickets', style: theme.textTheme.titleLarge),
              const SizedBox(height: 14),

              Row(
                children: [
                  TextButton(
                    onPressed: () => changePeriod('upcoming'),
                    child: Text(
                      'Upcoming',
                      style: TextStyle(
                        fontWeight: period == 'upcoming'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        decoration: period == 'upcoming'
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => changePeriod('past'),
                    child: Text(
                      'Past',
                      style: TextStyle(
                        fontWeight: period == 'past'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        decoration: period == 'past'
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (bookings.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      final booking = bookings[index];
                      final event = booking['event'];
                      final id = booking['id'];

                      final title = event is Map ? event['title'] : null;
                      final eventTitle =
                          title ?? booking['eventTitle'] ?? 'Event booking';

                      final subtitle = [
                        booking['bookingReference'],
                        booking['status'],
                      ].whereType<String>().join(' · ');

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(
                            Icons.confirmation_number_outlined,
                          ),
                          title: Text(
                            '$eventTitle',
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: Text(subtitle),
                          trailing: id is String
                              ? const Icon(Icons.chevron_right)
                              : null,
                          onTap: id is String ? () => showTickets(id) : null,
                        ),
                      );
                    },
                  ),
                ),

              if (loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (failed)
                Center(
                  child: TextButton(
                    onPressed: () => loadBookings(append: retryAppend),
                    child: const Text('Try again'),
                  ),
                )
              else if (bookings.isEmpty)
                Center(
                  child: Text(
                    period == 'past'
                        ? 'No past bookings'
                        : 'No upcoming bookings',
                  ),
                )
              else if (hasMore)
                Center(
                  child: TextButton(
                    onPressed: () => loadBookings(append: true),
                    child: const Text('Load more'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketsDialog extends StatefulWidget {
  final String bookingId;

  const _TicketsDialog({required this.bookingId});

  @override
  State<_TicketsDialog> createState() => _TicketsDialogState();
}

class _TicketsDialogState extends State<_TicketsDialog> {
  List<Map> tickets = [];
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    loadTickets();
  }

  Future<void> loadTickets() async {
    setState(() {
      loading = true;
      failed = false;
    });

    try {
      final id = Uri.encodeComponent(widget.bookingId);
      final data = await BookingApi.request('${BookingApi.base}/$id/tickets');

      if (!mounted) return;

      final rows = data is Map ? data['tickets'] : data;

      if (rows is List) {
        setState(() {
          tickets = rows.whereType<Map>().toList();
          loading = false;
        });
        return;
      }
    } catch (error) {
      debugPrint('Load tickets: $error');
    }

    if (!mounted) return;

    setState(() {
      loading = false;
      failed = true;
    });

    Get.snackbar('Tickets', 'Could not load tickets. Try again.');
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (loading) {
      content = const SizedBox(
        height: 92,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (failed) {
      content = TextButton(
        onPressed: loadTickets,
        child: const Text('Try again'),
      );
    } else if (tickets.isEmpty) {
      content = const Text('No tickets are available for this booking.');
    } else {
      content = SizedBox(
        width: 320,
        height: 300,
        child: ListView.builder(
          itemCount: tickets.length,
          itemBuilder: (context, index) {
            final ticket = tickets[index];
            final name = ticket['ticketTypeName'] ?? 'Event ticket';
            final payload =
                ticket['qrPayload'] ?? ticket['qrCode'] ?? ticket['qrToken'];
            final code = ticket['ticketCode'] ?? ticket['code'];

            final hasQr = payload is String && payload.isNotEmpty;
            final hasCode = code is String && code.isNotEmpty;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Text('$name'),
                  if (hasQr)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: QrImageView(
                        data: payload,
                        size: 164,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.all(10),
                      ),
                    ),
                  if (hasCode)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(code),
                    ),
                  if (!hasQr && !hasCode)
                    const Text('Ticket code unavailable.'),
                ],
              ),
            );
          },
        ),
      );
    }

    return AlertDialog(
      title: const Text('Tickets'),
      content: content,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}