import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class MailerDemoExample extends StatefulWidget {
  const MailerDemoExample({super.key});

  @override
  State<MailerDemoExample> createState() => _MailerDemoExampleState();
}

class _MailerDemoExampleState extends State<MailerDemoExample> {
  String username = '<username>';
  String password = 'cwnh mfec wvsi alci';
  String to = '<receiver_gmail>';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Mailer Demo")),
      body: Column(
        children: [
          ElevatedButton(
              onPressed: () async {
                debugPrint("send mail");
                await sendMail();
              },
              child: Text("Send Mail"),
          ),
        ],
      ),
    );
  }

/*  Future<void> sendMail() async {
    String username = 'username';
    String password = 'password';
    // String token = "";

    final smtpServer = gmail(username, password);
    // final smtpServer = gmailSaslXoauth2(username, token);

    final message = Message()
      ..from = Address(username, 'Pradip Jadav')
      ..recipients.add('recipients_gmail')
      ..subject = 'Test Dart Mailer library :: 😀 :: ${DateTime.now()}'
      ..text = 'This is the plain text.\nThis is line 2 of the text part.';

    try {
      final sendReport = await send(message, smtpServer);
      debugPrint('Message sent: $sendReport');
    } on MailerException catch (e) {
      debugPrint('Message not sent.$e');
      for (var p in e.problems) {
        debugPrint('Problem: ${p.code}: ${p.msg}');
      }
    }
  }*/

  Future<void> sendMail() async {

    // 1. Configure the SMTP Server
    // Example for Gmail: smtp.gmail.com, port 587 (or 465 for SSL)
    final SmtpServer smtpServer = SmtpServer('smtp.gmail.com',
      port: 587, // Use 587 for TLS, 465 for SSL
      username: username,
      password: password,
      // You can explicitly set the security layer, optional for 587/465
      // ssl: false,
      // allowInsecure: true
    );

    // 2. Create the Email Message
    final message = Message()
      ..from = Address(username, "Pradip Jadav") // Sender's display name
      ..recipients.add(to) // Recipient's address
    // Optionally add CC/BCC
    // ..ccRecipients.add('cc@example.com')
    // ..bccRecipients.add('bcc@example.com')
      ..subject = 'Hello from Flutter (via Mailer package)! 🚀'
      ..text = 'This is the plain text body of the email.' // Plain text version
      ..html = '<h1>HTML body of the email</h1><p>This is **rich** content.</p>'; // HTML version

    // 3. Send the Mail
    try {
      print('Attempting to send email...');
      final sendReport = await send(message, smtpServer);
      print('✅ Message sent successfully.');
      print('Report: $sendReport');
    } on MailerException catch (e) {
      print('❌ Error occurred while sending email: $e');
      for (var p in e.problems) {
        print('Problem: ${p.code}: ${p.msg}');
      }
    } catch (e) {
      print('An unexpected error occurred: $e');
    }
  }
}
