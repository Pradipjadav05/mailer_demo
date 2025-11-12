import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: <String>[
    'email',
    'profile',
    'https://www.googleapis.com/auth/gmail.send',
  ],
);



class GmailSendDemo extends StatefulWidget {
  const GmailSendDemo({super.key});

  @override
  State<GmailSendDemo> createState() => _GmailSendDemoState();
}

class _GmailSendDemoState extends State<GmailSendDemo> {
  GoogleSignInAccount? _currentUser;
  String _status = 'Idle';

  @override
  void initState() {
    super.initState();
    _googleSignIn.onCurrentUserChanged.listen((account) {
      setState(() => _currentUser = account);
    });
    // try silently:
    _googleSignIn.signInSilently();
  }

  Future<void> _handleSignIn() async {
    try {
      setState(() => _status = 'Signing in...');
      await _googleSignIn.signIn();
      setState(() => _status = 'Signed in as ${_googleSignIn.currentUser?.email}');
    } catch (e) {
      debugPrint('Sign-in error: $e');
      // setState(() => _status = 'Sign-in error: $e');
    }
  }

  Future<void> _handleSignOut() => _googleSignIn.disconnect();

  /// Build a raw RFC 2822 email string.
  String _createRawMessage({
    required String from,
    required String to,
    required String subject,
    required String bodyHtml,
    String bodyPlain = '',
  }) {
    final dateStr = DateFormat('EEE, dd MMM yyyy HH:mm:ss +0000').format(DateTime.now().toUtc());
    final raw = StringBuffer()
      ..writeln('From: $from')
      ..writeln('To: $to')
      ..writeln('Subject: $subject')
      ..writeln('Date: $dateStr')
      ..writeln('MIME-Version: 1.0')
      ..writeln('Content-Type: text/html; charset="UTF-8"')
      ..writeln('Content-Transfer-Encoding: 7bit')
      ..writeln()
      ..writeln(bodyHtml);
    return raw.toString();
  }

  /// Encode raw RFC 2822 message into base64url string as required by Gmail API.
  String _toBase64Url(String rawMessage) {
    final bytes = utf8.encode(rawMessage);
    final b64 = base64UrlEncode(bytes); // URL-safe base64
    // Gmail often accepts with padding removed:
    return b64.replaceAll('=', '');
  }

  Future<void> _sendEmail() async {
    final account = _googleSignIn.currentUser;
    if (account == null) {
      setState(() => _status = 'Not signed in');
      return;
    }

    setState(() => _status = 'Getting auth token...');
    final auth = await account.authentication;
    final accessToken = auth.accessToken;
    if (accessToken == null) {
      setState(() => _status = 'Failed to get access token');
      return;
    }

    final from = account.email; // send FROM the signed-in user
    final to = 'pjadav669@rku.ac.in'; // change this
    final subject = 'Hello from Flutter (Gmail API) ${DateTime.now()}';
    final htmlBody = '<h3>Hi!</h3><p>This email was sent using Gmail API + OAuth2.</p>';

    final raw = _createRawMessage(
      from: from,
      to: to,
      subject: subject,
      bodyHtml: htmlBody,
    );

    final rawBase64 = _toBase64Url(raw);

    final url = Uri.parse('https://gmail.googleapis.com/gmail/v1/users/me/messages/send');

    setState(() => _status = 'Sending email...');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'raw': rawBase64}),
    );

    if (response.statusCode == 200) {
      setState(() => _status = 'Email sent ✅');
    } else {
      setState(() => _status = 'Send failed (${response.statusCode}): ${response.body}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = _currentUser != null;
    print(_status);
    return Scaffold(
      appBar: AppBar(title: const Text('Gmail API Send Demo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text('Status: $_status'),
              const SizedBox(height: 12),
              if (!signedIn)
                ElevatedButton(onPressed: _handleSignIn, child: const Text('Sign in with Google'))
              else ...[
                Text('Signed in as: ${_currentUser!.email}'),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _sendEmail, child: const Text('Send Email')),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _handleSignOut, child: const Text('Sign out')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
