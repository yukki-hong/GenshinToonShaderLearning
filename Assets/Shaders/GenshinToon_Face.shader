Shader "GenshinToon/Face"
{
    Properties
    {
        [Header(Textures)]
        _BaseMap ("Base Map", 2D) = "white"{}
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalRenderPipeline" // 指定渲染管线
            "RenderType" = "Opaque" //渲染队列，为不透明队列
        }
        
        HLSLINCLUDE
        #pragma multi_compile _MAIN_LIGHT_SHADOWS //主光源阴影
        #pragma multi_compile _MAIN_LIGHT_SHADOWS_CASCADE //主光影阴影级联？
        #pragma multi_compile _MAIN_LIGHT_SHADOWS_SCREEN //主光源阴影屏幕空间？

        #pragma multi_compile_fragment _LIGHT_LAYERS //光照层
        #pragma multi_compile_fragment _LIGHT_COOKIES //光照饼干？
        #pragma multi_compile_fragment _SCREEN_SPACE_OCCLUSION //屏幕空间遮挡
        #pragma multi_compile_fragment _ADDITIONAL_LIGHT_SHADOWS //额外光源阴影
        #pragma multi_compile_fragment _SHADOWS_SOFT //阴影软化

        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

        CBUFFER_START(UnityPerMaterial) //常量缓冲区
            sampler2D _BaseMap;
        CBUFFER_END
        
        ENDHLSL
        
        Pass
        {
            Name "UniversalForward"
            Tags
            {
                "LightMode" = "UniversalForward" // 光照模式：向前渲染
            }
            
            HLSLPROGRAM

                #pragma vertex  MainVertexShader
                #pragma fragment MainFragmentShader

                struct Attributes
                {
                    float4 posOS : POSITION;
                    float2 uv0 : TEXCOORD0;
                    float3 normalOS : TEXCOORD1;
                };
                
                struct Varyings
                {
                    float4 posCS : SV_POSITION;
                    float2 uv0 : TEXCOORD0;
                    float3 normalWS : TEXCOORD1;
                };
                
                Varyings MainVertexShader(Attributes input) 
                {
                    Varyings o;
                    VertexPositionInputs inputs = GetVertexPositionInputs(input.posOS.xyz);
                    VertexNormalInputs normal =  GetVertexNormalInputs(input.normalOS);
                    
                    o.normalWS = normal.normalWS;
                    o.posCS = inputs.positionCS;
                    o.uv0 = input.uv0;
                    return o;
                }

                float4 MainFragmentShader(Varyings input) :SV_TARGET 
                {
                    float4 baseMap  = tex2D(_BaseMap, input.uv0);

                    Light lightDir = GetMainLight();
                    half3 N = normalize(input.normalWS);
                    half3 L = normalize(lightDir.direction);
                    float NdotL = dot(N , L);
                    float lambert = NdotL*0.5 + 0.5;
                    
                    float3 finalColor = baseMap.rgb *lambert;
                    
                    return float4(finalColor,0);   
                }
            
            ENDHLSL
        }
    }
}
