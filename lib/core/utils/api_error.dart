import '../../data/tmdb_api.dart';

/// Maps an API failure to a string-table key so screens can translate it.
String apiErrorKey(Object error) {
  if (error is ApiException) {
    return switch (error.failure) {
      ApiFailure.noKey => 'error_api_key',
      ApiFailure.network => 'error_no_connection',
      ApiFailure.timeout => 'error_timeout',
      ApiFailure.notFound => 'error_not_found',
      ApiFailure.server => 'error_server',
      ApiFailure.parse => 'error_generic',
    };
  }
  return 'error_generic';
}
