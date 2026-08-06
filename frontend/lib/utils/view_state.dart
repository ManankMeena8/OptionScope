/// Shared async UI states for screens and providers.
enum ViewState {
  initial,
  loading,
  empty,
  error,
  ready,
}

extension ViewStateX on ViewState {
  bool get isLoading => this == ViewState.loading;
  bool get hasError => this == ViewState.error;
  bool get isEmpty => this == ViewState.empty;
  bool get isReady => this == ViewState.ready;
}
