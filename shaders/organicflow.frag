#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float bass;
    float mids;
    float highs;
    float phase;
    float strength;
    vec4 colorA;
    vec4 colorB;
    vec4 colorC;
};

void main(){
 vec2 uv=qt_TexCoord0; float x=uv.x*6.28318,y=uv.y-0.5;
 float wave=sin(x*1.8+phase*3.0)*0.10+sin(x*4.2-phase*1.7)*0.045+(mids-0.15)*0.12*strength;
 float d=abs(y-wave),glow=exp(-d*38.0)+exp(-d*10.0)*0.25,lane=fract(uv.x*3.0+phase*0.08);
 vec3 c=mix(colorA.rgb,colorB.rgb,smoothstep(0.0,0.5,lane));c=mix(c,colorC.rgb,smoothstep(0.5,1.0,lane));
 float alpha=clamp(glow*(0.45+bass*0.5+highs*0.25)*strength,0.0,0.95);fragColor=vec4(c*(0.6+glow*0.8),alpha);
}
