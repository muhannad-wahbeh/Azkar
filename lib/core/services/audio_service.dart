import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

class AudioService extends GetxService {
  final AudioPlayer _player = AudioPlayer();
  final RxBool isPlaying = false.obs;
  final RxDouble progress = 0.0.obs;
  final Rx<Duration> position = Duration.zero.obs;
  final Rx<Duration> duration = Duration.zero.obs;
  final RxString currentAudioFile = ''.obs;
  final RxString currentTitle = ''.obs;
  final RxDouble speed = 1.0.obs;

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  AudioSession? _session;

  @override
  void onInit() {
    super.onInit();
    _configureSession();
    _bindPlayer();
  }

  Future<void> playAsset(
    String assetPath, {
    String title = '',
  }) async {
    if (assetPath.isEmpty) {
      return;
    }

    try {
      if (currentAudioFile.value == assetPath &&
          _player.playerState.processingState != ProcessingState.completed) {
        await _player.play();
        await _session?.setActive(true);
        return;
      }

      currentAudioFile.value = assetPath;
      currentTitle.value = title;
      await _session?.setActive(true);
      await _player.setAsset(assetPath);
      await _player.setSpeed(speed.value);
      await _player.play();
    } catch (exception) {
      currentAudioFile.value = '';
      currentTitle.value = '';
      Get.snackbar(
        'خطأ في تشغيل الصوت',
        'تعذر تحميل الملف الصوتي.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> pause() async {
    await _player.pause();
    await _session?.setActive(false);
  }

  Future<void> resume() async {
    await _session?.setActive(true);
    await _player.play();
  }

  Future<void> stop() async {
    await _player.stop();
    await _session?.setActive(false);
    currentAudioFile.value = '';
    currentTitle.value = '';
    progress.value = 0;
    position.value = Duration.zero;
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> setPlaybackSpeed(double value) async {
    speed.value = value;
    await _player.setSpeed(value);
  }

  Future<void> _configureSession() async {
    _session = await AudioSession.instance;
    await _session!.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      ),
    );
  }

  void _bindPlayer() {
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
      if (state.processingState == ProcessingState.completed) {
        isPlaying.value = false;
        _session?.setActive(false);
      }
    });
    _positionSubscription = _player.positionStream.listen((value) {
      position.value = value;
      final total = duration.value.inMilliseconds;
      progress.value = total == 0
          ? 0
          : (value.inMilliseconds / total).clamp(0.0, 1.0);
    });
    _durationSubscription = _player.durationStream.listen((value) {
      duration.value = value ?? Duration.zero;
    });
  }

  @override
  void onClose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _player.dispose();
    super.onClose();
  }
}
