import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements HttpClient {}

class MockHttpClientRequest extends Mock implements HttpClientRequest {}

class MockHttpClientResponse extends Mock implements HttpClientResponse {}

class MockHttpHeaders extends Mock implements HttpHeaders {}

class TestHttpOverrides extends HttpOverrides {
  final HttpClient client;
  TestHttpOverrides(this.client);

  @override
  HttpClient createHttpClient(SecurityContext? context) => client;
}

// Top-level function for testing requestBodyBuilder
String testRequestBodyBuilder(List<String> logs) {
  return jsonEncode({'data': logs});
}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('http://example.com'));
  });

  group('RemoteLoggerWorker', () {
    late MockHttpClient mockClient;
    late MockHttpClientRequest mockRequest;
    late MockHttpClientResponse mockResponse;
    late MockHttpHeaders mockHeaders;

    setUp(() {
      mockClient = MockHttpClient();
      mockRequest = MockHttpClientRequest();
      mockResponse = MockHttpClientResponse();
      mockHeaders = MockHttpHeaders();

      when(
        () => mockClient.postUrl(any()),
      ).thenAnswer((_) async => mockRequest);
      when(() => mockRequest.headers).thenReturn(mockHeaders);
      when(() => mockRequest.close()).thenAnswer((_) async => mockResponse);
      when(() => mockResponse.drain()).thenAnswer((_) async => null);
      when(() => mockHeaders.add(any(), any())).thenReturn(null);
      when(() => mockHeaders.contentType = any()).thenAnswer((_) => null);
      when(() => mockRequest.write(any())).thenReturn(null);
    });

    test('buffers logs and flushes on batch size', () async {
      await HttpOverrides.runZoned(() async {
        final worker = RemoteLoggerWorker(
          serverUrl: 'http://example.com',
          batchSize: 3,
          flushInterval: const Duration(seconds: 10),
        );

        worker.log('log1');
        worker.log('log2');

        // Should not have sent yet
        verifyNever(() => mockClient.postUrl(any()));

        worker.log('log3');

        // Allow async flush to complete
        await Future.delayed(Duration.zero);

        verify(
          () => mockClient.postUrl(Uri.parse('http://example.com')),
        ).called(1);
        verify(() => mockRequest.write('[log1,log2,log3]')).called(1);

        worker.dispose();
      }, createHttpClient: (_) => mockClient);
    });

    test('flushes on interval', () async {
      await HttpOverrides.runZoned(() async {
        final worker = RemoteLoggerWorker(
          serverUrl: 'http://example.com',
          batchSize: 10,
          flushInterval: const Duration(milliseconds: 100),
        );

        worker.log('log1');

        // Should not have sent yet
        verifyNever(() => mockClient.postUrl(any()));

        // Wait for interval
        await Future.delayed(const Duration(milliseconds: 150));

        verify(
          () => mockClient.postUrl(Uri.parse('http://example.com')),
        ).called(1);
        verify(() => mockRequest.write('[log1]')).called(1);

        worker.dispose();
      }, createHttpClient: (_) => mockClient);
    });

    test('sends custom headers', () async {
      await HttpOverrides.runZoned(() async {
        final worker = RemoteLoggerWorker(
          serverUrl: 'http://example.com',
          headers: {'Authorization': 'Bearer token'},
          batchSize: 1,
        );

        worker.log('log1');
        await Future.delayed(Duration.zero);

        verify(
          () => mockHeaders.add('Authorization', 'Bearer token'),
        ).called(1);

        worker.dispose();
      }, createHttpClient: (_) => mockClient);
    });

    test('uses custom request body builder', () async {
      await HttpOverrides.runZoned(() async {
        final worker = RemoteLoggerWorker(
          serverUrl: 'http://example.com',
          batchSize: 1,
          requestBodyBuilder: testRequestBodyBuilder,
        );

        worker.log('log1');
        await Future.delayed(Duration.zero);

        verify(() => mockRequest.write('{"data":["log1"]}')).called(1);

        worker.dispose();
      }, createHttpClient: (_) => mockClient);
    });
  });
}
