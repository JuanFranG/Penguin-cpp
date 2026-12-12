#version 120
varying vec2 uv;
uniform vec2 uResolution;
uniform float uTime,uFlash,uNext;
uniform sampler2D uBoard;

float box(vec2 p,vec2 size) {
    vec2 q=abs(p)-size;
    return length(max(q,0.))+min(max(q.x,q.y),0.);
}
vec3 tile(vec2 p,vec3 color,float alpha) {
    float d=box(p-12.5,vec2(10.8));
    float fill=1.-smoothstep(-.5,.7,d);
    float bevel=exp(-abs(d+1.5)*1.4);
    float shine=.7+.3*(1.-p.y/25.);
    vec3 result=color*(fill*shine+.6*exp(-max(d,0.)*.23)+bevel*.28);
    if(alpha<.5) result=color*(exp(-abs(d)*2.)*.35);
    return result;
}
bool preview(float kind,vec2 c) {
    if(kind<.5) return c.y==1. && c.x<4.;
    if(kind<1.5) return (c.y==0. && c.x==0.) || (c.y==1. && c.x<3.);
    if(kind<2.5) return (c.y==0. && c.x==2.) || (c.y==1. && c.x<3.);
    if(kind<3.5) return c.x>=1. && c.x<=2. && c.y<2.;
    if(kind<4.5) return (c.y==0. && c.x>=1. && c.x<=2.) || (c.y==1. && c.x<2.);
    if(kind<5.5) return (c.y==0. && c.x==1.) || (c.y==1. && c.x<3.);
    return (c.y==0. && c.x<2.) || (c.y==1. && c.x>=1. && c.x<=2.);
}
vec3 palette(float k) {
    if(k<.5) return vec3(.27,.88,1.);
    if(k<1.5) return vec3(.33,.47,1.);
    if(k<2.5) return vec3(1.,.63,.25);
    if(k<3.5) return vec3(1.,.86,.31);
    if(k<4.5) return vec3(.31,.94,.65);
    if(k<5.5) return vec3(.78,.43,1.);
    return vec3(1.,.35,.55);
}
void main() {
    vec2 p=vec2(uv.x,1.-uv.y)*uResolution;
    vec2 q=(p-uResolution*.5)/uResolution.y;
    vec3 col=vec3(.025,.025,.065);
    col+=vec3(.065,.025,.12)*exp(-dot(q,q)*3.);
    float wave=sin(p.x*.012+uTime*.6)+cos(p.y*.009-uTime*.4);
    col+=vec3(.012,.018,.035)*wave;
    vec2 local=p-vec2(260.,112.);
    float frame=box(local-vec2(125.,250.),vec2(127.,252.));
    col+=vec3(.4,.23,.75)*exp(-abs(frame)*.14);
    if(local.x>=0. && local.x<250. && local.y>=0. && local.y<500.) {
        vec2 index=floor(local/25.);
        vec2 within=mod(local,25.);
        vec4 color=texture2D(uBoard,(index+.5)/vec2(10.,20.));
        col=vec3(.018,.022,.045);
        col+=vec3(.025,.032,.055)*(1.-smoothstep(0.,1.,min(within.x,within.y)));
        if(color.a>0.) col+=tile(within,color.rgb,color.a);
        col+=vec3(.25,.4,.7)*uFlash*(.5+.5*sin(local.y*.04-uTime*8.));
    }
    vec2 next=p-vec2(628.,325.);
    if(next.x>=0. && next.x<100. && next.y>=0. && next.y<100.) {
        if(preview(uNext,floor(next/25.))) col+=tile(mod(next,25.),palette(uNext),1.);
    }
    col*=.97+.03*sin(p.y*3.14159);
    col*=1.-.23*dot(q,q);
    gl_FragColor=vec4(col,1.);
}
