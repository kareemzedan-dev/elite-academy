import 'package:elite_academy/core/error/api_message_localizer.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/api_error_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('toErrorLocKey', () {
    test('maps auth backend phrases', () {
      expect(
        toErrorLocKey('Invalid email or password'),
        'error_unauthorized',
      );
      expect(toErrorLocKey('EMAIL_EXISTS'), 'error_email_exists');
      expect(toErrorLocKey('"email" is required'), 'validation_required');
      expect(
        toErrorLocKey('"email" must be a valid email'),
        'validation_email',
      );
      expect(
        toErrorLocKey(
          'You must be enrolled in this course to message its instructor',
        ),
        'chat_instructor_enroll_required',
      );
    });
  });

  group('ApiErrorParser', () {
    test('parses nested message and field errors', () {
      final failure = ApiErrorParser.fromResponse(
        statusCode: 400,
        data: {
          'message': 'Validation failed',
          'errors': [
            {'field': 'body.email', 'message': '"email" is required'},
          ],
        },
      );
      expect(failure, isA<ValidationFailure>());
      final fields = (failure as ValidationFailure).fieldErrors;
      expect(fields['email'], 'validation_required');
      // Stored as a loc key; UI should still name the field.
    });

    test('maps 401 credentials to unauthorized key', () {
      final failure = ApiErrorParser.fromResponse(
        statusCode: 401,
        data: {'message': 'Invalid email or password'},
      );
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'error_unauthorized');
    });

    test('maps 403 instructor enrollment chat message', () {
      final failure = ApiErrorParser.fromResponse(
        statusCode: 403,
        data: {
          'message':
              'You must be enrolled in this course to message its instructor',
        },
      );
      expect(failure, isA<ForbiddenFailure>());
      expect(failure.message, 'chat_instructor_enroll_required');
    });
  });
}
