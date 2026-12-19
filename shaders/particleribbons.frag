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
 vec2 uv=qt_TexCoord0;float aspect=1.77778,total=0.0;vec3 color=vec3(0.0);
 for(int ribbon=0;ribbon<7;++ribbon){
  float lane=(float(ribbon)+0.5)/7.0,center=0.18+lane*0.64,amp=0.035+mids*0.12*strength;
  float y=center+sin(uv.x*6.28318*2.2+phase*2.5+float(ribbon)*1.37)*amp+sin(uv.x*6.28318*5.1-phase*1.75+float(ribbon)*0.82)*amp*0.32;
  float lineGlow=exp(-abs(uv.y-y)*100.0)*(0.15+mids*0.35);
  for(int particle=0;particle<16;++particle){
   float seed=fract(float(particle)*0.618+float(ribbon)*0.173),t=fract(seed+phase*(0.55+bass*1.8));
   float py=center+sin(t*6.28318*2.2+phase*2.5+float(ribbon)*1.37)*amp+sin(t*6.28318*5.1-phase*1.75+float(ribbon)*0.82)*amp*0.32;
   float dist=length(vec2((uv.x-t)*aspect,uv.y-py)),dotGlow=exp(-dist*220.0)*(0.25+highs*0.7),w=dotGlow+lineGlow;
   vec3 pc=mix(colorA.rgb,colorB.rgb,fract(float(particle)/16.0+lane));pc=mix(pc,colorC.rgb,highs*0.35);color+=pc*w;total+=w;
  }
 }
 float alpha=clamp(total*strength*0.45,0.0,0.9);fragColor=vec4(color/max(total,0.001),alpha);
}
