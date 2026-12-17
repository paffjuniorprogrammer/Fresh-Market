const _authCallbackLocations = {'reset-password', 'auth-confirmation'};
const _authCallbackParameters = {
  'code',
  'token_hash',
  'access_token',
  'refresh_token',
  'error',
  'error_code',
  'error_description',
};
const _authCallbackTypes = {
  'email',
  'email_change',
  'invite',
  'magiclink',
  'recovery',
  'signup',
};

bool isAuthCallbackUri(Uri uri) {
  if (_authCallbackLocations.contains(uri.host.toLowerCase()) ||
      uri.pathSegments.any(
        (segment) => _authCallbackLocations.contains(segment.toLowerCase()),
      )) {
    return true;
  }

  final queryType = uri.queryParameters['type']?.toLowerCase();
  if (_authCallbackTypes.contains(queryType)) {
    return true;
  }

  if (uri.queryParameters.keys.any(_authCallbackParameters.contains)) {
    return true;
  }

  return uri.fragment.split('&').any((parameter) {
    final separator = parameter.indexOf('=');
    if (separator < 0) {
      return false;
    }

    final name = parameter.substring(0, separator).toLowerCase();
    final value = parameter.substring(separator + 1).toLowerCase();
    return _authCallbackParameters.contains(name) ||
        (name == 'type' && _authCallbackTypes.contains(value));
  });
}
