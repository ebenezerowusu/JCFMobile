package org.jancosmicfoundation.jcf_mobile

import com.ryanheise.audioservice.AudioServiceActivity

// AudioServiceActivity (a FlutterActivity) shares one Flutter engine with
// audio_service, which just_audio_background uses for background playback
// and the lock-screen controls.
class MainActivity : AudioServiceActivity()
