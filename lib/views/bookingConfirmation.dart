import 'package:eventhub/views/myBookings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BookingConfirmationCard extends StatelessWidget {
  const BookingConfirmationCard({super.key, this.reference, this.status});

  final String? reference;
  final String? status;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Booking received'),
              subtitle: Text(
                [reference, status].whereType<String>().join(' · '),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Get.to(() => const Mybookings()),
                icon: const Icon(Icons.confirmation_number_outlined),
                label: const Text('Open My Bookings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
