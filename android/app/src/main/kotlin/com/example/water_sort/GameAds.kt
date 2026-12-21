package com.games.watersort

import android.app.Activity
import android.content.Context
import android.os.SystemClock
import android.view.View
import android.widget.FrameLayout
import com.google.android.gms.ads.*
import com.google.android.gms.ads.interstitial.*
import com.google.android.gms.ads.rewarded.*
import com.google.android.ump.*
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.*
import io.flutter.plugin.platform.*

class GameAds(private val host: Activity, engine: FlutterEngine) {
    private val consent = UserMessagingPlatform.getConsentInformation(host)
    private var initialized = false
    private var showing = false
    private var banner: Banner? = null
    private val cache = mutableMapOf<String, Any>()
    private val pending = mutableSetOf<String>()
    private val attempts = mutableMapOf<String, Long>()
    private val units = mapOf("hint" to R.string.reward_hint, "coin" to R.string.reward_coin,
        "inter" to R.string.interstitial_level)
    private fun allowed() = initialized && !host.isDestroyed && consent.canRequestAds()

    init {
        engine.platformViewsController.registry.registerViewFactory("water/banner",
            object: PlatformViewFactory(StandardMessageCodec.INSTANCE) {
                override fun create(context: Context, id: Int, args: Any?): PlatformView =
                    Banner(context).also { banner = it; it.load() }
            })
        MethodChannel(engine.dartExecutor.binaryMessenger, "water/ads").setMethodCallHandler { call, result ->
            when (call.method) {
                "privacyRequired" -> result.success(consent.privacyOptionsRequirementStatus ==
                    ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED)
                "start" -> {
                    // Mixed audience: apply child-safe settings before requesting ads.
                    MobileAds.setRequestConfiguration(MobileAds.getRequestConfiguration().toBuilder()
                        .setTagForChildDirectedTreatment(RequestConfiguration.TAG_FOR_CHILD_DIRECTED_TREATMENT_TRUE)
                        .setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_G)
                        .build())
                    consent.requestConsentInfoUpdate(host, ConsentRequestParameters.Builder().build(), {
                        UserMessagingPlatform.loadAndShowConsentFormIfRequired(host) { prepare() }
                    }, { prepare() })
                    result.success(true)
                }
                "privacy" -> UserMessagingPlatform.showPrivacyOptionsForm(host) { error ->
                    cache.clear()
                    banner?.reset()
                    prepare()
                    result.success(error == null)
                }
                in units.keys -> show(call.method, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun prepare() {
        if (!consent.canRequestAds() || host.isDestroyed) return
        if (!initialized) {
            MobileAds.initialize(host) {
                host.runOnUiThread { initialized = true; prepare() }
            }
            return
        }
        banner?.load()
        units.keys.forEach { load(it) }
    }

    inner class Banner(context: Context): PlatformView {
        private val frame = FrameLayout(context)
        private var view: AdView? = null
        override fun getView(): View = frame
        fun load() {
            if (!allowed() || view != null) return
            val ad = AdView(host)
            view = ad
            ad.setAdSize(AdSize.BANNER)
            ad.adUnitId = host.getString(R.string.banner_menu)
            frame.addView(ad)
            ad.loadAd(AdRequest.Builder().build())
        }
        fun reset() { frame.removeAllViews(); view?.destroy(); view = null }
        override fun dispose() { reset(); if (banner === this) banner = null }
    }

    private fun load(key: String) {
        if (!allowed() || key in pending) return
        val now = SystemClock.elapsedRealtime()
        val age = now - (attempts[key] ?: -3600000L)
        if (age < 15000 || (key in cache && age < 3300000)) return
        cache.remove(key)
        pending.add(key)
        attempts[key] = now
        val id = host.getString(units.getValue(key))
        val request = AdRequest.Builder().build()
        fun done(ad: Any?) {
            pending.remove(key)
            if (ad != null && allowed()) cache[key] = ad
        }
        if (key == "inter") {
            InterstitialAd.load(host,id,request,object: InterstitialAdLoadCallback() {
                override fun onAdLoaded(ad: InterstitialAd) = done(ad)
                override fun onAdFailedToLoad(error: LoadAdError) = done(null)
            })
        } else {
            RewardedAd.load(host,id,request,object: RewardedAdLoadCallback() {
                override fun onAdLoaded(ad: RewardedAd) = done(ad)
                override fun onAdFailedToLoad(error: LoadAdError) = done(null)
            })
        }
    }

    private fun show(key: String, result: MethodChannel.Result) {
        if (showing || !allowed() || host.isFinishing) { result.success(false); return }
        load(key)
        val ad = cache.remove(key)
        if (ad == null) { result.success(false); return }
        showing = true
        attempts.remove(key)
        var earned = false
        fun finish(ok: Boolean) {
            showing = false
            result.success(ok)
            load(key)
        }
        val callback = object: FullScreenContentCallback() {
            override fun onAdDismissedFullScreenContent() = finish(key == "inter" || earned)
            override fun onAdFailedToShowFullScreenContent(error: AdError) = finish(false)
        }
        when (ad) {
            is InterstitialAd -> { ad.fullScreenContentCallback = callback; ad.show(host) }
            is RewardedAd -> { ad.fullScreenContentCallback = callback; ad.show(host) { earned = true } }
        }
    }
}
