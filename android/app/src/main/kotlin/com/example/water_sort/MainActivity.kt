package com.games.watersort

import android.content.Intent
import android.net.Uri
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.install.model.UpdateAvailability
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var gameAds: GameAds? = null
    private val handler = Handler(Looper.getMainLooper())
    private val attrs = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).build()
    private val pool = SoundPool.Builder().setMaxStreams(1).setAudioAttributes(attrs).build()
    private val sounds = mutableMapOf<String, Int>()
    private val player = MediaPlayer()
    private var ready = false
    private var active = false
    private var music = false
    private var effects = true
    private var playingLevel = false
    private var level = 0f
    private var effect = ""
    private var stream = 0

    // Smooth gain changes without restarting the music loop.
    private val fade = object : Runnable {
        override fun run() {
            if (!ready || !active || !music) return
            val target = when {
                effect == "complete" || effect == "win" || effect == "pour" -> .10f
                playingLevel -> .24f
                else -> .86f
            }
            level += (target - level).coerceIn(-.045f, .025f)
            player.setVolume(level, level)
            if (kotlin.math.abs(target - level) > .001f) handler.postDelayed(this, 20)
        }
    }

    private fun syncMusic() {
        handler.removeCallbacks(fade)
        if (!ready) return
        if (active && music) {
            fade.run()
            if (!player.isPlaying) player.start()
        } else {
            if (player.isPlaying) player.pause()
            level = 0f
        }
    }

    private val finish = Runnable {
        effect = ""
        stream = 0
        syncMusic()
    }

    private fun stopEffect() {
        handler.removeCallbacks(finish)
        if (stream != 0) pool.stop(stream)
        stream = 0
        effect = ""
    }

    private fun play(name: String) {
        if (!active || !effects) return
        val id = sounds[name] ?: return
        stopEffect()
        val gain = when (name) {
            "tap" -> .45f
            "pour" -> .73f
            else -> .81f
        }
        stream = pool.play(id, gain, gain, 1, 0, 1f)
        if (stream != 0) {
            effect = name
            handler.postDelayed(finish, when (name) {
                "pour" -> 2520L
                "win" -> 1400L
                "complete" -> 672L
                else -> 500L
            })
        }
        syncMusic()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        gameAds = GameAds(this, engine)
        val updates = AppUpdateManagerFactory.create(this)
        MethodChannel(engine.dartExecutor.binaryMessenger, "water/updates").setMethodCallHandler { call, result ->
            when (call.method) {
                "check" -> updates.appUpdateInfo.addOnSuccessListener { info ->
                    result.success(when (info.updateAvailability()) {
                        UpdateAvailability.UPDATE_AVAILABLE, UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS -> true
                        UpdateAvailability.UPDATE_NOT_AVAILABLE -> false
                        else -> null
                    })
                }.addOnFailureListener { result.success(null) }
                "open" -> {
                    val link = Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$packageName"))
                    val opened = runCatching { startActivity(link.setPackage("com.android.vending")) }
                        .recoverCatching { startActivity(link.setPackage(null)) }.isSuccess
                    result.success(opened)
                }
                else -> result.notImplemented()
            }
        }
        val folder = "flutter_assets/assets/audio/"
        for (file in listOf("click.wav", "tuang.mp3", "tabungselesai.mp3", "win.wav")) {
            try {
                assets.openFd(folder + file).use {
                    val name = when (file) {
                        "click.wav" -> "tap"
                        "tuang.mp3" -> "pour"
                        "tabungselesai.mp3" -> "complete"
                        else -> file.substringBefore('.')
                    }
                    sounds[name] = pool.load(it, 1)
                }
            } catch (e: java.io.IOException) {
                Log.w("WaterSort", "Audio unavailable: $file", e)
            }
        }
        try {
            player.setAudioAttributes(attrs)
            assets.openFd(folder + "musikwatersort.mp3").use {
                player.setDataSource(it.fileDescriptor, it.startOffset, it.length)
            }
            player.isLooping = true
            player.setVolume(0f, 0f)
            player.setOnPreparedListener { ready = true; syncMusic() }
            player.setOnErrorListener { _, _, _ -> ready = false; true }
            player.prepareAsync()
        } catch (e: java.io.IOException) {
            Log.w("WaterSort", "Music unavailable", e)
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "water_sort/audio")
            .setMethodCallHandler { call, result ->
                val enabled = call.arguments == true
                when (call.method) {
                    "music" -> music = enabled
                    "effects" -> {
                        effects = enabled
                        if (!effects) stopEffect()
                    }
                    "playing" -> {
                        if (playingLevel != enabled && effect != "tap") stopEffect()
                        playingLevel = enabled
                    }
                    else -> {
                        play(call.method)
                        result.success(null)
                        return@setMethodCallHandler
                    }
                }
                syncMusic()
                result.success(null)
            }
    }

    override fun onResume() {
        super.onResume()
        gameAds?.resume()
        active = true
        syncMusic()
    }

    override fun onPause() {
        gameAds?.pause()
        active = false
        stopEffect()
        syncMusic()
        super.onPause()
    }

    override fun onDestroy() {
        gameAds?.dispose()
        handler.removeCallbacksAndMessages(null)
        ready = false
        player.release()
        pool.release()
        super.onDestroy()
    }
}
