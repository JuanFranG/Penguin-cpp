#include "win32_game.h"

struct Pong {
    static constexpr float Top=110, Bottom=610, Paddle=96, Radius=9;
    float left=300, right=300, x=480, y=360, vx=390, vy=170, flash=0;
    int player=0, cpu=0;
    bool playing=false, moved=false;
    std::array<float,24> history{};
    Pong() { for(int i=0;i<12;++i) { history[i*2]=480; history[i*2+1]=360; } }
    bool finished() const { return player>=7 || cpu>=7; }
    void serve(int direction) {
        x=480; y=360; vx=direction*390.f; vy=170; playing=false;
        for(int i=0;i<12;++i) { history[i*2]=x; history[i*2+1]=y; }
        flash=1;
    }
    void tick(float dt,int move) {
        if(!playing || finished()) return;
        left=std::clamp(left+move*520.f*dt,Top,Bottom-Paddle);
        right=std::clamp(right+std::clamp(y-Paddle/2-right,-330.f*dt,330.f*dt),Top,Bottom-Paddle);
        const float before=x; x+=vx*dt; y+=vy*dt;
        if(y<Top+Radius) { y=Top+Radius; vy=std::abs(vy); flash=.4f; }
        if(y>Bottom-Radius) { y=Bottom-Radius; vy=-std::abs(vy); flash=.4f; }
        if(vx<0 && before>=63 && x<=63 && y+Radius>=left && y-Radius<=left+Paddle) {
            x=63; vx=std::min(std::abs(vx)+22.f,650.f); vy=(y-left-Paddle/2)*7; flash=.8f;
        }
        if(vx>0 && before<=897 && x>=897 && y+Radius>=right && y-Radius<=right+Paddle) {
            x=897; vx=-std::min(std::abs(vx)+22.f,650.f); vy=(y-right-Paddle/2)*7; flash=.8f;
        }
        if(x<-Radius) { ++cpu; serve(1); }
        if(x>960+Radius) { ++player; serve(-1); }
    }
    void update(platform::Host& host,float dt) {
        if(host.focusLost) playing=false;
        if(host.input.pressed[VK_RETURN]) *this=Pong{};
        if(host.input.pressed[VK_SPACE] && !finished()) playing=!playing;
        const auto& k=host.input.held;
        int direction=int(k['S']||k[VK_DOWN]||k[VK_RIGHT])-int(k['W']||k[VK_UP]||k[VK_LEFT]);
        const float old=left; tick(dt,direction); moved=moved || left!=old;
        for(int i=11;i>0;--i) { history[i*2]=history[(i-1)*2]; history[i*2+1]=history[(i-1)*2+1]; }
        history[0]=x; history[1]=y; flash=std::max(0.f,flash-dt*2);
    }
    void draw(platform::Host& h) {
        h.four("uPaddles",left,right,Paddle,flash); h.pair("uBall",x,y); h.trail(history.data(),12);
        h.scene();
        h.text(32,45,"PONG / NEON COURT",.4f,1.f,.85f);
        h.text(660,45,"FIRST TO 7 / VS CPU");
        h.text(355,88,"YOU  "+std::to_string(player)+"  :  "+std::to_string(cpu)+"  CPU");
        if(!playing || finished()) {
            std::string message="SPACE TO SERVE / RESUME";
            if(finished()) message=player>=7 ? "YOU WIN / ENTER TO RESTART" : "CPU WINS / ENTER TO RESTART";
            h.text(270,420,message,.5f,1.f,.9f);
        }
        h.text(32,655,"W/S OR ARROWS: MOVE    SPACE: PAUSE    ENTER: RESET    ESC: EXIT");
    }
    bool smokeOK() const { return moved; }
    static bool selfTest() {
        Pong g; g.playing=true; g.y=Top+Radius; g.vy=-170;
        g.tick(.016f,0); if(g.vy<=0) return false;
        g.y=Bottom-Radius; g.vy=170; g.tick(.016f,0); if(g.vy>=0) return false;
        g.x=64; g.y=g.left+48; g.vx=-390; g.vy=0;
        g.tick(.016f,0); if(g.vx<=0) return false;
        g.x=896; g.y=g.right+48; g.vx=390; g.tick(.016f,0); if(g.vx>=0) return false;
        g.x=-20; g.tick(.016f,0); if(g.cpu!=1 || g.playing) return false;
        g.playing=true; g.x=980; g.tick(.016f,0); if(g.player!=1 || g.playing) return false;
        const float before=g.x; g.tick(.016f,0); if(g.x!=before) return false;
        g.playing=true; g.tick(1.f,-1); if(g.left!=Top) return false;
        g.player=7; const float y=g.y; g.tick(.016f,0); return g.finished() && g.y==y;
    }
};

int WINAPI WinMain(HINSTANCE instance,HINSTANCE,LPSTR args,int) {
    return platform::run<Pong>(instance,args,L"Penguin Pong - Windows / GLSL / Music",
        L"pong.frag",L"Pong-test.txt",L"Pong-frame.bmp",0);
}
