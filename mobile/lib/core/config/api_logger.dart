import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor hiển thị Request / Response / Error dạng ô trong terminal.
class ApiLogger extends Interceptor {
  static const int _width = 68;
  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['_startTime'] = DateTime.now();

    _printBox(
      title: 'REQUEST',
      sections: [
        [
          'Method : ${options.method}',
          'URL    : ${options.uri}',
        ],
        if (options.headers.isNotEmpty)
          [
            'Headers:',
            ...options.headers.entries.map((e) {
              final value = e.key.toLowerCase() == 'authorization'
                  ? 'Bearer ***'
                  : e.value;
              return '  ${e.key}: $value';
            }),
          ],
        if (options.queryParameters.isNotEmpty)
          [
            'Query Params:',
            ...options.queryParameters.entries
                .map((e) => '  ${e.key}: ${e.value}'),
          ],
        if (options.data != null)
          [
            'Body:',
            ..._formatBody(options.data),
          ],
      ],
    );

    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final req = response.requestOptions;
    final status =
        '${response.statusCode ?? ''} ${response.statusMessage ?? ''}'.trim();

    _printBox(
      title: 'RESPONSE',
      sections: [
        [
          'Status   : $status',
          'Method   : ${req.method}',
          'URL      : ${req.uri}',
          'Duration : ${_durationText(req)}',
        ],
        if (!response.headers.isEmpty)
          [
            'Headers:',
            ...response.headers.map.entries
                .map((e) => '  ${e.key}: ${e.value.join(', ')}'),
          ],
        [
          'Body:',
          ..._formatBody(response.data),
        ],
      ],
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final req = err.requestOptions;
    final status = err.response?.statusCode?.toString() ?? 'N/A';

    _printBox(
      title: 'ERROR',
      sections: [
        [
          'Type     : ${err.type}',
          'Status   : $status',
          'Method   : ${req.method}',
          'URL      : ${req.uri}',
          'Duration : ${_durationText(req)}',
          if (err.message != null) 'Message  : ${err.message}',
        ],
        if (err.response?.data != null && err.response!.data.toString().isNotEmpty)
          [
            'Body:',
            ..._formatBody(err.response?.data),
          ],
      ],
    );

    handler.next(err);
  }

  String _durationText(RequestOptions req) {
    final start = req.extra['_startTime'];
    if (start is DateTime) {
      return '${DateTime.now().difference(start).inMilliseconds} ms';
    }
    return 'N/A';
  }

  List<String> _formatBody(dynamic data) {
    if (data == null) return ['  (empty)'];
    String text;
    try {
      text = data is String ? data : _encoder.convert(data);
    } catch (_) {
      text = data.toString();
    }
    return text.split('\n').map((line) => '  $line').toList();
  }

  void _printBox({
    required String title,
    required List<List<String>> sections,
  }) {
    final inner = _width - 2;
    final label = ' $title ';
    final leftPad = (inner - label.length) ~/ 2;
    final rightPad = inner - label.length - leftPad;

    debugPrint('┌${'─' * leftPad}$label${'─' * rightPad}┐');
    for (var i = 0; i < sections.length; i++) {
      if (i > 0) {
        debugPrint('├${'─' * inner}┤');
      }
      for (final line in sections[i]) {
        for (final wrapped in _wrapLine(line, inner - 2)) {
          debugPrint('│ ${wrapped.padRight(inner - 2)} │');
        }
      }
    }
    debugPrint('└${'─' * inner}┘');
  }

  List<String> _wrapLine(String line, int maxWidth) {
    final result = <String>[];
    for (final part in line.split('\n')) {
      if (part.isEmpty) {
        result.add('');
        continue;
      }
      for (var i = 0; i < part.length; i += maxWidth) {
        final end = (i + maxWidth < part.length) ? i + maxWidth : part.length;
        result.add(part.substring(i, end));
      }
    }
    return result;
  }
}
