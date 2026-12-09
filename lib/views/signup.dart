import 'package:eventhub/controller/authController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameFocus = FocusNode();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();
  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;
  final AuthController authController = Get.put(AuthController());

  String selectedRole = 'USER';

  @override
  void dispose() {
    nameController.dispose();
    nameFocus.dispose();
    emailController.dispose();
    emailFocus.dispose();
    passwordController.dispose();
    passwordFocus.dispose();
    confirmPasswordController.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;
    final borderColor = theme.dividerColor;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.event, color: colors.primary, size: 30),
                ),

                const SizedBox(height: 28),

                // Heading
                Text(
                  "Create Account",
                  style: GoogleFonts.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Subtitle
                Text(
                  "Join EventHub and start exploring events.",
                  style: GoogleFonts.dmSans(fontSize: 14, color: mutedText),
                ),

                const SizedBox(height: 32),

                // Full Name Label
                Text(
                  "Full Name",
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Full Name Field
                TextField(
                  controller: nameController,
                  focusNode: nameFocus,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,

                  onSubmitted: (_) {
                    emailFocus.requestFocus();
                  },

                  style: GoogleFonts.dmSans(
                    color: colors.onSurface,
                    fontSize: 15,
                  ),

                  decoration: InputDecoration(
                    hintText: "Enter your full name",
                    hintStyle: GoogleFonts.dmSans(color: mutedText),
                    filled: true,
                    fillColor: colors.surface,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.primary, width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Register As
                Text(
                  "Register As",
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.primary),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: RadioGroup<String>(
                    groupValue: selectedRole,
                    onChanged: (value) {
                      if (value != null) setState(() => selectedRole = value);
                    },
                    child: const Column(
                      children: [
                        RadioListTile<String>(
                          title: Text("User"),
                          value: "USER",
                        ),
                        RadioListTile<String>(
                          title: Text("Organizer"),
                          value: "ORGANIZER",
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Email Label
                Text(
                  "Email",
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Email Field
                TextField(
                  controller: emailController,
                  focusNode: emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,

                  onSubmitted: (_) {
                    passwordFocus.requestFocus();
                  },

                  style: GoogleFonts.dmSans(
                    color: colors.onSurface,
                    fontSize: 15,
                  ),

                  decoration: InputDecoration(
                    hintText: "Enter your email",
                    hintStyle: GoogleFonts.dmSans(color: mutedText),
                    filled: true,
                    fillColor: colors.surface,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.primary, width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Password Label
                Text(
                  "Password",
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Password Field
                TextField(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  obscureText: isPasswordHidden,
                  textInputAction: TextInputAction.next,

                  onSubmitted: (_) {
                    confirmPasswordFocus.requestFocus();
                  },

                  style: GoogleFonts.dmSans(
                    color: colors.onSurface,
                    fontSize: 15,
                  ),

                  decoration: InputDecoration(
                    hintText: "Create a password",
                    hintStyle: GoogleFonts.dmSans(color: mutedText),
                    filled: true,
                    fillColor: colors.surface,

                    suffixIcon: IconButton(
                      onPressed: () {
                          setState(() => isPasswordHidden = !isPasswordHidden);
                        },
                      icon: Icon(
                        isPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: mutedText,
                      ),
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Confirm Password Label
                Text(
                  "Confirm Password",
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // Confirm Password Field
                TextField(
                  controller: confirmPasswordController,
                  focusNode: confirmPasswordFocus,
                  obscureText: isConfirmPasswordHidden,
                  textInputAction: TextInputAction.done,

                  onSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                  },

                  style: GoogleFonts.dmSans(
                    color: colors.onSurface,
                    fontSize: 15,
                  ),

                  decoration: InputDecoration(
                    hintText: "Re-enter your password",
                    hintStyle: GoogleFonts.dmSans(color: mutedText),
                    filled: true,
                    fillColor: colors.surface,

                    suffixIcon: IconButton(
                      onPressed: () {
                          setState(() => isConfirmPasswordHidden = !isConfirmPasswordHidden);
                        },
                      icon: Icon(
                        isConfirmPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: mutedText,
                      ),
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Create Account Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: authController.isLoading.value
                          ? null
                          : () async {
                              FocusScope.of(context).unfocus();

                              final signupRoute = ModalRoute.of(context);
                              final created = await authController.signup(
                                name: nameController.text,
                                email: emailController.text,
                                password: passwordController.text,
                                confirm:
                                    confirmPasswordController.text,
                                role: selectedRole,
                              );
                              if (created && signupRoute?.isCurrent == true) {
                                Get.back();
                                Get.snackbar(
                                  'Account created',
                                  'You can now log in.',
                                );
                              }
                            },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),

                      child: Text(
                        authController.isLoading.value
                            ? "Creating account…"
                            : "Create Account",
                        style: GoogleFonts.sora(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Login Text
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account? ",
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: mutedText,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Get.back();
                        },

                        child: Text(
                          "Login",
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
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
      ),
    );
  }
}
