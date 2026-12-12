#include "win32_game.h"

struct Tetris {
    using Row=std::array<int,10>;
    std::array<Row,20> board{};
    std::mt19937 random{0x50454e47};
    std::array<int,7> bag{};
    int bagIndex=7, kind=0, next=0, rotation=0, x=3, y=-1;
    int score=0, lines=0;
    float gravity=0, repeat=0, flash=0;
    bool started=false, paused=false, over=false, moved=false, rotated=false;
    static constexpr const char* Shapes[]={
        "....IIII........", "J...JJJ.........", "..L.LLL.........",
        ".OO..OO.........", ".SS.SS..........", ".T..TTT.........", "ZZ...ZZ........."
    };
    static constexpr unsigned char Colors[7][3]={
        {70,225,255},{85,120,255},{255,160,65},{255,220,80},
        {80,240,165},{200,110,255},{255,90,140}
    };
    Tetris() { next=take(); spawn(); }
    int take() {
        if(bagIndex==7) { for(int i=0;i<7;++i) bag[i]=i; std::shuffle(bag.begin(),bag.end(),random); bagIndex=0; }
        return bag[bagIndex++];
    }
    static bool cell(int type,int turn,int cx,int cy) {
        int index=cy*4+cx;
        if(turn==1) index=(3-cx)*4+cy;
        if(turn==2) index=(3-cy)*4+3-cx;
        if(turn==3) index=cx*4+3-cy;
        return Shapes[type][index]!='.';
    }
    bool fits(int px,int py,int turn) const {
        for(int cy=0;cy<4;++cy) for(int cx=0;cx<4;++cx) if(cell(kind,turn,cx,cy)) {
            int bx=px+cx, by=py+cy;
            if(bx<0 || bx>=10 || by>=20 || (by>=0 && board[by][bx])) return false;
        }
        return true;
    }
    void spawn() {
        kind=next; next=take(); rotation=0; x=3; y=-1; gravity=0;
        if(!fits(x,y,rotation)) over=true;
    }
    void lock() {
        for(int cy=0;cy<4;++cy) for(int cx=0;cx<4;++cx) if(cell(kind,rotation,cx,cy)) {
            int by=y+cy;
            if(by<0) over=true; else board[by][x+cx]=kind+1;
        }
        if(over) return;
        int cleared=0;
        for(int row=19;row>=0;) {
            if(std::all_of(board[row].begin(),board[row].end(),[](int c){return c!=0;})) {
                for(int r=row;r>0;--r) board[r]=board[r-1];
                board[0].fill(0); ++cleared;
            } else --row;
        }
        const int points[]={0,100,300,500,800};
        score+=points[cleared]*(lines/10+1); lines+=cleared;
        if(cleared) flash=1;
        spawn();
    }
    void update(platform::Host& h,float dt) {
        if(h.input.pressed[VK_RETURN]) *this=Tetris{};
        if(h.focusLost && started) paused=true;
        flash=std::max(0.f,flash-dt*1.8f);
        if(!started) { if(h.input.pressed[VK_SPACE]) started=true; return; }
        if(h.input.pressed['P']) paused=!paused;
        if(paused || over) return;
        int direction=int(h.input.held[VK_RIGHT])-int(h.input.held[VK_LEFT]);
        bool initial=h.input.pressed[VK_LEFT]||h.input.pressed[VK_RIGHT];
        if(direction) {
            repeat-=dt;
            if(initial || repeat<=0) {
                if(fits(x+direction,y,rotation)) { x+=direction; moved=true; }
                repeat=initial ? .18f : .07f;
            }
        } else repeat=0;
        if(h.input.pressed[VK_UP] || h.input.pressed['X'] || h.input.pressed['Z']) {
            int turn=(rotation+(h.input.pressed['Z'] ? 3 : 1))%4;
            // Small wall kicks; this example does not implement tournament SRS.
            for(int kick : {0,-1,1,-2,2}) if(fits(x+kick,y,turn)) {
                x+=kick; rotation=turn; rotated=true; break;
            }
        }
        if(h.input.pressed[VK_SPACE]) {
            while(fits(x,y+1,rotation)) { ++y; score+=2; }
            lock(); return;
        }
        const bool soft=h.input.held[VK_DOWN];
        const float interval=soft ? .04f : std::max(.07f,.8f*std::pow(.82f,float(lines/10)));
        gravity+=dt;
        if(gravity>=interval) {
            gravity=0;
            if(fits(x,y+1,rotation)) { ++y; if(soft) ++score; } else lock();
        }
    }
    void draw(platform::Host& h) {
        std::array<unsigned char,10*20*4> pixels{};
        auto color=[&](int bx,int by,int type,unsigned char alpha) {
            if(bx<0 || bx>=10 || by<0 || by>=20) return;
            int index=(by*10+bx)*4;
            for(int c=0;c<3;++c) pixels[index+c]=Colors[type][c];
            pixels[index+3]=alpha;
        };
        for(int row=0;row<20;++row) for(int col=0;col<10;++col)
            if(board[row][col]) color(col,row,board[row][col]-1,255);
        if(!over) {
            int ghost=y; while(fits(x,ghost+1,rotation)) ++ghost;
            for(int cy=0;cy<4;++cy) for(int cx=0;cx<4;++cx)
                if(cell(kind,rotation,cx,cy)) color(x+cx,ghost+cy,kind,65);
            for(int cy=0;cy<4;++cy) for(int cx=0;cx<4;++cx)
                if(cell(kind,rotation,cx,cy)) color(x+cx,y+cy,kind,255);
        }
        h.board(pixels.data()); h.number("uFlash",flash); h.number("uNext",float(next)); h.scene();
        h.text(32,45,"TETRIS / PRISM STACK",.65f,.7f,1.f);
        h.text(625,140,"SCORE  "+std::to_string(score));
        h.text(625,182,"LINES  "+std::to_string(lines));
        h.text(625,224,"LEVEL  "+std::to_string(lines/10+1));
        h.text(625,300,"NEXT");
        h.text(625,480,"ARROWS: MOVE / DROP");
        h.text(625,518,"UP / X / Z: ROTATE");
        h.text(625,556,"SPACE: HARD DROP");
        h.text(625,594,"P: PAUSE");
        if(!started || paused || over) {
            const std::string message=over ? "GAME OVER / ENTER TO RESET" : paused ? "PAUSED / P TO RESUME" : "SPACE TO PLAY";
            h.text(250,385,message,1.f,.85f,1.f);
        }
        h.text(32,655,"7-BAG RANDOMIZER / GHOST PIECE / WALL KICKS / ENTER: RESET / ESC: EXIT");
    }
    bool smokeOK() const { return started && moved && rotated; }
    static bool selfTest() {
        for(int k=0;k<7;++k) for(int r=0;r<4;++r) {
            int count=0; for(int cy=0;cy<4;++cy) for(int cx=0;cx<4;++cx) count+=cell(k,r,cx,cy);
            if(count!=4) return false;
        }
        Tetris g; g.kind=0; g.rotation=0; g.x=6; g.y=18;
        for(int i=0;i<6;++i) g.board[19][i]=1;
        if(!g.fits(g.x,g.y,0) || g.fits(g.x,g.y+1,0) || g.fits(-5,0,0)) return false;
        g.lock(); if(g.lines!=1 || g.score!=100) return false;
        for(int c : g.board[19]) if(c) return false;
        g.bagIndex=7; std::array<bool,7> seen{};
        for(int i=0;i<7;++i) { int k=g.take(); if(seen[k]) return false; seen[k]=true; }
        g.board[0].fill(1); g.board[1].fill(1); g.spawn(); return g.over;
    }
};

int WINAPI WinMain(HINSTANCE instance,HINSTANCE,LPSTR args,int) {
    return platform::run<Tetris>(instance,args,L"Penguin Tetris - Windows / GLSL / Music",
        L"tetris.frag",L"Tetris-test.txt",L"Tetris-frame.bmp",3);
}
