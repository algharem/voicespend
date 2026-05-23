import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:injectable/injectable.dart';
import '../constants/app_constants.dart';
import '../errors/failures.dart';
import '../utils/app_logger.dart';

@injectable
class VoiceService {
  final SpeechToText _speech = SpeechToText();
  VoiceProcessingState _state = VoiceProcessingState.idle;
  final _stateController = StreamController<VoiceProcessingState>.broadcast();
  final _transcriptController = StreamController<String>.broadcast();
  final _finalTranscriptController = StreamController<String>.broadcast();
  final _errorController = StreamController<Failure>.broadcast();

  Stream<VoiceProcessingState> get stateStream => _stateController.stream;
  Stream<String> get transcriptStream => _transcriptController.stream;
  Stream<String> get finalTranscriptStream => _finalTranscriptController.stream;
  Stream<Failure> get errorStream => _errorController.stream;
  VoiceProcessingState get currentState => _state;

  Future<bool> initialize() async {
    _setState(VoiceProcessingState.requestingPermission);

    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      _errorController.add(
          const MicrophonePermissionFailure('Microphone permission denied'));
      _setState(VoiceProcessingState.failed);
      return false;
    }

    _setState(VoiceProcessingState.ready);
    final initialized = await _speech.initialize(
      onError: (error) {
        AppLogger.e('Speech error: ${error.errorMsg}');
        _errorController.add(VoiceRecognitionFailure(
            'Speech recognition error: ${error.errorMsg}'));
        _setState(VoiceProcessingState.failed);
      },
      onStatus: (status) {
        AppLogger.d('Speech status: $status');
        if (status == 'notListening') {
          _setState(VoiceProcessingState.processing);
        }
      },
    );

    if (!initialized) {
      _errorController.add(const VoiceRecognitionFailure(
          'Failed to initialize speech recognition'));
      _setState(VoiceProcessingState.failed);
    }

    return initialized;
  }

  Future<void> startListening({
    required String localeId,
    Duration listenFor = AppConstants.voiceListenTimeout,
    Duration pauseFor = AppConstants.voicePauseTimeout,
    required Null Function(dynamic text) onResult,
  }) async {
    if (_state == VoiceProcessingState.idle) {
      final initialized = await initialize();
      if (!initialized) return;
    }

    _setState(VoiceProcessingState.listening);
    _transcriptController.add('');

    await _speech.listen(
      onResult: (result) {
        _transcriptController.add(result.recognizedWords);
        if (result.finalResult) {
          _finalTranscriptController.add(result.recognizedWords);
          _setState(VoiceProcessingState.processing);
        }
      },
      localeId: 'ar-SA', //localeId,
      listenFor: listenFor,
      pauseFor: pauseFor,
      partialResults: true,
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    _setState(VoiceProcessingState.processing);
  }

  Future<List<LocaleName>> getAvailableLocales() async {
    return await _speech.locales();
  }

  Future<bool> isArabicSupported() async {
    final locales = await _speech.locales();
    return locales.any((locale) =>
        locale.localeId.startsWith('ar') ||
        locale.localeId.contains('ar-') ||
        locale.name.toLowerCase().contains('arabic'));
  }

  String _getLocalForLanguage(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return 'ar-SA'; // Saudi Arabic
      case 'en':
        return 'en_US'; // US English
      default:
        return 'en_US';
    }
  }

  void _setState(VoiceProcessingState state) {
    _state = state;
    _stateController.add(state);
    AppLogger.d('Voice state: $state');
  }

  void updateState(VoiceProcessingState state) {
    _setState(state);
  }

  void dispose() {
    _stateController.close();
    _transcriptController.close();
    _finalTranscriptController.close();
    _errorController.close();
  }
}
