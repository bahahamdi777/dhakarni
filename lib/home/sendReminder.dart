import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:mailer/smtp_server/gmail.dart';

Future<void> sendReminderEmailToUser(String email, String title, String note, String username) async {

  final sender = 'adhakarni@gmail.com';
  final password = 'sbpbvgdqgvlsnwil';
  final smtpServer = SmtpServer(
    'smtp.gmail.com',
    username: sender,
    password: password,
    port: 465,
    ssl: true,
    ignoreBadCertificate: true,
  );

  final message = Message()
    ..from = Address(sender, 'DHAKARNI ')
    ..recipients.add(email)
    ..subject = 'Reminder Notification: $title'
    ..text = '''
Dear $username,

We’re sending this notification regarding your upcoming reminder.

Title: $title
Note: $note

This reminder has been successfully scheduled as part of your subscription.
If you need assistance, feel free to reach out to our support team.

Thank you for choosing our service.
– DHAKARNI Team
''';

  try {
    final sendReport = await send(message, smtpServer);
    print('Email sent: $sendReport');
  } on MailerException catch (e) {
    print('Email sending failed.');
    for (var p in e.problems) {
      print('Problem: ${p.code}: ${p.msg}');
    }
  }
}
