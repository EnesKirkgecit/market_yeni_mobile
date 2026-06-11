import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class MarketEmailSender {
  const MarketEmailSender();

  Future<bool> sendCode({
    required String toEmail,
    required String subject,
    required String code,
  }) async {
    final smtpServer = gmail(
      'kirkgecithacienes674@gmail.com',
      'plks euub xcqt sbzv',
    );

    final message = Message()
      ..from = const Address('kirkgecithacienes674@gmail.com', 'MOTUS Market')
      ..recipients.add(toEmail)
      ..subject = subject
      ..text = 'Dogrulama kodunuz: $code';

    try {
      await send(message, smtpServer);
      return true;
    } catch (_) {
      return false;
    }
  }
}
