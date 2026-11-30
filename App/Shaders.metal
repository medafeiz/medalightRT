#include <metal_stdlib>
using namespace metal;

struct CubeVertex {
    float3 position;
    float3 normal;
};

struct CubeUniforms {
    float4x4 mvp;
    float4x4 model;
    float3 lightDirection;
};

struct VertexOut {
    float4 position [[position]];
    float3 normal;
};

vertex VertexOut cubeVertex(
    uint vertexID [[vertex_id]],
    constant CubeVertex* vertices [[buffer(0)]],
    constant CubeUniforms& uniforms [[buffer(1)]]
) {
    VertexOut out;

    CubeVertex vertex = vertices[vertexID];

    out.position = uniforms.mvp * float4(vertex.position, 1.0);

    out.normal = normalize(
        (uniforms.model * float4(vertex.normal, 0.0)).xyz
    );

    return out;
}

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
