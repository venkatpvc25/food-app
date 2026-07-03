import 'dart:async';

class NotificationRefreshBus {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void refresh() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  Future<void> close() async {
    await _controller.close();
  }
}
