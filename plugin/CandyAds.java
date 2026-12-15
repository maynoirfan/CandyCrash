package com.maynoirfan.ads;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.RequestConfiguration;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import java.util.Collections;
import java.util.Set;

public final class CandyAds extends GodotPlugin {
    private final Handler ui = new Handler(Looper.getMainLooper());
    private ConsentInformation consent;
    private RewardedAd loaded;
    private int generation;
    private boolean initialized;
    private boolean destroyed;

    public CandyAds(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "CandyAds"; }
    @Override public Set<SignalInfo> getPluginSignals() {
        return Collections.singleton(new SignalInfo("ads_event", String.class));
    }
    private void notifyGame(String event) {
        if (!destroyed) emitSignal("ads_event", event);
    }

    @UsedByGodot public void begin() {
        ui.post(() -> {
            Activity a = getActivity();
            if (destroyed || a == null || consent != null) return;
            consent = UserMessagingPlatform.getConsentInformation(a);
            consent.requestConsentInfoUpdate(a, new ConsentRequestParameters.Builder().build(),
                () -> {
                    if (!destroyed) UserMessagingPlatform.loadAndShowConsentFormIfRequired(a,
                        error -> refresh());
                }, error -> refresh());
        });
    }

    @UsedByGodot public void options() {
        ui.post(() -> {
            if (destroyed || getActivity() == null) return;
            clear();
            UserMessagingPlatform.showPrivacyOptionsForm(getActivity(), error -> refresh());
        });
    }

    private void refresh() {
        if (destroyed || getActivity() == null) return;
        notifyGame(consent.getPrivacyOptionsRequirementStatus() ==
            ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED ? "privacy" : "optional");
        if (!consent.canRequestAds()) return;
        if (initialized) { load(); return; }
        MobileAds.setRequestConfiguration(new RequestConfiguration.Builder()
            .setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_PG).build());
        MobileAds.initialize(getActivity(), status -> ui.post(() -> {
            initialized = true;
            load();
        }));
    }

    private void clear() {
        generation++;
        loaded = null;
        notifyGame("empty");
    }

    private void load() {
        if (destroyed || getActivity() == null || !consent.canRequestAds()) return;
        clear();
        final int request = generation;
        RewardedAd.load(getActivity(), "__UNIT__", new AdRequest.Builder().build(),
            new RewardedAdLoadCallback() {
                @Override public void onAdLoaded(RewardedAd ad) {
                    if (generation != request || destroyed) return;
                    loaded = ad;
                    notifyGame("ready");
                    retry(3300000);
                }
                @Override public void onAdFailedToLoad(LoadAdError error) {
                    if (generation == request && !destroyed) retry(60000);
                }
                private void retry(long delay) {
                    ui.postDelayed(() -> { if (generation == request) load(); }, delay);
                }
            });
    }

    @UsedByGodot public void present(String ticket) {
        ui.post(() -> {
            RewardedAd ad = loaded;
            Activity a = getActivity();
            if (destroyed || a == null || ad == null || !consent.canRequestAds()) {
                notifyGame("closed:" + ticket);
                return;
            }
            clear();
            ad.setFullScreenContentCallback(new FullScreenContentCallback() {
                private boolean done;
                private void finish() {
                    if (done) return;
                    done = true;
                    notifyGame("closed:" + ticket);
                    load();
                }
                @Override public void onAdDismissedFullScreenContent() { finish(); }
                @Override public void onAdFailedToShowFullScreenContent(AdError error) { finish(); }
            });
            ad.show(a, reward -> notifyGame("earned:" + ticket));
        });
    }

    @Override public void onMainDestroy() {
        destroyed = true;
        loaded = null;
        ui.removeCallbacksAndMessages(null);
    }
}
