import 'dart:js_interop';

@JS('waterSortAudio')
external void _play(JSString action, JSBoolean? enabled);

const audio = BrowserAudio();

class BrowserAudio {
  const BrowserAudio();

  void invokeMethod<T>(String action, [bool? enabled]) {
    _play(action.toJS, enabled?.toJS);
  }
}
