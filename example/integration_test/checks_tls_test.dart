import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/checks.dart';

/// checks/checks_tls.txt: HTTPS with certificate checks on, off and by
/// default, against example.com and badssl.com's broken certificates. They
/// need the network, and expired.badssl.com sometimes drops connections, so a
/// check that differs from `expected/<variant>-<platform>.txt` is retried
/// twice.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TLS checks give their expected results', (tester) async {
    final paths = await CheckPaths.prepare();
    final expected = await loadExpected();
    final unexpected = <String>[];
    for (final check in await loadChecks('checks_tls.txt')) {
      final want = expected?[check.name];
      late CheckResult result;
      for (var attempt = 1; attempt <= 3; attempt++) {
        result = await runCheck(check, paths);
        if (result.passed == want) break;
      }
      // ignore: avoid_print
      print(
        'FFKCHECK ${check.name}: ${result.passed ? 'PASS' : 'FAIL'}'
        ' rc=${result.returnCode}',
      );
      if (result.passed != want) {
        unexpected.add(
          '${check.name}: ${result.passed ? 'PASS' : 'FAIL'}, '
          'expected ${want == null
              ? 'nothing'
              : want
              ? 'PASS'
              : 'FAIL'}\n'
          '${result.tail}',
        );
      }
    }
    expect(unexpected, isEmpty, reason: unexpected.join('\n\n'));
  });
}
