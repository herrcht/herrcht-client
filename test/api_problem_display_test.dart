import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/models/api_problem.dart';

void main() {
  test('formats unknown API errors with HTTP status, code and detail', () {
    final problem = ApiProblem.fromResponseBody(
      409,
      jsonEncode({
        'status': 409,
        'code': 'PLANET_NAME_CONFLICT',
        'detail': 'The requested name is already in use.',
      }),
    );

    expect(
      problem.displayMessage,
      'HTTP 409 - PLANET_NAME_CONFLICT - The requested name is already in use.',
    );
    expect(problem.toString(), problem.displayMessage);
  });

  test('uses a visible fallback when the response does not include a code', () {
    final problem = ApiProblem.fromResponseBody(
      502,
      jsonEncode({'status': 502, 'detail': 'Upstream service unavailable.'}),
    );

    expect(
      problem.displayMessage,
      'HTTP 502 - UNKNOWN_ERROR - Upstream service unavailable.',
    );
  });

  test('parses server validation details by field', () {
    final problem = ApiProblem.fromResponseBody(
      400,
      jsonEncode({
        'status': 400,
        'code': 'VALIDATION_ERROR',
        'detail': 'Request validation failed.',
        'errors': {'password': 'Password is too short.'},
      }),
    );

    expect(problem.fieldErrors, {'password': 'Password is too short.'});
  });
}
