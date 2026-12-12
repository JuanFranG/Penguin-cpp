#version 120
varying vec2 uv;
uniform vec2 uResolution, uBall, uTrail[12];
uniform vec4 uPaddles;
uniform float uTime;

float box(vec2 p,vec2 center,vec2 halfSize) {
    vec2 q=abs(p-center)-halfSize;
    return length(max(q,0.0))+min(max(q.x,q.y),0.0)-3.0;
}
vec3 light(float distance,vec3 color) {
    return color*(0.8*(1.-smoothstep(-1.2,1.2,distance))+0.55*exp(-max(distance,0.0)*0.11));
}
void main() {
    vec2 p=vec2(uv.x,1.0-uv.y)*uResolution;
    vec2 q=(p-0.5*uResolution)/uResolution.y;
    vec3 col=vec3(0.018,0.028,0.065);
    col+=vec3(0.015,0.08,0.1)*exp(-dot(q-vec2(-.35,0.),q-vec2(-.35,0.))*4.);
    col+=vec3(.10,.025,.09)*exp(-dot(q-vec2(.45,.1),q-vec2(.45,.1))*5.);
    vec2 grid=abs(fract((p+vec2(0,uTime*12.))/40.)-.5);
    col+=vec3(.016,.032,.045)*(1.-smoothstep(.0,.025,min(grid.x,grid.y)));
    float border=max(abs(p.x-480.)-454.,abs(p.y-360.)-250.);
    col+=vec3(.10,.3,.4)*exp(-abs(border)*.18)*(0.4+uPaddles.w);
    float net=(1.-smoothstep(1.,2.,abs(p.x-480.)))*step(.5,fract(p.y/28.));
    col+=vec3(.12,.20,.28)*net*step(110.,p.y)*step(p.y,610.);
    col+=light(box(p,vec2(47.,uPaddles.x+uPaddles.z*.5),vec2(7.,uPaddles.z*.5)),vec3(.18,.95,.76));
    col+=light(box(p,vec2(913.,uPaddles.y+uPaddles.z*.5),vec2(7.,uPaddles.z*.5)),vec3(.9,.35,.72));
    for(int i=0;i<12;++i) {
        float strength=1.-float(i)/12.;
        float d=length(p-uTrail[i])-6.*strength;
        col+=vec3(.15,.55,.8)*exp(-max(d,0.)*.18)*strength*.14;
    }
    col+=light(length(p-uBall)-9.,vec3(.75,.95,1.));
    col+=vec3(.08,.16,.22)*uPaddles.w*exp(-abs(border)*.035);
    col*=.96+.04*sin(p.y*3.14159);
    col*=1.-.3*dot(q,q);
    gl_FragColor=vec4(col,1.);
}
