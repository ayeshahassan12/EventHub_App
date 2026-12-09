import 'package:eventhub/controller/resetController.dart';
import 'package:eventhub/views/loginScreen.dart';
import 'package:eventhub/widgets/page_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum _Step { email, code, reset }

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.initialToken = ''});
  final String initialToken;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  static const String fixedOtp = '123456';
  final api = ResetPasswordController();
  final email = TextEditingController();
  final digits = List.generate(6, (_) => TextEditingController());
  final nodes = List.generate(6, (_) => FocusNode());
  final password = TextEditingController();
  final confirm = TextEditingController();

  late _Step step;
  late String token;
  String message = '';
  bool busy = false;
  int version = 0;

  void readLink() {
    token = ResetPasswordController.readToken(widget.initialToken);
    if (token.isEmpty) {
      token = ResetPasswordController.readToken(Uri.base.toString());
    }
    step = token.isEmpty ? _Step.email : _Step.code;
    message = token.isEmpty && widget.initialToken.isNotEmpty
        ? 'Invalid link. Request a new one.'
        : '';
  }

  @override
  void initState() {
    super.initState();
    readLink();
  }

  @override
  void didUpdateWidget(covariant ResetPasswordScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialToken != oldWidget.initialToken) {
      version++;
      busy = false;
      for (final digit in digits) {
        digit.clear();
      }
      password.clear();
      confirm.clear();
      readLink();
    }
  }

  void showMessage(String text) => setState(() => message = text);

  Future<void> submit() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    if (step == _Step.code) {
      if (digits.map((digit) => digit.text).join() != fixedOtp) {
        showMessage('Invalid OTP');
        return;
      }
      setState(() {
        step = _Step.reset;
        message = '';
      });
      return;
    }
    final sendingLink = step == _Step.email;
    if (sendingLink) {
      if (!GetUtils.isEmail(email.text.trim())) {
        showMessage('Enter a valid email address.');
        return;
      }
    } else {
      if (token.isEmpty) {
        showMessage('Open the reset link from your email to change your account password.');
        return;
      }
      if (password.text.length < 10) {
        showMessage('Use at least 10 characters.');
        return;
      }
      if (password.text != confirm.text) {
        showMessage('Passwords do not match.');
        return;
      }
    }

    final currentVersion = version;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final error = sendingLink
          ? await api.requestLink(email.text.trim())
          : await api.setPassword(token, password.text);
      if (!mounted || currentVersion != version) return;
      if (error != null) {
        showMessage(error);
      } else if (sendingLink) {
        setState(() {
          step = _Step.code;
          message = '';
        });
      } else {
        Get.offAll(() => LoginScreen());
        Get.snackbar('Password updated', 'Log in with your new password.');
      }
    } catch (_) {
      if (mounted && currentVersion == version) {
        showMessage('Connection failed. Please try again.');
      }
    } finally {
      if (mounted && currentVersion == version) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    for (final field in [email, ...digits, password, confirm]) {
      field.dispose();
    }
    for (final node in nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final button = switch (step) {
      _Step.email => 'Send reset link',
      _Step.code => 'Confirm code',
      _Step.reset => 'Reset password',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: PageContent(
          width: 480,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (step == _Step.email)
                TextField(
                  key: const ValueKey('email'),
                  controller: email,
                  enabled: !busy,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email address'),
                  onSubmitted: (_) => submit(),
                ),
              if (step == _Step.code) ...[
                Text('Enter 6-digit code', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (int i = 0; i < 6; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: digits[i],
                          focusNode: nodes[i],
                          autofocus: i == 0,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          onTap: () {
                            digits[i].selection = TextSelection(
                              baseOffset: 0, extentOffset: digits[i].text.length,
                            );
                          },
                          onChanged: (value) {
                            if (value.isEmpty) {
                              if (i > 0) nodes[i - 1].requestFocus();
                              return;
                            }
                            final start = value.length == 6 ? 0 : i;
                            var next = start;
                            for (final digit in value.split('')) {
                              if (next == 6) break;
                              digits[next++].text = digit;
                            }
                            if (next < 6) {
                              nodes[next].requestFocus();
                              digits[next].selection = TextSelection(
                                baseOffset: 0, extentOffset: digits[next].text.length,
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (step == _Step.reset) ...[
                TextField(
                  controller: password,
                  enabled: !busy,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New password',
                    helperText: 'At least 10 characters',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirm,
                  enabled: !busy,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Confirm password'),
                  onSubmitted: (_) => submit(),
                ),
              ],
              if (message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Semantics(liveRegion: true, child: Text(message)),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: busy ? null : submit,
                child: Text(busy ? 'Please wait…' : button),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
