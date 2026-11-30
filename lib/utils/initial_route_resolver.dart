import 'package:flutter/foundation.dart';
import 'initial_route_resolver_stub.dart'
    if (dart.library.js_interop) 'initial_route_resolver_web.dart';

String getInitialAppRoute() {
  if (kIsWeb) {
    return getWebInitialRoute();
  }
  return '/splash';
}
