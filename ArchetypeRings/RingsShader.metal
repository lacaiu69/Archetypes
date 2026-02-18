#include <metal_stdlib>
using namespace metal;

// Soft ring tints (your palette)
constant float3 TINT0 = float3(0.882, 0.816, 0.796); // #E1D0CB
constant float3 TINT1 = float3(0.816, 0.620, 0.624); // #D09E9F
constant float3 TINT2 = float3(0.63,  0.69,  0.78 ); // softened blue
constant float3 TINT3 = float3(0.769, 0.808, 0.769); // #C4CEC4

struct VertexOut { float4 position [[position]]; };

vertex VertexOut vertex_main(uint vid [[vertex_id]]) {
    float2 pos[3] = {
        float2(-1.0, -1.0),
        float2( 3.0, -1.0),
        float2(-1.0,  3.0)
    };
    VertexOut o;
    o.position = float4(pos[vid], 0.0, 1.0);
    return o;
}

struct Uniforms {
    float time;
    float2 resolution;
    float4 rings;          // vms, somatic, psych, urogenital (0..1)
    float archetypeIndex;  // 0..6
    float3 _pad;
};

// 0..1 angle, 0 at top, clockwise
inline float ang01(float2 p){
    float a = atan2(p.y, p.x);
    return fract((a / (2.0 * M_PI_F)) + 0.25);
}

// seam-free 100%
inline float arcMaskSoft(float a01, float amount, float feather){
    amount = clamp(amount, 0.0, 1.0);
    if (amount >= 0.985) return 1.0;
    if (amount <= 0.001) return 0.0;
    float head = smoothstep(amount, amount - feather, a01);
    float tail = smoothstep(0.0, feather, a01);
    return head * tail;
}

// smooth, non-harsh “energy field”
inline float softField(float2 q) {
    float v = 0.0;
    float a = 0.55;
    for (int i = 0; i < 3; i++) {
        v += a * (sin(q.x) * sin(q.y));
        q = q * 1.85 + float2(1.7, 2.1);
        a *= 0.5;
    }
    return 0.5 + 0.5 * v; // ~0..1
}

fragment float4 fragment_rings(VertexOut in [[stage_in]],
                               constant Uniforms& u [[buffer(0)]]) {

    float2 uv = in.position.xy / u.resolution;

    // Aspect-correct centered space
    float2 p = (uv - 0.5) * float2(u.resolution.x / u.resolution.y, 1.0);
    float r = length(p);

    float t = u.time;

    float drift = 0.004 * sin(t * 0.25);
    float a01 = fract(ang01(p) + drift);

    float3 color = float3(0.0);
    float alpha = 0.0;

    float px = 1.0 / min(u.resolution.x, u.resolution.y);

    float baseRadius = 0.20;
    float gap = 0.032;

    float corePx = 3.9;
    float haloPx = 11.5;

    float coreSigma = corePx * px;
    float haloSigma = haloPx * px;

    float4 fills = clamp(u.rings, 0.0, 1.0);

    for (int i = 0; i < 4; i++) {
        // keep your current per-ring tint mapping
        float3 tint;
        if (i == 0) tint = TINT2;
        else if (i == 1) tint = TINT3;
        else if (i == 2) tint = TINT0;
        else tint = TINT1;

        float rad = baseRadius + float(i) * gap;

        float arc = arcMaskSoft(a01, fills[i], 0.020);
        if (arc <= 0.0) continue;

        float dr = abs(r - rad);

        float core = exp(-(dr * dr) / (2.0 * coreSigma * coreSigma)) * arc;
        float halo = exp(-(dr * dr) / (2.0 * haloSigma * haloSigma)) * arc;

        // (You had low weights; keep airy but visible)
        float intensity = core * 0.65 + halo * 0.35;

        float3 finalColor = mix(float3(1.0), tint, 0.75);
        color += finalColor * intensity;
        alpha = max(alpha, intensity);
    }

    // ==============================
    // CENTER: guaranteed visible, still no flat disc
    // ==============================
    float idx = clamp(u.archetypeIndex, 0.0, 6.0);
    float d = length(p);

    // inner area mask
    float innerRadius  = baseRadius - gap * 0.75;
    float innerFeather = 0.020;
    float centerMask = 1.0 - smoothstep(innerRadius - innerFeather, innerRadius, d);
    if (centerMask <= 0.0) {
        return float4(clamp(color, 0.0, 1.0), clamp(alpha, 0.0, 1.0));
    }

    float2 cp = p / max(innerRadius, 1e-4);
    float cr = length(cp);
    float ca = ang01(cp);
    //float t  = u.time;

    // feathered falloff so it blends into background (not a hard disc)
    float vign = smoothstep(1.0, 0.55, cr);
    float mask = centerMask * vign;

    // ink (reads on #EDEDED but still subtle)
    float3 ink = float3(0.76, 0.77, 0.83);

    // -------------------------------------------------
    // 0) ultra-soft mist floor (NOT a disc)
    // -------------------------------------------------
    // This prevents “nothing at all”, but it’s not flat:
    // it fades strongly to 0 toward the inner edge.
    float mist = exp(-(cr*cr) / (2.0 * 0.42 * 0.42));
    mist *= mist; // tighten it
    float mistAmp = 0.020;                       // very low
    if (idx < 3.5) mistAmp = 0.018;
    if (idx > 5.5) mistAmp = 0.010;              // minimal almost none
    float mistI = mist * mistAmp * mask;

    // -------------------------------------------------
    // 1) blurry blob background (lower threshold)
    // -------------------------------------------------
    float2 q1 = cp * (6.8 + idx * 0.6) + float2( t*0.10, -t*0.08);
    float2 q2 = cp * (10.5 + idx * 0.7) + float2(-t*0.06,  t*0.05);

    float f1 = softField(q1);
    float f2 = softField(q2);

    float blob = 0.60*f1 + 0.40*f2;              // 0..1

    // ✅ lowered threshold so blobs actually appear
    float blobs = smoothstep(0.50, 0.82, blob);

    // extra softness
    blobs = blobs * blobs * (3.0 - 2.0*blobs);

    float blobAmp = 0.080;
    if (idx < 0.5) blobAmp = 0.085;        // cognitive
    else if (idx < 1.5) blobAmp = 0.080;   // classic
    else if (idx < 2.5) blobAmp = 0.070;   // vms-only
    else if (idx < 3.5) blobAmp = 0.110;   // multi-system
    else if (idx < 4.5) blobAmp = 0.085;   // somatic
    else if (idx < 5.5) blobAmp = 0.075;   // urogenital
    else blobAmp = 0.030;                  // minimal

    float blobI = blobs * blobAmp * mask;

    // -------------------------------------------------
    // 2) glyph on top (kept soft)
    // -------------------------------------------------
    auto sdfCircle = [](float2 x, float r){ return length(x) - r; };
    auto sdfRing   = [](float2 x, float r, float w){ return abs(length(x) - r) - w; };
    auto aaSdf = [](float d, float w){ return smoothstep(w, 0.0, d); };

    float glyph = 0.0;

    if (idx < 0.5) {
        float swirl = 0.5 + 0.5 * sin(6.0*(ca + 0.06*sin(t*0.35)) + 2.7*cr - t*0.14);
        float arc = aaSdf(sdfRing(cp, 0.58, 0.06), 0.04) * swirl;
        float spark = aaSdf(sdfCircle(cp - float2(0.18, 0.08), 0.11), 0.04);
        glyph = 0.62*arc + 0.30*spark;

    } else if (idx < 1.5) {
        float orbit = aaSdf(sdfRing(cp, 0.62, 0.06), 0.04);
        float core  = aaSdf(sdfCircle(cp, 0.20), 0.04);
        float2 hpos = float2(0.55*cos(t*0.22), 0.55*sin(t*0.22));
        float hilite = aaSdf(sdfCircle(cp - hpos, 0.11), 0.04);
        glyph = 0.55*orbit + 0.25*core + 0.20*hilite;

    } else if (idx < 2.5) {
        float pulse = 0.5 + 0.5*sin(t*1.05);
        float core  = aaSdf(sdfCircle(cp, 0.23 + 0.03*pulse), 0.04);
        float halo  = aaSdf(sdfRing(cp, 0.48 + 0.02*pulse, 0.06), 0.04);
        glyph = 0.70*core + 0.30*halo;

    } else if (idx < 3.5) {
        float cell = smoothstep(0.48, 0.78, softField(cp*11.5 + float2(t*0.18, -t*0.14)));
        float core = aaSdf(sdfCircle(cp, 0.18), 0.04);
        glyph = 0.75*cell + 0.20*core;

    } else if (idx < 4.5) {
        float y = cp.y;
        float wv = 0.5 + 0.5*sin(10.0*(y + 0.15*sin(t*0.18)) + 1.6*cp.x);
        float bands = smoothstep(0.55, 0.80, wv) * smoothstep(0.95, 0.55, cr);
        float base = aaSdf(sdfRing(cp, 0.62, 0.05), 0.04) * 0.35;
        glyph = 0.80*bands + 0.20*base;

    } else if (idx < 5.5) {
        float2 q = cp; q.y += 0.10;
        float drop = sdfCircle(float2(q.x*1.05, q.y*0.85), 0.42);
        drop = max(drop, -(q.y + 0.05));
        float shape = aaSdf(drop, 0.05);
        float inner = aaSdf(sdfCircle(float2(q.x, q.y*0.9), 0.22), 0.05);
        glyph = 0.75*shape + 0.20*inner;

    } else {
        glyph = 0.40 * aaSdf(sdfCircle(cp, 0.12), 0.05);
    }

    glyph = glyph * glyph * (3.0 - 2.0*glyph);

    float glyphAmp = 0.095;
    if (idx < 3.5) glyphAmp = 0.090;
    if (idx > 5.5) glyphAmp = 0.050;

    float glyphPulse = 0.94 + 0.06*sin(t * (0.75 + 0.15*idx));
    float glyphI = glyph * glyphAmp * glyphPulse * mask;

    // -------------------------------------------------
    // composite
    // -------------------------------------------------
    float centerI = mistI + blobI + glyphI;

    // ✅ add only the textured content
    color += ink * centerI;

    // ✅ alpha only where texture exists (mist keeps it from going to zero)
    alpha = max(alpha, centerI);



    return float4(clamp(color, 0.0, 1.0), clamp(alpha, 0.0, 1.0));
}
