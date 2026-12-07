// VT220 green phosphor for Windows Terminal: bloom, grain, vignette. No curvature.
// The scanline stripes come from the Glass TTY VT220 font itself.
// Time is deliberately unused, so the terminal only redraws when content changes.

Texture2D shaderTexture;
SamplerState samplerState;

cbuffer PixelShaderSettings
{
    float Time;
    float Scale;        // display scaling: 1.0 = 100%, 1.5 = 150%
    float2 Resolution;
    float4 Background;
};

// ---- knobs -------------------------------------------------------------
#define PHOSPHOR        float3(0.56, 0.95, 0.67)   // amber: float3(1.0, 0.72, 0.20)
#define TUBE_COLOR      float3(0.006, 0.036, 0.020) // amber: float3(0.035, 0.022, 0.004)
#define SCANLINES       0.0     // extra shader scanlines, only for fonts without stripes (try 0.4)
#define BRIGHTNESS      1.15    // gain on the text itself
#define BEAM_THICKEN    0.85    // grows strokes 1 px downward when Scale >= 1.5, 0 = off
#define GLOW_NEAR       0.08    // tight halo around strokes
#define GLOW_FAR        1.15    // wide haze
#define GLOW_RADIUS     34.0    // wide haze radius, in 100%-scale pixels
#define GLOW_CEILING    0.42    // keeps dark text readable inside highlighted bars
#define GRAIN           0.012
#define VIGNETTE        0.12
// ------------------------------------------------------------------------

#define FAR_SAMPLES 96
#define NEAR_SAMPLES 16
static const float GOLDEN_ANGLE = 2.39996323;

float Light(float2 uv)
{
    float3 c = shaderTexture.SampleLevel(samplerState, uv, 0).rgb;
    // The color scheme's background counts as "off".
    float off = max(Background.r, max(Background.g, Background.b));
    return saturate((max(c.r, max(c.g, c.b)) - off) / max(0.01, 1.0 - off));
}

float Hash(float2 p)
{
    float3 q = frac(float3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return frac((q.x + q.y) * q.z);
}

// Gaussian-weighted spiral blur. The per-pixel rotation turns sampling
// artifacts into fine noise, which reads as phosphor grain.
float Spiral(float2 uv, float2 texel, float radius, int count, float rotation)
{
    float sum = 0.0;
    float total = 0.0;
    [loop] for (int i = 0; i < count; i++)
    {
        float t = (i + 0.5) / count;
        float a = i * GOLDEN_ANGLE + rotation;
        float w = exp(-2.5 * t);
        sum += w * Light(uv + float2(cos(a), sin(a)) * sqrt(t) * radius * texel);
        total += w;
    }
    return sum / total;
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET
{
    float width, height;
    shaderTexture.GetDimensions(width, height);
    float2 texel = 1.0 / float2(width, height);

    float rotation = Hash(pos.xy) * 6.2831853;
    float core = Light(tex);
    float nearGlow = Spiral(tex, texel, 4.0 * Scale, NEAR_SAMPLES, 0.0);
    float farGlow = Spiral(tex, texel, GLOW_RADIUS * Scale, FAR_SAMPLES, rotation);

    // Only ever sample whole pixels here: fractional offsets blur the glyphs.
    // Skipped inside solid blocks (it would eat dark text) and at low scaling
    // (it would fill the 1 px gaps between scanlines).
    if (Scale >= 1.5)
    {
        float thick = max(core, BEAM_THICKEN * Light(tex - float2(0.0, texel.y)));
        core = lerp(thick, core, smoothstep(0.50, 0.75, nearGlow));
    }

    float glow = min(nearGlow * GLOW_NEAR + farGlow * GLOW_FAR, GLOW_CEILING);
    float scan = 1.0 - SCANLINES * step(0.5, frac(pos.y / max(2.0, 2.0 * Scale)));
    float beamLight = saturate(core * scan * BRIGHTNESS + glow);

    float grain = (Hash(floor(pos.xy / max(1.0, Scale)) + 17.0) - 0.5) * GRAIN;
    float3 color = TUBE_COLOR + PHOSPHOR * beamLight + grain;

    float2 d = tex - 0.5;
    color *= 1.0 - VIGNETTE * smoothstep(0.30, 0.72, length(d));

    return float4(saturate(color), 1.0);
}
