// SPDX-FileCopyrightText: Copyright 2026 Lichii Emulator Project
// SPDX-License-Identifier: GPL-3.0-or-later

// Adapted from NVIDIA Image Scaling SDK v1.0.3 (NIS_Main.glsl, MIT License).

#define NIS_GLSL 1
#define NIS_VIEWPORT_SUPPORT 1
#define NIS_CLAMP_OUTPUT 1

#ifdef VULKAN
layout(push_constant) uniform const_buffer {
#else
layout(std140, binding = 0) uniform const_buffer {
#endif
    float kDetectRatio;
    float kDetectThres;
    float kMinContrastRatio;
    float kRatioNorm;

    float kContrastBoost;
    float kEps;
    float kSharpStartY;
    float kSharpScaleY;

    float kSharpStrengthMin;
    float kSharpStrengthScale;
    float kSharpLimitMin;
    float kSharpLimitScale;

    float kScaleX;
    float kScaleY;
    float kDstNormX;
    float kDstNormY;

    float kSrcNormX;
    float kSrcNormY;

    uint kInputViewportOriginX;
    uint kInputViewportOriginY;
    uint kInputViewportWidth;
    uint kInputViewportHeight;

    uint kOutputViewportOriginX;
    uint kOutputViewportOriginY;
    uint kOutputViewportWidth;
    uint kOutputViewportHeight;

    float reserved0;
    float reserved1;
};

#ifdef VULKAN
layout(set = 0, binding = 0) uniform sampler2D in_texture;
layout(set = 0, binding = 1, rgba16f) uniform writeonly image2D out_texture;
#if NIS_SCALER
layout(set = 0, binding = 2) uniform sampler2D coef_scaler;
layout(set = 0, binding = 3) uniform sampler2D coef_usm;
#endif
#else
layout(binding = 0) uniform sampler2D in_texture;
layout(binding = 0, rgba16f) uniform writeonly image2D out_texture;
#if NIS_SCALER
layout(binding = 1) uniform sampler2D coef_scaler;
layout(binding = 2) uniform sampler2D coef_usm;
#endif
#endif

vec2 NisClampInputUv(vec2 pos) {
    const vec2 min_uv =
        vec2(float(kInputViewportOriginX) + 0.5, float(kInputViewportOriginY) + 0.5) *
        vec2(kSrcNormX, kSrcNormY);
    const vec2 max_uv =
        vec2(float(kInputViewportOriginX + kInputViewportWidth) - 0.5,
             float(kInputViewportOriginY + kInputViewportHeight) - 0.5) *
        vec2(kSrcNormX, kSrcNormY);
    return clamp(pos, min_uv, max_uv);
}

#define NVTEX_LOAD(x, pos) texelFetch(x, pos, 0)
#define NVTEX_SAMPLE(x, sampler, pos) textureLod(x, NisClampInputUv(pos), 0.0)
#define NVTEX_SAMPLE_RED(x, sampler, pos) textureGather(x, NisClampInputUv(pos), 0)
#define NVTEX_SAMPLE_GREEN(x, sampler, pos) textureGather(x, NisClampInputUv(pos), 1)
#define NVTEX_SAMPLE_BLUE(x, sampler, pos) textureGather(x, NisClampInputUv(pos), 2)
#define NVTEX_STORE(x, pos, v) imageStore(x, ivec2(pos), v)

#include "NIS_Scaler.h"

layout(local_size_x = NIS_THREAD_GROUP_SIZE, local_size_y = 1, local_size_z = 1) in;

void main() {
#if NIS_SCALER
    NVScaler(gl_WorkGroupID.xy, gl_LocalInvocationID.x);
#else
    NVSharpen(gl_WorkGroupID.xy, gl_LocalInvocationID.x);
#endif
}
