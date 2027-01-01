bool get canListen => false;

bool get canSpeak => false;

Future<({String? text, String? error})> listen() async =>
    (text: null, error: null);

void speak(String text, void Function() onDone) {}

void stopSpeaking() {}
