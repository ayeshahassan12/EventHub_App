import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutEventHubScreen extends StatelessWidget {
  const AboutEventHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: Text(
          'About EventHub',
          style: GoogleFonts.sora(fontSize: 18),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),

              Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.event,
                  size: 50,
                  color: colors.onPrimary,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'EventHub',
                style: GoogleFonts.sora(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Discover • Book • Celebrate',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  color: colors.primary,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                'About Our App',
                style: GoogleFonts.sora(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'EventHub is an event management application. '
                'It helps users discover upcoming events, book tickets, '
                'manage their bookings and stay updated with notifications.',
                textAlign: TextAlign.center,
                style: GoogleFonts.sora(
                  fontSize: 13,
                  height: 1.8,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: 25),

              Text(
                'Our Features',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 15),

              const ListTile(
                leading: Icon(Icons.search),
                title: Text('Discover Events'),
              ),

              const ListTile(
                leading: Icon(Icons.confirmation_num),
                title: Text('Book Events'),
              ),

              const ListTile(
                leading: Icon(Icons.calendar_month),
                title: Text('Manage Bookings'),
              ),

              const ListTile(
                leading: Icon(Icons.notifications),
                title: Text('Get Notifications'),
              ),

              const SizedBox(height: 20),

              Text(
                'Version 1.0.0',
                style: GoogleFonts.sora(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
