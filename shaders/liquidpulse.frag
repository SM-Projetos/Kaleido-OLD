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
 vec2 p=qt_TexCoord0-vec2(0.5);p.x*=1.77778;float angle=atan(p.y,p.x),r=length(p);
 float wave=0.22+bass*0.10*strength+sin(angle*3.0+phase*2.5)*0.035+sin(angle*6.0-phase*1.7)*0.025+sin(angle*9.0+phase)*0.012;
 float edge=abs(r-wave),glow=exp(-edge*85.0)+exp(-edge*22.0)*0.22,inner=exp(-abs(r-wave*1.28)*55.0)*0.45;
 vec3 c=mix(colorA.rgb,colorB.rgb,0.5+0.5*sin(angle+phase*0.25));c=mix(c,colorC.rgb,clamp(highs+mids*0.25,0.0,1.0));
 float alpha=clamp((glow+inner)*(0.5+bass*0.5)*strength,0.0,0.95);fragColor=vec4(c*(0.7+glow+inner),alpha);
}
