#include <cstdint>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <vector>

#define EXPORT __declspec(dllexport)
#define PI 3.14159265358979323846

// =============================================================
// INTERNAL C++ HELPERS
// =============================================================

// Helper: Manual Clamp
template <typename T>
T clamp_val(T value, T low, T high) {
    if (value < low) return low;
    if (value > high) return high;
    return value;
}

// Helper: Convolution with Iterations
void apply_convolution(uint8_t* pixels, int width, int height, const float* kernel, int kSize, float divisor, int iterations) {
    int offset = kSize / 2;

    // Run the filter multiple times to make the effect visible
    for (int iter = 0; iter < iterations; iter++) {

        // Copy current state to read from
        std::vector<uint8_t> src(pixels, pixels + (width * height * 4));

#ifdef _OPENMP
#pragma omp parallel for
#endif
        for (int y = 0; y < height; y++) {
            for (int x = 0; x < width; x++) {
                float r = 0, g = 0, b = 0;

                for (int ky = -offset; ky <= offset; ky++) {
                    for (int kx = -offset; kx <= offset; kx++) {
                        int py = clamp_val(y + ky, 0, height - 1);
                        int px = clamp_val(x + kx, 0, width - 1);

                        int pixelIdx = (py * width + px) * 4;
                        int kernelIdx = (ky + offset) * kSize + (kx + offset);

                        float weight = kernel[kernelIdx];

                        r += src[pixelIdx] * weight;
                        g += src[pixelIdx + 1] * weight;
                        b += src[pixelIdx + 2] * weight;
                    }
                }

                int dstIdx = (y * width + x) * 4;
                pixels[dstIdx]     = (uint8_t)clamp_val(r / divisor, 0.0f, 255.0f);
                pixels[dstIdx + 1] = (uint8_t)clamp_val(g / divisor, 0.0f, 255.0f);
                pixels[dstIdx + 2] = (uint8_t)clamp_val(b / divisor, 0.0f, 255.0f);
                // Alpha unchanged
            }
        }
    }
}

// =============================================================
// EXPORTED FUNCTIONS
// =============================================================
extern "C" {

// --- BASIC TOOLS ---
EXPORT void apply_grayscale(uint8_t* pixels, int width, int height) {
    for (int i = 0; i < width * height * 4; i += 4) {
        uint8_t gray = (uint8_t)(0.299 * pixels[i] + 0.587 * pixels[i+1] + 0.114 * pixels[i+2]);
        pixels[i] = gray; pixels[i+1] = gray; pixels[i+2] = gray;
    }
}

EXPORT void flip_image(uint8_t* pixels, int width, int height, int mode) {
    std::vector<uint8_t> temp(width * height * 4);
    memcpy(temp.data(), pixels, width * height * 4);
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            int srcX = x, srcY = y;
            if (mode == 1) srcX = width - 1 - x;
            else if (mode == 0) srcY = height - 1 - y;
            else if (mode == 2) { srcX = width - 1 - x; srcY = height - 1 - y; }
            int dstIdx = (y * width + x) * 4;
            int srcIdx = (srcY * width + srcX) * 4;
            memcpy(&pixels[dstIdx], &temp[srcIdx], 4);
        }
    }
}

EXPORT void translate_image(uint8_t* pixels, int width, int height, int tx, int ty) {
    std::vector<uint8_t> src(pixels, pixels + (width * height * 4));
    memset(pixels, 0, width * height * 4);
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            int srcX = x - tx; int srcY = y - ty;
            if (srcX >= 0 && srcX < width && srcY >= 0 && srcY < height) {
                int dstIdx = (y * width + x) * 4;
                int srcIdx = (srcY * width + srcX) * 4;
                memcpy(&pixels[dstIdx], &src[srcIdx], 4);
            }
        }
    }
}

EXPORT void zoom_center(uint8_t* pixels, int width, int height, float factor) {
    if (factor <= 0) return;
    std::vector<uint8_t> src(pixels, pixels + (width * height * 4));
    int cx = width / 2; int cy = height / 2;
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            float srcX = (x - cx) / factor + cx;
            float srcY = (y - cy) / factor + cy;
            int sx = (int)srcX; int sy = (int)srcY;
            int dstIdx = (y * width + x) * 4;
            if (sx >= 0 && sx < width && sy >= 0 && sy < height) {
                int srcIdx = (sy * width + sx) * 4;
                memcpy(&pixels[dstIdx], &src[srcIdx], 4);
            } else {
                memset(&pixels[dstIdx], 0, 3); pixels[dstIdx+3] = 255;
            }
        }
    }
}

EXPORT void rotate_image(uint8_t* pixels, int width, int height, int angleDegrees) {
    std::vector<uint8_t> src(pixels, pixels + (width * height * 4));
    memset(pixels, 0, width * height * 4);
    float rads = (float)(angleDegrees * PI / 180.0f);
    float cosA = cos(rads); float sinA = sin(rads);
    int cx = width / 2; int cy = height / 2;
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            float dx = (float)(x - cx); float dy = (float)(y - cy);
            int sx = (int)((dx * cosA + dy * sinA) + cx);
            int sy = (int)((-dx * sinA + dy * cosA) + cy);
            int dstIdx = (y * width + x) * 4;
            if (sx >= 0 && sx < width && sy >= 0 && sy < height) {
                int srcIdx = (sy * width + sx) * 4;
                memcpy(&pixels[dstIdx], &src[srcIdx], 4);
            } else {
                memset(&pixels[dstIdx], 0, 3); pixels[dstIdx+3] = 255;
            }
        }
    }
}

EXPORT void skew_image(uint8_t* pixels, int width, int height, float shearX) {
    std::vector<uint8_t> src(pixels, pixels + (width * height * 4));
    memset(pixels, 0, width * height * 4);
    int cx = width / 2; int cy = height / 2;
    for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
            float srcX = x - shearX * (y - cy);
            float srcY = (float)y;
            int sx = (int)srcX; int sy = (int)srcY;
            int dstIdx = (y * width + x) * 4;
            if (sx >= 0 && sx < width && sy >= 0 && sy < height) {
                int srcIdx = (sy * width + sx) * 4;
                memcpy(&pixels[dstIdx], &src[srcIdx], 4);
            } else {
                memset(&pixels[dstIdx], 0, 3); pixels[dstIdx+3] = 255;
            }
        }
    }
}

EXPORT int get_stats(uint8_t* pixels, int width, int height) {
    uint8_t minVal = 255; uint8_t maxVal = 0;
    for (int i = 0; i < width * height * 4; i += 4) {
        uint8_t lum = (uint8_t)(0.299 * pixels[i] + 0.587 * pixels[i+1] + 0.114 * pixels[i+2]);
        if (lum < minVal) minVal = lum;
        if (lum > maxVal) maxVal = lum;
    }
    return (minVal << 16) | maxVal;
}

// --- TRANSFORMATIONS ---
EXPORT void apply_negative(uint8_t* pixels, int width, int height) {
    for (int i = 0; i < width * height * 4; i += 4) {
        pixels[i] = 255 - pixels[i]; pixels[i+1] = 255 - pixels[i+1]; pixels[i+2] = 255 - pixels[i+2];
    }
}

EXPORT void apply_log(uint8_t* pixels, int width, int height) {
    const double c = 255.0 / log(1 + 255.0);
    for (int i = 0; i < width * height * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            double val = (double)pixels[i + k];
            double res = c * log(1 + val);
            if (res > 255) res = 255;
            pixels[i + k] = (uint8_t)res;
        }
    }
}

EXPORT void apply_gamma(uint8_t* pixels, int width, int height, float gamma) {
    for (int i = 0; i < width * height * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            double val = (double)pixels[i + k] / 255.0;
            double res = pow(val, (double)gamma) * 255.0;
            if (res > 255) res = 255;
            pixels[i + k] = (uint8_t)res;
        }
    }
}

EXPORT void bit_plane_slicing(uint8_t* pixels, int width, int height, int bit) {
    int mask = 1 << bit;
    for (int i = 0; i < width * height * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            if ((pixels[i + k] & mask) > 0) pixels[i + k] = 255;
            else pixels[i + k] = 0;
        }
    }
}

EXPORT void gray_level_slicing(uint8_t* pixels, int width, int height, int minT, int maxT) {
    for (int i = 0; i < width * height * 4; i += 4) {
        for (int k = 0; k < 3; k++) {
            if (pixels[i + k] > minT && pixels[i + k] < maxT) pixels[i + k] = 255;
        }
    }
}

// --- SMOOTHING FILTERS (STRONG) ---

// 13. Traditional (Box)
EXPORT void apply_traditional(uint8_t* pixels, int width, int height) {
    float kernel[] = { 1, 1, 1, 1, 1, 1, 1, 1, 1 };
    apply_convolution(pixels, width, height, kernel, 3, 9.0f, 20); // 20 Iterations
}

// 14. Pyramidal
EXPORT void apply_pyramidal(uint8_t* pixels, int width, int height) {
    float kernel[] = {
            1, 2, 3, 2, 1,
            2, 4, 6, 4, 2,
            3, 6, 9, 6, 3,
            2, 4, 6, 4, 2,
            1, 2, 3, 2, 1
    };
    apply_convolution(pixels, width, height, kernel, 5, 81.0f, 10); // 10 Iterations
}

// 15. Circular
EXPORT void apply_circular(uint8_t* pixels, int width, int height) {
    float kernel[] = {
            0, 1, 1, 1, 0,
            1, 1, 1, 1, 1,
            1, 1, 1, 1, 1,
            1, 1, 1, 1, 1,
            0, 1, 1, 1, 0
    };
    apply_convolution(pixels, width, height, kernel, 5, 21.0f, 10); // 10 Iterations
}

// 16. Cone
EXPORT void apply_cone(uint8_t* pixels, int width, int height) {
    float kernel[] = {
            0, 0, 1, 0, 0,
            0, 2, 2, 2, 0,
            1, 2, 5, 2, 1,
            0, 2, 2, 2, 0,
            0, 0, 1, 0, 0
    };
    apply_convolution(pixels, width, height, kernel, 5, 25.0f, 20); // 20 Iterations
}
}