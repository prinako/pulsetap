#include <android/bitmap.h>
#include <jni.h>
#include <algorithm>
#include <cmath>
#include <cstdint>

namespace {

inline void unpackRgba(uint32_t px, int& r, int& g, int& b) {
    // Android RGBA_8888 in little-endian memory: 0xAABBGGRR
    r = static_cast<int>(px & 0xFFu);
    g = static_cast<int>((px >> 8) & 0xFFu);
    b = static_cast<int>((px >> 16) & 0xFFu);
}

inline int pixelLuma(uint32_t px) {
    int r, g, b;
    unpackRgba(px, r, g, b);
    return (r * 77 + g * 150 + b * 29) >> 8;
}

float computeNccAt(
    const uint32_t* screen,
    int screenStridePx,
    const uint32_t* templ,
    int templStridePx,
    int tw,
    int th,
    int ox,
    int oy,
    int sampleStep
) {
    double sumS = 0.0;
    double sumT = 0.0;
    double sumSS = 0.0;
    double sumTT = 0.0;
    double sumST = 0.0;
    int count = 0;

    for (int y = 0; y < th; y += sampleStep) {
        const uint32_t* sRow = screen + (oy + y) * screenStridePx + ox;
        const uint32_t* tRow = templ + y * templStridePx;
        for (int x = 0; x < tw; x += sampleStep) {
            const double sv = static_cast<double>(pixelLuma(sRow[x]));
            const double tv = static_cast<double>(pixelLuma(tRow[x]));
            sumS += sv;
            sumT += tv;
            sumSS += sv * sv;
            sumTT += tv * tv;
            sumST += sv * tv;
            ++count;
        }
    }

    if (count == 0) return -1.0f;
    const double invN = 1.0 / static_cast<double>(count);
    const double meanS = sumS * invN;
    const double meanT = sumT * invN;
    const double varS = std::max(0.0, sumSS - count * meanS * meanS);
    const double varT = std::max(0.0, sumTT - count * meanT * meanT);
    const double denom = std::sqrt(varS * varT);
    if (denom < 1e-6) {
        // Uniform color region: compare mean brightness difference
        const double diff = std::abs(meanS - meanT) / 255.0;
        return static_cast<float>(1.0 - diff);
    }
    const double cov = sumST - count * meanS * meanT;
    return static_cast<float>(cov / denom);
}

}  // namespace

extern "C" JNIEXPORT jboolean JNICALL
Java_online_prinako_pulsetap_app_vision_VisionNative_nativeMatchColor(
    JNIEnv* env,
    jobject /* thiz */,
    jobject screenBitmap,
    jint x,
    jint y,
    jint targetArgb,
    jint tolerance
) {
    AndroidBitmapInfo info;
    if (AndroidBitmap_getInfo(env, screenBitmap, &info) != ANDROID_BITMAP_RESULT_SUCCESS) {
        return JNI_FALSE;
    }
    if (info.format != ANDROID_BITMAP_FORMAT_RGBA_8888) {
        return JNI_FALSE;
    }
    if (x < 0 || y < 0 || x >= static_cast<int>(info.width) || y >= static_cast<int>(info.height)) {
        return JNI_FALSE;
    }

    void* pixels = nullptr;
    if (AndroidBitmap_lockPixels(env, screenBitmap, &pixels) != ANDROID_BITMAP_RESULT_SUCCESS) {
        return JNI_FALSE;
    }

    const int targetR = (targetArgb >> 16) & 0xFF;
    const int targetG = (targetArgb >> 8) & 0xFF;
    const int targetB = targetArgb & 0xFF;
    const int tol = std::max(0, static_cast<int>(tolerance));
    const int stridePx = static_cast<int>(info.stride / 4);
    const auto* buf = static_cast<const uint32_t*>(pixels);

    // Check 3x3 neighborhood around (x, y) for resilience against anti-aliasing
    bool matched = false;
    const int y0 = std::max(0, static_cast<int>(y) - 1);
    const int y1 = std::min(static_cast<int>(info.height) - 1, static_cast<int>(y) + 1);
    const int x0 = std::max(0, static_cast<int>(x) - 1);
    const int x1 = std::min(static_cast<int>(info.width) - 1, static_cast<int>(x) + 1);

    for (int py = y0; py <= y1 && !matched; ++py) {
        const uint32_t* row = buf + py * stridePx;
        for (int px = x0; px <= x1; ++px) {
            int r, g, b;
            unpackRgba(row[px], r, g, b);
            if (std::abs(r - targetR) <= tol &&
                std::abs(g - targetG) <= tol &&
                std::abs(b - targetB) <= tol) {
                matched = true;
                break;
            }
        }
    }

    AndroidBitmap_unlockPixels(env, screenBitmap);
    return matched ? JNI_TRUE : JNI_FALSE;
}

extern "C" JNIEXPORT jfloatArray JNICALL
Java_online_prinako_pulsetap_app_vision_VisionNative_nativeFindTemplate(
    JNIEnv* env,
    jobject /* thiz */,
    jobject screenBitmap,
    jobject templateBitmap,
    jfloat threshold,
    jint coarseStride
) {
    AndroidBitmapInfo sInfo;
    AndroidBitmapInfo tInfo;
    if (AndroidBitmap_getInfo(env, screenBitmap, &sInfo) != ANDROID_BITMAP_RESULT_SUCCESS ||
        AndroidBitmap_getInfo(env, templateBitmap, &tInfo) != ANDROID_BITMAP_RESULT_SUCCESS) {
        return nullptr;
    }
    if (sInfo.format != ANDROID_BITMAP_FORMAT_RGBA_8888 ||
        tInfo.format != ANDROID_BITMAP_FORMAT_RGBA_8888) {
        return nullptr;
    }

    const int sw = static_cast<int>(sInfo.width);
    const int sh = static_cast<int>(sInfo.height);
    const int tw = static_cast<int>(tInfo.width);
    const int th = static_cast<int>(tInfo.height);
    if (tw <= 0 || th <= 0 || tw > sw || th > sh) {
        return nullptr;
    }

    void* sPixels = nullptr;
    void* tPixels = nullptr;
    if (AndroidBitmap_lockPixels(env, screenBitmap, &sPixels) != ANDROID_BITMAP_RESULT_SUCCESS) {
        return nullptr;
    }
    if (AndroidBitmap_lockPixels(env, templateBitmap, &tPixels) != ANDROID_BITMAP_RESULT_SUCCESS) {
        AndroidBitmap_unlockPixels(env, screenBitmap);
        return nullptr;
    }

    const auto* sBuf = static_cast<const uint32_t*>(sPixels);
    const auto* tBuf = static_cast<const uint32_t*>(tPixels);
    const int sStride = static_cast<int>(sInfo.stride / 4);
    const int tStride = static_cast<int>(tInfo.stride / 4);

    const int step = std::max(2, static_cast<int>(coarseStride));
    const int sampleCoarse = std::max(2, std::min(tw, th) / 12);

    float bestCoarse = -2.0f;
    int bestCx = 0;
    int bestCy = 0;

    for (int y = 0; y <= sh - th; y += step) {
        for (int x = 0; x <= sw - tw; x += step) {
            const float score = computeNccAt(sBuf, sStride, tBuf, tStride, tw, th, x, y, sampleCoarse);
            if (score > bestCoarse) {
                bestCoarse = score;
                bestCx = x;
                bestCy = y;
            }
        }
    }

    // Fine local refinement around best coarse location
    float bestFine = -2.0f;
    int bestFx = bestCx;
    int bestFy = bestCy;
    const int rx0 = std::max(0, bestCx - step);
    const int rx1 = std::min(sw - tw, bestCx + step);
    const int ry0 = std::max(0, bestCy - step);
    const int ry1 = std::min(sh - th, bestCy + step);
    const int sampleFine = std::max(1, std::min(tw, th) / 24);

    for (int y = ry0; y <= ry1; ++y) {
        for (int x = rx0; x <= rx1; ++x) {
            const float score = computeNccAt(sBuf, sStride, tBuf, tStride, tw, th, x, y, sampleFine);
            if (score > bestFine) {
                bestFine = score;
                bestFx = x;
                bestFy = y;
            }
        }
    }

    AndroidBitmap_unlockPixels(env, templateBitmap);
    AndroidBitmap_unlockPixels(env, screenBitmap);

    if (bestFine < threshold) {
        return nullptr;
    }

    jfloatArray out = env->NewFloatArray(3);
    if (out == nullptr) return nullptr;
    const jfloat values[3] = {
        static_cast<jfloat>(bestFx) + static_cast<jfloat>(tw) * 0.5f,
        static_cast<jfloat>(bestFy) + static_cast<jfloat>(th) * 0.5f,
        bestFine
    };
    env->SetFloatArrayRegion(out, 0, 3, values);
    return out;
}
