import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_store/features/html/helper/legal_text_formatter.dart';

void main() {
  test('plain-text privacy policy becomes headings, paragraphs and lists', () {
    const String raw = 'Privacy Policy\r\n\r\nWe care about privacy.\r\n\r\n\r\n---\r\n\r\n'
        'Definitions\r\n\r\nCookie: A small file.\r\n\r\n\r\n---\r\n\r\n'
        'Information We Collect\r\n\r\nWe collect information when you:\r\n\r\nVisit our Service\r\n\r\nRegister an account\r\n\r\n\r\n'
        'Collected data may include:\r\n\r\nName\r\n\r\nEmail\r\n\r\n\r\n---\r\n\r\n'
        'Your Rights\r\n\r\nYou may request to:\r\n\r\n1. Update info\r\n\r\n\r\n2. Delete account\r\n\r\n\r\n\r\nWe may verify you.\r\n\r\n\r\n---';
    final String html = LegalTextFormatter.format(raw);
    expect(html, contains('<h1>Privacy Policy</h1>'));
    expect(html, contains('<p>We care about privacy.</p>'));
    expect(html, contains('<h2>Definitions</h2>'));
    expect(html, contains('<strong>Cookie:</strong> A small file.'));
    expect(html, contains('<ul><li>Visit our Service</li><li>Register an account</li></ul>'));
    expect(html, contains('<p class="lead">Collected data may include:</p><ul><li>Name</li><li>Email</li></ul>'));
    expect(html, contains('<ol><li>Update info</li><li>Delete account</li></ol><p>We may verify you.</p>'));
  });

  test('single-blob terms paragraph is split into numbered sections', () {
    const String raw = '<p>&nbsp;Terms &amp; Conditions &ndash; Sannip 1. Registration &amp; Accounts Customers are required to register. '
        '2. Pricing Sannip ensures prices are right. 3. Order Delivery Orders are delivered the same day. '
        '4. Return &amp; Refund Policy Since products vary, returns differ. Returns need expiry issues. Seals must be intact. Refunds go to bank. ---</p>';
    final String html = LegalTextFormatter.format(raw);
    expect(html, contains('<h1>Terms &amp; Conditions – Sannip</h1>'));
    expect(html, contains('<h2>1. Registration &amp; Accounts</h2><p>Customers are required to register.</p>'));
    expect(html, contains('<h2>2. Pricing</h2><p>Sannip ensures prices are right.</p>'));
    expect(html, contains('<h2>3. Order Delivery</h2>'));
    expect(html, contains('<h2>4. Return &amp; Refund Policy</h2><ul><li>Since products vary'));
    expect(html, isNot(contains('---')));
  });

  test('already structured HTML is left alone', () {
    const String raw = '<h2>Title</h2><p>Body</p>';
    expect(LegalTextFormatter.format(raw), raw);
  });
}
