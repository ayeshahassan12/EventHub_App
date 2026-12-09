import 'package:eventhub/constants/images.dart';
import 'package:eventhub/controller/bookTicketsController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/views/checkOut.dart';
import 'package:eventhub/views/myBookings.dart';
import 'package:eventhub/widgets/page_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BookTickets extends StatefulWidget {
  final Eventmodel? event;

  const BookTickets({super.key, this.event});

  @override
  State<BookTickets> createState() => _BookTicketsState();
}

class _BookTicketsState extends State<BookTickets> {
  final bookTickets = Bookticketscontroller();
  late final String? eventId;

  @override
  void initState() {
    super.initState();

    final argument = Get.arguments;
    eventId = widget.event?.id ?? (argument is String ? argument : null);
    bookTickets.load(eventId);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final start = event?.startsAt?.toLocal();
    final currency = event?.currency ?? 'PKR';

    final date = start == null
        ? 'Date unavailable'
        : '${MaterialLocalizations.of(context).formatMediumDate(start)}'
              ' • ${TimeOfDay.fromDateTime(start).format(context)}';

    String money(int minor) {
      final label = currency == 'PKR' ? 'Rs.' : currency;
      return '$label ${(minor / 100).toStringAsFixed(2)}';
    }

    // Current app theme
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.primary,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(),
        title: Text(
          'Book Tickets',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: PageContent(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 76,
                                height: 96,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: const DecorationImage(
                                    image: AssetImage(Images.eventImage),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      event?.event ?? 'Event tickets',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: colors.onSurface,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 13,
                                          color: mutedText,
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            date,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: mutedText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: mutedText,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            event?.venue ?? 'Venue unavailable',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: mutedText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select Tickets',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Obx(() {
                          if (bookTickets.loading.value) {
                            return const CircularProgressIndicator();
                          }

                          if (bookTickets.error.value.isNotEmpty) {
                            return Column(
                              children: [
                                Text(bookTickets.error.value),
                                if (eventId != null)
                                  TextButton(
                                    onPressed: () => bookTickets.load(eventId),
                                    child: const Text('Try again'),
                                  ),
                              ],
                            );
                          }

                          if (bookTickets.types.isEmpty) {
                            return const Text('No ticket types available.');
                          }

                          return Column(
                            children: [
                              for (final type in bookTickets.types)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              type.name,
                                              style: TextStyle(
                                                color: colors.onSurface,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              money(type.priceMinor),
                                              style: TextStyle(
                                                color: colors.onSurface,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '${type.available} available',
                                              style: TextStyle(
                                                color: mutedText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      CircleAvatar(
                                        radius: 17,
                                        backgroundColor: colors.primary,
                                        child: InkWell(
                                          onTap: bookTickets.quantity(type) > 0
                                              ? () =>
                                                    bookTickets.change(type, -1)
                                              : null,
                                          child: Icon(
                                            Icons.remove,
                                            size: 16,
                                            color: colors.onPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${bookTickets.quantity(type)}',
                                        style: TextStyle(
                                          color: colors.onSurface,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      CircleAvatar(
                                        radius: 17,
                                        backgroundColor: colors.primary,
                                        child: InkWell(
                                          onTap:
                                              bookTickets.quantity(type) <
                                                  type.available
                                              ? () =>
                                                    bookTickets.change(type, 1)
                                              : null,
                                          child: Icon(
                                            Icons.add,
                                            size: 16,
                                            color: colors.onPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        }),
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Amount',
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Obx(
                                () => Text(
                                  money(bookTickets.totalMinor),
                                  style: TextStyle(
                                    color: colors.onSurface,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: bookTickets.quantities.isEmpty
                          ? null
                          : () async {
                              final reserved = await Get.to(
                                () => const Checkout(),
                                arguments: {
                                  'eventId': eventId,
                                  'items': [
                                    for (final entry
                                        in bookTickets.quantities.entries)
                                      {
                                        'ticketTypeId': entry.key,
                                        'quantity': entry.value,
                                      },
                                  ],
                                  'totalMinor': bookTickets.totalMinor,
                                  'currency': currency,
                                },
                              );

                              if (reserved == true && mounted) {
                                await bookTickets.load(eventId);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                      ),
                      child: const Text('Review Booking'),
                    ),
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
