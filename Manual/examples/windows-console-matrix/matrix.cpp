#define NOMINMAX
#include <windows.h>
#include <conio.h>
#include <algorithm>
#include <array>
#include <atomic>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
#include <vector>

constexpr int Width=40, Height=14;
enum class Encoding { ASCII, Unicode, CP437 };
std::atomic<bool> interrupted{false};
BOOL WINAPI interruptHandler(DWORD event) {
    if(event==CTRL_C_EVENT || event==CTRL_BREAK_EVENT) { interrupted=true; return TRUE; }
    return FALSE;
}

struct Snake {
    std::vector<POINT> body{{18,7},{17,7},{16,7},{15,7}};
    POINT food{28,5};
    int dx=1,dy=0,score=0;
    bool dead=false,won=false;
    std::mt19937 random{0x50454e47};
    void turn(int nx,int ny) { if(nx!=-dx || ny!=-dy) { dx=nx; dy=ny; } }
    void step() {
        if(dead || won) return;
        POINT next{body[0].x+dx,body[0].y+dy};
        bool grows=next.x==food.x && next.y==food.y;
        if(next.x<=0 || next.x>=Width-1 || next.y<=0 || next.y>=Height-1) { dead=true; return; }
        size_t occupied=body.size()-(grows?0:1);
        for(size_t i=0;i<occupied;++i)
            if(next.x==body[i].x && next.y==body[i].y) { dead=true; return; }
        body.insert(body.begin(),next);
        if(!grows) body.pop_back();
        else {
            ++score;
            std::vector<POINT> empty;
            for(int y=1;y<Height-1;++y) for(int x=1;x<Width-1;++x)
                if(std::none_of(body.begin(),body.end(),[=](POINT p){return p.x==x && p.y==y;})) empty.push_back(POINT{x,y});
            if(empty.empty()) won=true;
            else food=empty[std::uniform_int_distribution<size_t>(0,empty.size()-1)(random)];
        }
    }
    std::array<std::array<int,Width>,Height> matrix() const {
        std::array<std::array<int,Width>,Height> cells{};
        for(int y=0;y<Height;++y) for(int x=0;x<Width;++x)
            if(!x || !y || x==Width-1 || y==Height-1) cells[y][x]=1;
        if(!won) cells[food.y][food.x]=4;
        for(POINT p:body) cells[p.y][p.x]=2;
        cells[body[0].y][body[0].x]=3;
        return cells;
    }
};

void wide(HANDLE output,const std::wstring& text) {
    DWORD count=0; WriteConsoleW(output,text.data(),DWORD(text.size()),&count,nullptr);
}

// All visible cells occupy one terminal column. The CP437 path sends actual bytes.
std::wstring renderWide(const Snake& game,bool unicode) {
    auto cells=game.matrix(); std::wstring result;
    for(int y=0;y<Height;++y) {
        for(int x=0;x<Width;++x) {
            wchar_t c=L' ';
            switch(cells[y][x]) {
            case 1: c=unicode ? ((y==0 || y==Height-1)? L'\u2500':L'\u2502') : L'#'; break;
            case 2: c=unicode ? L'\u2588' : L'o'; break;
            case 3: c=L'@'; break;
            case 4: c=L'*'; break;
            }
            if(unicode) {
                if(x==0 && y==0) c=L'\u250c';
                if(x==Width-1 && y==0) c=L'\u2510';
                if(x==0 && y==Height-1) c=L'\u2514';
                if(x==Width-1 && y==Height-1) c=L'\u2518';
            }
            result+=c;
        }
        result+=L"\r\n";
    }
    return result;
}

bool selfTest() {
    Snake g; g.step(); if(g.body[0].x!=19 || g.body.size()!=4) return false;
    g.turn(-1,0); if(g.dx!=1) return false;
    g.food=POINT{20,7}; g.step(); if(g.score!=1 || g.body.size()!=5) return false;
    auto cells=g.matrix(); if(cells[7][20]!=3 || cells[0][0]!=1) return false;
    while(!g.dead) g.step(); if(!g.dead) return false;
    std::wstring box=renderWide(g,true), plain=renderWide(g,false);
    if(box[0]!=L'\u250c' || plain[0]!=L'#' || box.size()!=size_t((Width+2)*Height)) return false;
    const char bytes[]={char(218),char(196),char(191),char(219)};
    wchar_t decoded[4]{};
    return MultiByteToWideChar(437,0,bytes,4,decoded,4)==4 &&
           std::wstring(decoded,4)==L"\u250c\u2500\u2510\u2588";
}

struct ConsoleState {
    HANDLE output=GetStdHandle(STD_OUTPUT_HANDLE);
    UINT page=GetConsoleOutputCP();
    CONSOLE_CURSOR_INFO cursor{};
    CONSOLE_SCREEN_BUFFER_INFO screen{};
    ConsoleState() {
        GetConsoleCursorInfo(output,&cursor); GetConsoleScreenBufferInfo(output,&screen);
        CONSOLE_CURSOR_INFO hidden=cursor; hidden.bVisible=FALSE; SetConsoleCursorInfo(output,&hidden);
        SetConsoleCtrlHandler(interruptHandler,TRUE);
    }
    ~ConsoleState() {
        SetConsoleOutputCP(page);
        SetConsoleTextAttribute(output,screen.wAttributes);
        SetConsoleCursorInfo(output,&cursor);
        SetConsoleCtrlHandler(interruptHandler,FALSE);
    }
};

int main(int argc,char** argv) {
    if(argc>1 && std::strcmp(argv[1],"--self-test")==0) return selfTest()?0:1;
    bool smoke=argc>1 && std::strcmp(argv[1],"--smoke-test")==0;
    HANDLE output=GetStdHandle(STD_OUTPUT_HANDLE); DWORD mode=0;
    if(!GetConsoleMode(output,&mode)) { std::fputs("Open Matrix.exe in an interactive terminal.\n",stderr); return 1; }
    {
        ConsoleState saved;
        if(saved.screen.srWindow.Right-saved.screen.srWindow.Left+1<64 ||
           saved.screen.srWindow.Bottom-saved.screen.srWindow.Top+1<23) {
            wide(output,L"Please enlarge the terminal to at least 64 columns and 23 rows.\r\n"); return 1;
        }
        Snake game; Encoding encoding=Encoding::Unicode; bool paused=true,quit=false;
        ULONGLONG last=GetTickCount64(); int frames=0;
        int nx=game.dx,ny=game.dy;
        while(!quit && !interrupted) {
            // Only one turn per movement prevents two buffered keys reversing the snake.
            while(_kbhit()) {
                int key=_getch();
                if(key==0 || key==224) {
                    key=_getch();
                    if(key==72) { nx=0;ny=-1; } if(key==80) { nx=0;ny=1; }
                    if(key==75) { nx=-1;ny=0; } if(key==77) { nx=1;ny=0; }
                } else {
                    if(key=='w'||key=='W') { nx=0;ny=-1; } if(key=='s'||key=='S') { nx=0;ny=1; }
                    if(key=='a'||key=='A') { nx=-1;ny=0; } if(key=='d'||key=='D') { nx=1;ny=0; }
                    if(key=='1') encoding=Encoding::ASCII;
                    if(key=='2') encoding=Encoding::Unicode;
                    if(key=='3') encoding=Encoding::CP437;
                    if(key==' ') paused=!paused;
                    if(key=='r'||key=='R') { game=Snake{}; nx=1; ny=0; paused=true; }
                    if(key=='q'||key=='Q'||key==27) quit=true;
                }
            }
            if(GetTickCount64()-last>=150) { game.turn(nx,ny); if(!paused) game.step(); nx=game.dx; ny=game.dy; last=GetTickCount64(); }
            if(smoke) {
                paused=false;
                if(frames==0) encoding=Encoding::ASCII;
                if(frames==20) encoding=Encoding::Unicode;
                if(frames==40) encoding=Encoding::CP437;
                if(frames==60) break;
            }
            SetConsoleOutputCP(encoding==Encoding::CP437 ? 437 : CP_UTF8);
            SetConsoleCursorPosition(output,COORD{0,0});
            SetConsoleTextAttribute(output,FOREGROUND_RED|FOREGROUND_GREEN|FOREGROUND_BLUE|FOREGROUND_INTENSITY);
            const wchar_t* name=encoding==Encoding::ASCII? L"ASCII  " : encoding==Encoding::Unicode? L"UNICODE" : L"CP437  ";
            wide(output,std::wstring(L"SNAKE / MATRIX 40 x 14 | MODE: ")+name+L" | SCORE: "+std::to_wstring(game.score)+L"    \r\n");
            SetConsoleTextAttribute(output,FOREGROUND_GREEN|FOREGROUND_BLUE|FOREGROUND_INTENSITY);
            std::wstring board=renderWide(game,encoding!=Encoding::ASCII);
            if(encoding==Encoding::CP437) {
                std::string bytes(board.size(),' ');
                int count=WideCharToMultiByte(437,0,board.data(),int(board.size()),bytes.data(),int(bytes.size()),nullptr,nullptr);
                DWORD written=0; WriteConsoleA(output,bytes.data(),count,&written,nullptr);
            } else wide(output,board);
            SetConsoleTextAttribute(output,FOREGROUND_RED|FOREGROUND_GREEN|FOREGROUND_BLUE);
            wide(output,L"ASCII: ABC xyz 0123456789 !? # @ *                        \r\n");
            wide(output,L"Unicode: Espa\u00f1ol: \u00e1\u00e9\u00ed\u00f3\u00fa \u00f1 | Box: \u250c\u2500\u2510 \u2502 \u2588                     \r\n");
            wide(output,L"1 ASCII / 2 UNICODE / 3 CP437 | WASD or arrows: move       \r\n");
            wide(output,L"SPACE: pause / play | R: restart | Q: exit                \r\n");
            wide(output,game.won? L"YOU WIN! R: restart                                     \r\n" :
                game.dead? L"GAME OVER / R: restart                                  \r\n" :
                paused? L"PAUSED / SPACE to start                                 \r\n" :
                L"PLAYING                                                \r\n");
            ++frames; Sleep(35);
        }
        SetConsoleCursorPosition(output,COORD{0,21});
    }
    wide(output,smoke ? L"MATRIX_CHARACTERS_OK\r\n" : L"Game closed. Console settings restored.\r\n");
    return 0;
}
