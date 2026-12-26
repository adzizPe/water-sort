package com.games.watersort

import android.app.Activity
import android.content.Context
import android.os.SystemClock
import android.os.Handler
import android.os.Looper
import android.util.Log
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
    private var initializing = false
    private var active = true
    private var started = false
    private var requesting = false
    private var generation = 0
    private val handler = Handler(Looper.getMainLooper())
    private val failures = mutableMapOf<String,Int>()
    private val retryAt = mutableMapOf<String,Long>()
    private val errors = mutableMapOf<String,Int>()
    private val retry = Runnable { prepare() }

    private fun loadFailed(key: String, error: LoadAdError) {
        Log.w("WaterAds", "$key load: ${error.message}")
        failed(key, error.code, error.domain)
    }
    private fun failed(key: String, code: Int, domain: String) {
        Log.w("WaterAds", "$key failed domain=$domain code=$code")
        errors[key] = code
        val count = minOf(5,(failures[key] ?: 0)+1)
        failures[key] = count
        val delay = 15000L shl (count-1)
        retryAt[key] = SystemClock.elapsedRealtime()+delay
        if(active && !host.isDestroyed) handler.postDelayed(retry,delay)
    }
    private fun ready(key:String) = SystemClock.elapsedRealtime() >= (retryAt[key] ?: 0L)
    private fun success(key:String) {
        failures.remove(key)
        errors.remove(key)
        retryAt.remove(key)
    }
    fun pause(){ active=false; handler.removeCallbacks(retry) }
    fun resume(){
        active=true
        if(!started)return
        prepare()
        retryAt.values.filter { it>SystemClock.elapsedRealtime() }.distinct().forEach {
            handler.postDelayed(retry,maxOf(1L,it-SystemClock.elapsedRealtime()))
        }
    }
    fun dispose(){pause(); generation++; cache.clear(); banner?.reset()}
    private fun requestConsent(){
        if(requesting || !ready("consent")) return
        requesting=true
        fun finished(error:FormError?){
            requesting=false
            if(host.isDestroyed)return
            if(error!=null || !consent.canRequestAds()) failed("consent",error?.errorCode ?: -1,"UMP")
            else success("consent")
            if(consent.canRequestAds())prepare()
        }
        consent.requestConsentInfoUpdate(host,ConsentRequestParameters.Builder().build(),{
            if(!host.isDestroyed)UserMessagingPlatform.loadAndShowConsentFormIfRequired(host){finished(it)}
        },{finished(it)})
    }
    private var showing = false
    private var banner: Banner? = null
    private val cache = mutableMapOf<String, Any>()
    private val pending = mutableSetOf<String>()
    private val attempts = mutableMapOf<String, Long>()
    private val units = mapOf("hint" to R.string.reward_hint, "coin" to R.string.reward_coin,
        "inter" to R.string.interstitial_level)
    private fun allowed() = active && initialized && !host.isDestroyed && consent.canRequestAds()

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
                    started=true
                    requestConsent()
                    result.success(true)
                }
                "privacy" -> UserMessagingPlatform.showPrivacyOptionsForm(host) { error ->
                    generation++
                    cache.clear()
                    pending.clear()
                    attempts.clear()
                    retryAt.clear()
                    errors.clear()
                    failures.clear()
                    banner?.reset()
                    prepare()
                    result.success(error == null)
                }
                "status" -> {
                    val key=call.arguments as? String ?: ""
                    if(key in units && allowed()) load(key)
                    result.success(when {
                        !active || showing -> "busy"
                        !consent.canRequestAds() && !requesting -> "consent"
                        !allowed() || key in pending -> "loading"
                        key in cache -> "ready"
                        errors[key]==2 -> "network"
                        errors[key]==AdRequest.ERROR_CODE_NO_FILL || errors[key]==AdRequest.ERROR_CODE_MEDIATION_NO_FILL -> "empty"
                        else -> "failed"
                    })
                }
                in units.keys -> show(call.method, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun prepare() {
        if (!started || !active || host.isDestroyed || host.isFinishing || initializing || requesting) return
        if (!consent.canRequestAds()) { requestConsent(); return }
        if (!initialized) {
            initializing=true
            MobileAds.initialize(host) {
                host.runOnUiThread { initializing=false; initialized = true; prepare() }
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
            if (!allowed() || view != null || !ready("banner")) return
            val ad = AdView(host)
            view = ad
            ad.setAdSize(AdSize.BANNER)
            ad.adUnitId = host.getString(R.string.banner_menu)
            ad.adListener=object: AdListener(){
                override fun onAdLoaded(){ if(view===ad)success("banner") }
                override fun onAdFailedToLoad(error:LoadAdError){
                    if(view!==ad)return
                    loadFailed("banner", error)
                    reset()
                }
            }
            frame.addView(ad)
            ad.loadAd(AdRequest.Builder().build())
        }
        fun reset() { val old=view; view=null; frame.removeAllViews(); old?.destroy() }
        override fun dispose() { reset(); if (banner === this) banner = null }
    }

    private fun load(key: String) {
        if (!allowed() || key in pending || !ready(key)) return
        val epoch=generation
        val now = SystemClock.elapsedRealtime()
        val age = now - (attempts[key] ?: -3600000L)
        if (age < 15000 || (key in cache && age < 3300000)) return
        cache.remove(key)
        pending.add(key)
        attempts[key] = now
        val id = host.getString(units.getValue(key))
        val request = AdRequest.Builder().build()
        fun done(ad: Any?,error:LoadAdError?=null) {
            if(epoch!=generation || host.isDestroyed)return
            pending.remove(key)
            if(error!=null){loadFailed(key,error);return}
            if(ad!=null && consent.canRequestAds()){success(key);cache[key]=ad}
        }
        if (key == "inter") {
            InterstitialAd.load(host,id,request,object: InterstitialAdLoadCallback() {
                override fun onAdLoaded(ad: InterstitialAd) = done(ad)
                override fun onAdFailedToLoad(error: LoadAdError) = done(null,error)
            })
        } else {
            RewardedAd.load(host,id,request,object: RewardedAdLoadCallback() {
                override fun onAdLoaded(ad: RewardedAd) = done(ad)
                override fun onAdFailedToLoad(error: LoadAdError) = done(null,error)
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
            override fun onAdFailedToShowFullScreenContent(error: AdError) {
                // Show errors have a different code namespace from LoadAdError.
                Log.w("WaterAds", "$key show failed code=${error.code}: ${error.message}")
                failed(key,-1,error.domain)
                finish(false)
            }
        }
        when (ad) {
            is InterstitialAd -> { ad.fullScreenContentCallback = callback; ad.show(host) }
            is RewardedAd -> { ad.fullScreenContentCallback = callback; ad.show(host) { earned = true } }
        }
    }
}
