import '../models/status.dart';
import '../services/api_exception.dart';

/// A value that is loading, failed or done: the 3 states of an API call.
class Loadable<T> {
  const Loadable.loading()
      : status = Status.loading,
        data = null,
        error = null;

  const Loadable.done(this.data)
      : status = Status.done,
        error = null;

  const Loadable.failed(this.error)
      : status = Status.error,
        data = null;

  final Status status;
  final T? data;
  final ApiException? error;
}
