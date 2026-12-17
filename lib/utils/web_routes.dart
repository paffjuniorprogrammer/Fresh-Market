enum WebRoute { home, login, signup }

WebRoute webRouteForUri(Uri uri) {
  final path = uri.path.toLowerCase();
  final normalizedPath = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  final route = normalizedPath == '/'
      ? uri.fragment.toLowerCase()
      : normalizedPath;

  if (route == '/login') {
    return WebRoute.login;
  }
  if (route == '/signup' || route == '/register') {
    return WebRoute.signup;
  }
  return WebRoute.home;
}
