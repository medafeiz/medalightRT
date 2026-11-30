
#include <metal_stdlib>
using namespace metal;

// MARK: - Vertex Structure

struct CubeVertex {
    float3 position;
    float3 normal;
};

// MARK: - Uniforms

struct CubeUniforms {
    float4x4 mvp;
    float4x4 model;
    float3 lightDirection;
};

// MARK: - Vertex Output

struct VertexOut {
    float4 position [[position]];
    float3 normal;
};

// MARK: - Vertex Shader

vertex VertexOut cubeVertex(
    uint vertexID [[vertex_id]],
    constant CubeVertex* vertices [[buffer(0)]],
    constant CubeUniforms& uniforms [[buffer(1)]]
) {
    VertexOut out;

    // Renamed 'vertex' to 'vtx' to avoid Metal keyword conflict
    CubeVertex vtx = vertices[vertexID];

    out.position = uniforms.mvp * float4(vtx.position, 1.0);

    out.normal = normalize(
        (uniforms.model * float4(vtx.normal, 0.0)).xyz
    );

    return out;
}

// MARK: - Fragment Shader

fragment float4 cubeFragment(
    VertexOut in [[stage_in]],
    constant CubeUniforms& uniforms [[buffer(1)]]
) {
    float3 normal = normalize(in.normal);
    float3 light = normalize(uniforms.lightDirection);

    float diffuse = max(dot(normal, light), 0.0);

    float brightness = 0.25 + diffuse * 0.75;

    float3 baseColor = float3(0.2, 0.8, 0.35);

    return float4(baseColor * brightness, 1.0);
}
