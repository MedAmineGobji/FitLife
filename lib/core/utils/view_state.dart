/// État explicite exposé par les providers, à la place de plusieurs booléens.
sealed class ViewState<T> {
  const ViewState();
}

class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();
}

class ViewData<T> extends ViewState<T> {
  const ViewData(this.value);
  final T value;
}

class ViewEmpty<T> extends ViewState<T> {
  const ViewEmpty();
}

class ViewError<T> extends ViewState<T> {
  const ViewError();
}
