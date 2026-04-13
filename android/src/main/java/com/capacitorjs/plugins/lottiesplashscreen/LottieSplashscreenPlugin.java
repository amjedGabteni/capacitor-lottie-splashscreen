package com.capacitorjs.plugins.lottiesplashscreen;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;

import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginConfig;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import org.json.JSONObject;

@CapacitorPlugin(name = "LottieSplashscreen")
public class LottieSplashscreenPlugin extends Plugin {

    private final LottieSplashscreen implementation = new LottieSplashscreen();
    private final Handler launchHandler = new Handler(Looper.getMainLooper());
    private LottieSplashscreen.ShowOptions launchShowOptions;
    private boolean hasAutoShownOnLaunch = false;
    private int launchSafetyHideMs = 7000;

    @Override
    public void load() {
        super.load();
        configureLaunchBehavior();
        maybeShowLaunchSplash();
    }

    @PluginMethod
    public void show(PluginCall call) {
        Activity activity = getActivity();
        if (activity == null) {
            call.reject("Activity unavailable");
            return;
        }

        String animationName = call.getString("animationName", implementation.getDefaultAnimationName());
        boolean loop = call.getBoolean("loop", true);
        Double speedValue = call.getDouble("speed");
        float speed = speedValue == null ? 1f : speedValue.floatValue();
        String backgroundColor = call.getString("backgroundColor", "#000000");
        Integer autoHideMs = call.getInt("autoHideMs");

        activity.runOnUiThread(() -> {
            try {
                LottieSplashscreen.ShowOptions options = new LottieSplashscreen.ShowOptions(
                    animationName,
                    loop,
                    speed,
                    backgroundColor,
                    autoHideMs
                );
                implementation.show(activity, options);
                call.resolve();
            } catch (Exception ex) {
                call.reject("Failed to show splash", ex);
            }
        });
    }

    @PluginMethod
    public void hide(PluginCall call) {
        Activity activity = getActivity();
        if (activity == null) {
            call.reject("Activity unavailable");
            return;
        }

        Integer fadeOutMs = call.getInt("fadeOutMs", 180);
        int fadeDuration = fadeOutMs == null ? 180 : Math.max(0, fadeOutMs);

        activity.runOnUiThread(() -> {
            implementation.hide(fadeDuration);
            call.resolve();
        });
    }

    @PluginMethod
    public void preload(PluginCall call) {
        Activity activity = getActivity();
        if (activity == null) {
            call.reject("Activity unavailable");
            return;
        }

        String animationName = call.getString("animationName");
        if (animationName == null || animationName.trim().isEmpty()) {
            call.reject("animationName is required");
            return;
        }

        activity.runOnUiThread(() -> {
            try {
                implementation.preload(activity, animationName);
                call.resolve();
            } catch (Exception ex) {
                call.reject("Failed to preload animation", ex);
            }
        });
    }

    @PluginMethod
    public void setAnimation(PluginCall call) {
        String animationName = call.getString("animationName");
        if (animationName == null || animationName.trim().isEmpty()) {
            call.reject("animationName is required");
            return;
        }

        Activity activity = getActivity();
        if (activity == null) {
            call.reject("Activity unavailable");
            return;
        }

        activity.runOnUiThread(() -> {
            implementation.setAnimation(animationName);
            call.resolve();
        });
    }

    @Override
    protected void handleOnPause() {
        super.handleOnPause();
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }

        activity.runOnUiThread(implementation::onPause);
    }

    @Override
    protected void handleOnResume() {
        super.handleOnResume();
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }

        activity.runOnUiThread(implementation::onResume);
    }

    @Override
    protected void handleOnStart() {
        super.handleOnStart();
        maybeShowLaunchSplash();
    }

    private void configureLaunchBehavior() {
        PluginConfig config = getConfig();
        if (!config.getBoolean("launchAutoShow", true)) {
            launchShowOptions = null;
            return;
        }

        String animationName = config.getString("launchAnimationName", implementation.getDefaultAnimationName());
        boolean loop = config.getBoolean("launchLoop", true);
        float speed = resolveLaunchSpeed(config);
        String backgroundColor = config.getString("launchBackgroundColor", "#000000");
        int configuredAutoHide = config.getInt("launchAutoHideMs", 2500);
        Integer autoHideMs = configuredAutoHide > 0 ? configuredAutoHide : null;
        launchSafetyHideMs = Math.max(config.getInt("launchSafetyHideMs", 7000), 0);

        implementation.setDefaultAnimationName(animationName);
        launchShowOptions =
            new LottieSplashscreen.ShowOptions(animationName, loop, speed, backgroundColor, autoHideMs);
    }

    private float resolveLaunchSpeed(PluginConfig config) {
        JSONObject rawConfig = config.getConfigJSON();
        Object rawSpeed = rawConfig.opt("launchSpeed");
        if (rawSpeed instanceof Number) {
            return ((Number) rawSpeed).floatValue();
        }

        if (rawSpeed instanceof String) {
            try {
                return Float.parseFloat((String) rawSpeed);
            } catch (NumberFormatException ignored) {
                return 1f;
            }
        }

        return 1f;
    }

    private void maybeShowLaunchSplash() {
        if (hasAutoShownOnLaunch || launchShowOptions == null) {
            return;
        }

        Activity activity = getActivity();
        if (activity == null) {
            return;
        }

        activity.runOnUiThread(() -> {
            if (hasAutoShownOnLaunch || launchShowOptions == null) {
                return;
            }

            try {
                implementation.show(activity, launchShowOptions);
                hasAutoShownOnLaunch = true;
                scheduleLaunchSafetyHideIfNeeded();
            } catch (Exception ignored) {
                implementation.hide(0);
                hasAutoShownOnLaunch = true;
            }
        });
    }

    private void scheduleLaunchSafetyHideIfNeeded() {
        if (launchSafetyHideMs <= 0) {
            return;
        }

        launchHandler.postDelayed(() -> implementation.hide(0), launchSafetyHideMs);
    }
}
