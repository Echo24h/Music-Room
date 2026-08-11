import 'package:test/test.dart';

// Import test files using aliases
import 'syntax_test.dart' as syntax_test;
import 'input_files_test.dart' as input_tests;
import 'output_files_test.dart' as output_tests;

void main() {
  group('All Plugin Tests', () {
    syntax_test.main();
    input_tests.main();
 //   output_tests.main();
    // other_feature_test.main();
  });
}