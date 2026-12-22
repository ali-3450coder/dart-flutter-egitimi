import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class LessonPath {
  const LessonPath.home() : lessonId = null, mode = 'short', errorUri = null;
  const LessonPath.detail(int id, this.mode) : lessonId = id, errorUri = null;
  const LessonPath.error(this.errorUri) : lessonId = null, mode = 'short';

  final int? lessonId;
  final String mode;
  final Uri? errorUri;

  bool get isHome => lessonId == null && errorUri == null;
  ValueKey<String> get pageKey => ValueKey(uri.toString());
  Uri get uri =>
      errorUri ??
      (lessonId == null
          ? Uri(path: '/')
          : Uri(path: '/lessons/$lessonId', queryParameters: {'mode': mode}));

  static LessonPath fromUri(Uri uri) {
    try {
      if (uri.hasScheme || uri.hasAuthority || uri.hasFragment) {
        return LessonPath.error(uri);
      }
      final parts = uri.pathSegments;
      final query = uri.queryParametersAll;
      if (uri.path == '/' && query.isEmpty) return const LessonPath.home();
      if (!RegExp(r'^/lessons/[1-3]$').hasMatch(uri.path)) {
        return LessonPath.error(uri);
      }
      if (query.keys.any((key) => key != 'mode')) return LessonPath.error(uri);
      final modes = query['mode'];
      if (modes != null && modes.length != 1) return LessonPath.error(uri);
      final mode = modes?.single ?? 'short';
      if (mode != 'short' && mode != 'full') return LessonPath.error(uri);
      return LessonPath.detail(int.parse(parts[1]), mode);
    } on FormatException {
      return LessonPath.error(uri);
    }
  }
}

class LessonParser extends RouteInformationParser<LessonPath> {
  const LessonParser();
  @override
  Future<LessonPath> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(LessonPath.fromUri(routeInformation.uri));
  @override
  RouteInformation restoreRouteInformation(LessonPath configuration) =>
      RouteInformation(uri: configuration.uri);
}
