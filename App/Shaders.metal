
#include <metal_stdlib>
using namespace metal;

struct VoxelVertex {
    float3 position;
    float3 normal;
    float3 color;
};

struct VoxelUniforms {
    float4x4 mvp;
    float4 lightDirection;
};

struct VertexOut {
    float4 position [[position]];
    float3 normal;
    float3 color;
};

vertex VertexOut voxelVertex(
    uint vertexID [[vertex_id]],
    constant VoxelVertex* vertices [[buffer(0)]],
    constant VoxelUniforms& uniforms [[buffer(1)]]
) {
    VertexOut out;

    VoxelVertex vertex = vertices[vertexID];

    out.position = uniforms.mvp * float4(vertex.position, 1.0);
    out.normal = vertex.normal;
    out.color = vertex.color;

    return out;
}

fragment float4 voxelFragment(
    VertexOut in [[stage_in]],
    constant VoxelUniforms& uniforms [[buffer(1)]]
) {
    float3 normal = normalize(in.normal);
    float3 light = normalize(uniforms.lightDirection.xyz);

    float diffuse = max(dot(normal, light), 0.0);
    float brightness = 0.35 + diffuse * 0.65;

    float3 finalColor = in.color * brightness;

    return float4(finalColor, 1.0);
}
