import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: Text(
          'Help & Support',
          style: GoogleFonts.sora(fontSize: 18),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              Icon(
                Icons.support_agent,
                size: 60,
                color: colors.primary,
              ),

              const SizedBox(height: 15),

              Text(
                'How can we help you?',
                style: GoogleFonts.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Contact us if you have any questions or problems.',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                'Contact Information',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 15),

              ListTile(
                leading: Icon(
                  Icons.email,
                  color: colors.primary,
                ),
                title: const Text('Email'),
                subtitle: const Text('support@eventhub.demo'),
              ),

              ListTile(
                leading: Icon(
                  Icons.phone,
                  color: colors.primary,
                ),
                title: const Text('Phone'),
                subtitle: const Text('+92 300 1234567'),
              ),

              const SizedBox(height: 20),

              Text(
                'Frequently Asked Questions',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                '1. How can I book an event?\n'
                'Go to Events and select your favourite event.\n\n'
                '2. How can I check my bookings?\n'
                'Open My Bookings from your profile.\n\n'
                '3. How can I change my profile picture?\n'
                'Tap your profile picture and select an image.',

                style: GoogleFonts.sora(
                  fontSize: 12,
                  height: 1.8,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}