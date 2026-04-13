package com.capacitorjs.plugins.lottiesplashscreen;

import android.app.Activity;
import android.graphics.Color;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.ViewGroup;
import android.widget.FrameLayout;

import com.airbnb.lottie.LottieAnimationView;
import com.airbnb.lottie.LottieComposition;
import com.airbnb.lottie.LottieCompositionFactory;
import com.airbnb.lottie.LottieResult;

import java.util.HashMap;
import java.util.Map;

final class LottieSplashscreen {

    static final class ShowOptions {
        final String animationName;
        final boolean loop;
        final float speed;
        final String backgroundColor;
        final Integer autoHideMs;

        ShowOptions(String animationName, boolean loop, float speed, String backgroundColor, Integer autoHideMs) {
            this.animationName = animationName;
            this.loop = loop;
            this.speed = speed;
            this.backgroundColor = backgroundColor;
            this.autoHideMs = autoHideMs;
        }
    }

    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Map<String, LottieComposition> preloadedCompositions = new HashMap<>();

    private FrameLayout overlay;
    private LottieAnimationView animationView;
    private Runnable autoHideRunnable;
    private String defaultAnimationName = "splash";

    String getDefaultAnimationName() {
        return defaultAnimationName;
    }

    void setDefaultAnimationName(String animationName) {
        defaultAnimationName = normalizeAnimationName(animationName);
    }

    void preload(Activity activity, String animationName) {
        String normalized = normalizeAnimationName(animationName);
        LottieResult<LottieComposition> result = LottieCompositionFactory.fromAssetSync(activity, normalized + ".json");
        if (result.getValue() == null) {
            throw new IllegalStateException("Animation not found in assets: " + normalized + ".json");
        }
        preloadedCompositions.put(normalized, result.getValue());
    }

    void setAnimation(String animationName) {
        String normalized = normalizeAnimationName(animationName);
        defaultAnimationName = normalized;
        if (animationView != null) {
            applyAnimation(animationView, normalized, true, 1f);
        }
    }

    void show(Activity activity, ShowOptions options) {
        cancelAutoHide();

        if (overlay == null || animationView == null) {
            createOverlay(activity);
        }

        if (overlay == null || animationView == null) {
            throw new IllegalStateException("Unable to create overlay view");
        }

        overlay.setAlpha(1f);
        overlay.setBackgroundColor(parseColor(options.backgroundColor));

        applyAnimation(animationView, options.animationName, options.loop, options.speed);
        ensureAttachedToWindow(activity);

        if (options.autoHideMs != null && options.autoHideMs > 0) {
            autoHideRunnable = () -> hide(180);
            handler.postDelayed(autoHideRunnable, options.autoHideMs);
        }
    }

    void hide(int fadeOutMs) {
        cancelAutoHide();

        if (overlay == null) {
            return;
        }

        if (fadeOutMs > 0) {
            overlay
                .animate()
                .alpha(0f)
                .setDuration(fadeOutMs)
                .withEndAction(this::teardownOverlay)
                .start();
            return;
        }

        teardownOverlay();
    }

    void onPause() {
        if (animationView != null) {
            animationView.pauseAnimation();
        }
    }

    void onResume() {
        if (animationView != null && overlay != null) {
            animationView.resumeAnimation();
        }
    }

    private void createOverlay(Activity activity) {
        FrameLayout container = new FrameLayout(activity);
        container.setLayoutParams(new FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        ));
        container.setClickable(true);

        LottieAnimationView lottieView = new LottieAnimationView(activity);
        FrameLayout.LayoutParams lottieParams = new FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        );
        lottieParams.gravity = Gravity.CENTER;
        lottieView.setLayoutParams(lottieParams);
        lottieView.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);

        container.addView(lottieView);

        overlay = container;
        animationView = lottieView;
    }

    private void ensureAttachedToWindow(Activity activity) {
        if (overlay == null) {
            return;
        }

        if (overlay.getParent() != null) {
            return;
        }

        ViewGroup root = (ViewGroup) activity.getWindow().getDecorView();
        root.addView(overlay);
    }

    private void applyAnimation(LottieAnimationView view, String animationName, boolean loop, float speed) {
        String normalized = normalizeAnimationName(animationName);
        LottieComposition preloaded = preloadedCompositions.get(normalized);

        if (preloaded != null) {
            view.setComposition(preloaded);
        } else {
            view.setAnimation(normalized + ".json");
        }

        view.setRepeatCount(loop ? LottieAnimationView.INFINITE : 0);
        view.setSpeed(speed <= 0 ? 1f : speed);
        view.playAnimation();
    }

    private void teardownOverlay() {
        if (animationView != null) {
            animationView.cancelAnimation();
        }

        if (overlay != null && overlay.getParent() instanceof ViewGroup) {
            ((ViewGroup) overlay.getParent()).removeView(overlay);
        }

        overlay = null;
        animationView = null;
    }

    private void cancelAutoHide() {
        if (autoHideRunnable != null) {
            handler.removeCallbacks(autoHideRunnable);
            autoHideRunnable = null;
        }
    }

    private int parseColor(String color) {
        if (color == null || color.trim().isEmpty()) {
            return Color.BLACK;
        }

        try {
            return Color.parseColor(color);
        } catch (IllegalArgumentException ex) {
            return Color.BLACK;
        }
    }

    private String normalizeAnimationName(String animationName) {
        if (animationName == null || animationName.trim().isEmpty()) {
            return defaultAnimationName;
        }

        String trimmed = animationName.trim();
        if (trimmed.endsWith(".json")) {
            return trimmed.substring(0, trimmed.length() - 5);
        }
        return trimmed;
    }
}
