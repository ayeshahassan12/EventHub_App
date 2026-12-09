import 'package:eventhub/constants/colors.dart';
import 'package:eventhub/controller/authController.dart';
import 'package:eventhub/controller/loginController.dart';
import 'package:eventhub/views/signup.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _OrganizerloginState();
}

class _OrganizerloginState extends State<LoginScreen> {
  final LoginController controller = Get.put(LoginController());
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -65,
              right: -75,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF193A32)
                      : AppColors.sageLight,
                ),
              ),
            ),

            SingleChildScrollView(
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
                      child: Icon(
                        Icons.event,
                        color: colors.primary,
                        size: 30,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Heading
                    Text(
                      "Welcome back!",
                      style: GoogleFonts.sora(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      "Login to continue exploring amazing events.",
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),

                    const SizedBox(height: 32),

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

                    // Email TextField
                    TextField(
                      controller: controller.emailController,
                      focusNode: controller.emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,

                      onSubmitted: (_) {
                        controller.passwordFocus.requestFocus();
                      },

                      style: GoogleFonts.dmSans(
                        color: colors.onSurface,
                        fontSize: 15,
                      ),

                      decoration: InputDecoration(
                        hintText: "Enter your email",
                        hintStyle: GoogleFonts.dmSans(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        filled: true,
                        fillColor: colors.surface,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.dividerColor,
                          ),
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.dividerColor,
                          ),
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

                    // Password TextField
                    Obx(
                      () => TextField(
                        controller: controller.passwordController,
                        focusNode: controller.passwordFocus,
                        obscureText: controller.isPasswordHidden.value,
                        textInputAction: TextInputAction.done,

                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                        },

                        style: GoogleFonts.dmSans(
                          color: colors.onSurface,
                          fontSize: 15,
                        ),

                        decoration: InputDecoration(
                          hintText: "Enter your password",
                          hintStyle: GoogleFonts.dmSans(
                            color: theme.textTheme.bodySmall?.color,
                          ),

                          filled: true,
                          fillColor: colors.surface,

                          suffixIcon: IconButton(
                            onPressed: controller.togglePassword,
                            icon: Icon(
                              controller.isPasswordHidden.value
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.dividerColor,
                            ),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.dividerColor,
                            ),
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
                    ),

                    const SizedBox(height: 8),

                    // Forgot Password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                             Get.toNamed('/ResetPasswordScreen');
                          },
                          child: Text(
                            "Forgot Password?",
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          authController.loginEmailController.text =
                              controller.emailController.text;
                          authController.loginPasswordController.text =
                              controller.passwordController.text;
                          authController.login();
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
                          "Login",
                          style: GoogleFonts.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Don't have an account? Sign up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Get.to(() => SignupScreen());
                          },
                          child: Text(
                            "Sign up",
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
