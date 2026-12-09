import 'dart:io';
import 'package:eventhub/controller/themeController.dart';
import 'package:eventhub/views/aboutEventHub.dart';
import 'package:eventhub/views/helpSupport.dart';
import 'package:eventhub/views/loginScreen.dart';
import 'package:eventhub/views/notification.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? myImage;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (mounted) Get.offAll(() => LoginScreen());
  }

  Future<void> pickImage(ImageSource source) async {
    ImagePicker picker = ImagePicker();

    XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      myImage = File(image.path);

      print("Image Path: ${myImage!.path}");

      setState(() {});
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;
    final borderColor = theme.dividerColor;

    String userName = "Ayesha Hassan";
    String email = "ayesha@email.com";

    List<String> nameParts = userName.trim().split(" ");
    String initials = nameParts[0][0];

    if (nameParts.length > 1) {
      initials = initials + nameParts[1][0];
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Profile Picture
              GestureDetector(
                onTap: showImageOptions,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: colors.primary,
                      backgroundImage:
                          myImage != null ? FileImage(myImage!) : null,
                      child: myImage == null
                          ? Text(
                              initials.toUpperCase(),
                              style: GoogleFonts.sora(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: colors.onPrimary,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: colors.surface,
                        child: Icon(
                          Icons.add_a_photo,
                          size: 13,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              Text(
                userName,
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              Text(
                email,
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: mutedText,
                ),
              ),

              const SizedBox(height: 15),

              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 17,
                          color: colors.primary,
                        ),
                        Text(
                          "1",
                          style: GoogleFonts.sora(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          "Bookings",
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: mutedText,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(
                          Icons.star_border,
                          size: 17,
                          color: colors.primary,
                        ),
                        Text(
                          "4.8",
                          style: GoogleFonts.sora(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          "Rating",
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: mutedText,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(
                          Icons.wallet_outlined,
                          size: 17,
                          color: colors.primary,
                        ),
                        Text(
                          "Rs. 0",
                          style: GoogleFonts.sora(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          "Wallet",
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              ListTile(
                dense: true,
                leading: Icon(
                  Icons.calendar_today,
                  size: 17,
                  color: colors.primary,
                ),
                title: Text(
                  "My Bookings",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: colors.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: mutedText,
                ),
              ),
              Divider(color: borderColor, height: 1),

              // App Theme
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.brightness_6_outlined,
                  size: 17,
                  color: colors.primary,
                ),
                title: Text(
                  "App Theme",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: colors.onSurface,
                  ),
                ),
                subtitle: Text(
                  "Choose Light, Dark or System",
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    color: mutedText,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: mutedText,
                ),
                onTap: () {
                  final themeController = Get.find<ThemeController>();

                  Get.dialog(
                    AlertDialog(
                      title: const Text("Choose App Theme"),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.light_mode),
                            title: const Text("Light"),
                            onTap: () {
                              Get.back(result: ThemeMode.light);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.dark_mode),
                            title: const Text("Dark"),
                            onTap: () {
                              Get.back(result: ThemeMode.dark);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.settings_brightness),
                            title: const Text("System"),
                            onTap: () {
                              Get.back(result: ThemeMode.system);
                            },
                          ),
                        ],
                      ),
                    ),
                  ).then((selectedTheme) {
                    if (selectedTheme is ThemeMode) {
                      themeController.changeTheme(selectedTheme);
                    }
                  });
                },
              ),

              Divider(color: borderColor, height: 1),

              // Notifications
              InkWell(
                onTap: () {
                  Get.to(() => NotificationsScreen());
                },
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.notifications_none,
                    size: 17,
                    color: colors.primary,
                  ),
                  title: Text(
                    "Notifications",
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: colors.onSurface,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          "2",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: mutedText,
                      ),
                    ],
                  ),
                ),
              ),
              Divider(color: borderColor, height: 1),

              // Payment Methods
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.credit_card,
                  size: 17,
                  color: colors.primary,
                ),
                title: Text(
                  "Payment Methods",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: colors.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: mutedText,
                ),
              ),
              Divider(color: borderColor, height: 1),

              // Help & Support
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.help_outline,
                  size: 17,
                  color: colors.primary,
                ),
                title: Text(
                  "Help & Support",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: colors.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: mutedText,
                ),
                onTap: () {
                  Get.to(() => const HelpSupportScreen());
                },
              ),
              Divider(color: borderColor, height: 1),

              // About EventHub
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.info_outline,
                  size: 17,
                  color: colors.primary,
                ),
                title: Text(
                  "About EventHub",
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: colors.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: mutedText,
                ),
                onTap: () {
                  Get.to(() => const AboutEventHubScreen());
                },
              ),
              Divider(color: borderColor, height: 1),

              const SizedBox(height: 10),

              // Logout Button
              GestureDetector(
                onTap: logout,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      "Logout",
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}