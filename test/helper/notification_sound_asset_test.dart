import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_store/helper/alarm_sound_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the new-order alarm sound is bundled with the app and is the bells sound', () async {
    /// AlarmSound plays "notification.wav" from the app's assets (audioplayers adds the assets/ folder)
    final ByteData data = await rootBundle.load('assets/notification.wav');
    expect(data.lengthInBytes, 533612);                                   // the mixkit happy bells file
    expect(String.fromCharCodes(data.buffer.asUint8List(0, 4)), 'RIFF');  // a real wav
    expect(AlarmSound.context, isNotNull);
  });

  test('the old mp3 is gone from the bundle', () async {
    expect(() => rootBundle.load('assets/notification.mp3'), throwsA(anything));
  });
}
