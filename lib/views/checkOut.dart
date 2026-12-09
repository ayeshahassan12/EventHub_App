import 'dart:convert';
import 'dart:math';

import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/controller/bookingApi.dart';
import 'package:eventhub/views/bookingConfirmation.dart';
import 'package:eventhub/widgets/page_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Checkout extends StatefulWidget {
  const Checkout({super.key});

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  late final Map<String, dynamic> body;

  Map? quote;
  Map? booking;
  bool busy = true;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    body = args is Map
        ? {'eventId': args['eventId'], 'items': args['items']}
        : {};

    loadQuote();
  }

  Future<void> loadQuote() async {
    setState(() => busy = true);

    final data = await BookingApi.request(
      ApiConstants.ticketsTotalPrice,
      post: true,
      body: body,
    );

    if (!mounted) return;

    setState(() {
      quote = data is Map ? data : null;
      busy = false;
    });
  }

  Future<void> reserve() async {
    if (busy || booking != null) return;

    setState(() => busy = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      if (token.isEmpty) {
        Get.snackbar('Login required', 'Please log in again.');
        return;
      }

      final payload = base64Url.normalize(token.split('.')[1]);
      final claims = jsonDecode(utf8.decode(base64Url.decode(payload)));
      final owner = claims['sub'] ?? claims['userId'] ?? claims['id'];

      if (owner == null) {
        Get.snackbar('Session unavailable', 'Please log in again.');
        return;
      }

      final items = List<Map>.from(body['items']);
      items.sort(
        (a, b) => a['ticketTypeId'].toString().compareTo(
          b['ticketTypeId'].toString(),
        ),
      );

      // Same user, event and tickets reuse the same key after a timeout.
      final slot =
          'pendingBooking:$owner:${body['eventId']}:${jsonEncode(items)}';

      final key =
          prefs.getString(slot) ??
          '${DateTime.now().microsecondsSinceEpoch}-'
              '${Random.secure().nextInt(1 << 30)}';

      if (!await prefs.setString(slot, key)) {
        Get.snackbar('Booking', 'Could not save your request. Please retry.');
        return;
      }

      final result = await BookingApi.request(
        ApiConstants.reservingTickets,
        post: true,
        body: body,
        key: key,
      );

      if (result is Map) {
        if (mounted) setState(() => booking = result);

        BookingApi.changes.value++;
        Get.snackbar(
          'Booking',
          '${result['bookingReference']} • ${result['status']}',
        );

        await prefs.remove(slot);
      }
    } catch (_) {
      Get.snackbar(
        'Booking',
        'Could not finish checkout. Check My Bookings before retrying.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = booking ?? quote;
    final items = data?['items'] ?? quote?['items'];
    final orderItems = items is List ? items.whereType<Map>() : const <Map>[];

    // Current app theme
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;

    Widget content;

    if (busy) {
      content = const Center(child: CircularProgressIndicator());
    } else if (data == null) {
      content = Center(
        child: TextButton(
          onPressed: loadQuote,
          child: const Text('Retry quote'),
        ),
      );
    } else {
      content = SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SectionTitle('Order summary'),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            for (final item in orderItems)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item['ticketTypeName']} × ${item['quantity']}',
                                        style: TextStyle(
                                          color: mutedText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${data['currency']} ${item['lineTotal']}',
                                      style: TextStyle(
                                        color: colors.onSurface,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Total',
                                    style: TextStyle(
                                      color: colors.onSurface,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${data['currency']} ${data['totalAmount']}',
                                  style: TextStyle(
                                    color: colors.onSurface,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (booking != null) ...[
                        const SizedBox(height: 16),
                        BookingConfirmationCard(
                          reference: data['bookingReference']?.toString(),
                          status: data['status']?.toString(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: booking == null
                    ? ElevatedButton(
                        onPressed: reserve,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          disabledBackgroundColor: colors.primary,
                          disabledForegroundColor: colors.onPrimary,
                        ),
                        child: const Text('Reserve Tickets'),
                      )
                    : ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        ),
                        child: const Text('Done'),
                      ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.primary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Checkout',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),
      body: PageContent(child: content),
    );
  }
}
