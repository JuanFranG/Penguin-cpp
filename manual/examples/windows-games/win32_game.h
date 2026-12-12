#pragma once
#define NOMINMAX
#include <windows.h>
#include <mmsystem.h>
#include <GL/gl.h>
#include <GL/glext.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <fstream>
#include <iterator>
#include <random>
#include <stdexcept>
#include <string>
#include <vector>

// Shared platform code for the two examples: Win32, WGL/GLSL and WinMM only.
namespace platform {
constexpr int Width = 960, Height = 720;
constexpr double Pi = 3.141592653589793;

inline std::wstring besideExecutable(const wchar_t* name) {
    wchar_t path[32768]{};
    const DWORD length = GetModuleFileNameW(nullptr, path, 32768);
    if (!length || length >= 32768) throw std::runtime_error("Cannot locate the executable directory.");
    std::wstring result(path);
    return result.substr(0, result.find_last_of(L"\\/") + 1) + name;
}

inline void writeLog(const std::wstring& path, const std::string& value) {
    // _wfopen keeps paths containing non-ASCII characters usable under Windows.
    FILE* file = _wfopen(path.c_str(), L"ab");
    if (file) { fwrite(value.data(), 1, value.size(), file); fclose(file); }
}

struct Input {
    bool held[256]{}, pressed[256]{};
    void finishFrame() { std::fill(std::begin(pressed), std::end(pressed), false); }
};

class Music {
    HWAVEOUT device = nullptr;
    WAVEHDR header{};
    std::vector<short> samples;
public:
    bool enabled = true;
    Music() = default;
    Music(const Music&) = delete;
    Music& operator=(const Music&) = delete;
    ~Music() {
        if (device) {
            waveOutReset(device);
            waveOutUnprepareHeader(device, &header, sizeof(header));
            waveOutClose(device);
        }
    }
    bool start(int transpose) {
        // Original 16-bar synth loop. No downloaded music, codecs or assets.
        constexpr int Rate = 22050, Beats = 64;
        constexpr double Beat = 60.0 / 112;
        const int melody[] = {0,7,12,7, 3,10,15,10, 5,12,17,12, 7,14,19,14};
        const int roots[] = {0,3,5,7};
        samples.resize(int(Rate * Beat * Beats));
        for (size_t i = 0; i < samples.size(); ++i) {
            const double t = double(i) / Rate, beat = t / Beat;
            const int step = int(beat * 2), bar = int(beat) / 4;
            const double phase = beat * 2 - step;
            const double note = 220 * std::pow(2., (melody[(step + bar / 4) % 16] + transpose) / 12.);
            const double bass = 55 * std::pow(2., (roots[(bar / 4) % 4] + transpose) / 12.);
            const double lead = (std::sin(2 * Pi * note * t) + .25 * std::sin(4 * Pi * note * t)) *
                                std::min(phase * 35, 1.) * std::exp(-phase * 4);
            const double pulse = beat - int(beat);
            const double kick = std::sin(2 * Pi * 48 * t - 18 * std::exp(-pulse * 14)) * std::exp(-pulse * 18);
            const double value = .14 * lead + .10 * std::sin(2 * Pi * bass * t) + .08 * kick;
            samples[i] = short(std::clamp(value, -1., 1.) * 32767);
        }
        WAVEFORMATEX format{};
        format.wFormatTag = WAVE_FORMAT_PCM; format.nChannels = 1;
        format.nSamplesPerSec = Rate; format.wBitsPerSample = 16;
        format.nBlockAlign = 2; format.nAvgBytesPerSec = Rate * 2;
        if (waveOutOpen(&device, WAVE_MAPPER, &format, 0, 0, CALLBACK_NULL) != MMSYSERR_NOERROR) {
            device = nullptr; return false;
        }
        header.lpData = reinterpret_cast<char*>(samples.data());
        header.dwBufferLength = DWORD(samples.size() * sizeof(short));
        header.dwFlags = WHDR_BEGINLOOP | WHDR_ENDLOOP; header.dwLoops = 0xffffffff;
        if (waveOutPrepareHeader(device, &header, sizeof(header)) != MMSYSERR_NOERROR) return false;
        return waveOutWrite(device, &header, sizeof(header)) == MMSYSERR_NOERROR;
    }
    bool toggle() {
        if (!device) return false;
        const MMRESULT result = enabled ? waveOutPause(device) : waveOutRestart(device);
        if (result == MMSYSERR_NOERROR) enabled = !enabled;
        return result == MMSYSERR_NOERROR;
    }
    DWORD position() const {
        if (!device) return 0;
        MMTIME time{}; time.wType = TIME_SAMPLES;
        if (waveOutGetPosition(device, &time, sizeof(time)) != MMSYSERR_NOERROR) return 0;
        return time.wType == TIME_SAMPLES ? time.u.sample : time.u.ms;
    }
};

class Host {
    HWND window = nullptr;
    HDC dc = nullptr;
    HGLRC context = nullptr;
    GLuint program = 0, glyphs = 0, boardTexture = 0;
    int viewX = 0, viewY = 0, viewW = Width, viewH = Height;
    std::wstring logPath;
    bool alive = true;

#define GL_FUNCTION(type, name) type name = nullptr
    GL_FUNCTION(PFNGLCREATESHADERPROC, createShader);
    GL_FUNCTION(PFNGLSHADERSOURCEPROC, shaderSource);
    GL_FUNCTION(PFNGLCOMPILESHADERPROC, compileShader);
    GL_FUNCTION(PFNGLGETSHADERIVPROC, getShaderiv);
    GL_FUNCTION(PFNGLGETSHADERINFOLOGPROC, getShaderInfoLog);
    GL_FUNCTION(PFNGLDELETESHADERPROC, deleteShader);
    GL_FUNCTION(PFNGLCREATEPROGRAMPROC, createProgram);
    GL_FUNCTION(PFNGLATTACHSHADERPROC, attachShader);
    GL_FUNCTION(PFNGLLINKPROGRAMPROC, linkProgram);
    GL_FUNCTION(PFNGLGETPROGRAMIVPROC, getProgramiv);
    GL_FUNCTION(PFNGLGETPROGRAMINFOLOGPROC, getProgramInfoLog);
    GL_FUNCTION(PFNGLDELETEPROGRAMPROC, deleteProgram);
    GL_FUNCTION(PFNGLUSEPROGRAMPROC, useProgram);
    GL_FUNCTION(PFNGLGETUNIFORMLOCATIONPROC, getUniformLocation);
    GL_FUNCTION(PFNGLUNIFORM1FPROC, uniform1f);
    GL_FUNCTION(PFNGLUNIFORM2FPROC, uniform2f);
    GL_FUNCTION(PFNGLUNIFORM4FPROC, uniform4f);
    GL_FUNCTION(PFNGLUNIFORM2FVPROC, uniform2fv);
#undef GL_FUNCTION

    template<class T> void load(T& function, const char* name) {
        PROC address = wglGetProcAddress(name);
        if (!address || address == reinterpret_cast<PROC>(1) || address == reinterpret_cast<PROC>(2) ||
            address == reinterpret_cast<PROC>(3) || address == reinterpret_cast<PROC>(-1))
            throw std::runtime_error(std::string("OpenGL function unavailable: ") + name);
        function = reinterpret_cast<T>(address);
    }
    GLuint shader(GLenum kind, const std::string& source) {
        GLuint id = createShader(kind);
        const char* code = source.c_str(); shaderSource(id, 1, &code, nullptr); compileShader(id);
        GLint ok = 0; getShaderiv(id, GL_COMPILE_STATUS, &ok);
        if (!ok) {
            char error[4096]{}; getShaderInfoLog(id, sizeof(error), nullptr, error);
            deleteShader(id); throw std::runtime_error(std::string("GLSL compilation failed:\n") + error);
        }
        return id;
    }
    static LRESULT CALLBACK procedure(HWND window, UINT message, WPARAM key, LPARAM data) {
        Host* self = reinterpret_cast<Host*>(GetWindowLongPtrW(window, GWLP_USERDATA));
        if (message == WM_NCCREATE) {
            self = static_cast<Host*>(reinterpret_cast<CREATESTRUCTW*>(data)->lpCreateParams);
            SetWindowLongPtrW(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
        }
        if (!self) return DefWindowProcW(window, message, key, data);
        switch (message) {
        case WM_KEYDOWN:
            if (key < 256) {
                if (!self->input.held[key]) self->input.pressed[key] = true;
                self->input.held[key] = true;
            }
            if (key == VK_ESCAPE) self->alive = false;
            return 0;
        case WM_KEYUP: if (key < 256) self->input.held[key] = false; return 0;
        case WM_KILLFOCUS:
            self->input = Input{}; self->focusLost = true; return 0;
        case WM_GETMINMAXINFO:
            reinterpret_cast<MINMAXINFO*>(data)->ptMinTrackSize = POINT{640, 480}; return 0;
        case WM_ERASEBKGND: return 1;
        case WM_CLOSE: self->alive = false; return 0;
        case WM_DESTROY: self->alive = false; PostQuitMessage(0); return 0;
        }
        return DefWindowProcW(window, message, key, data);
    }
public:
    Input input;
    Music music;
    bool focusLost = false, audioReady = false;
    float time = 0;
    Host() = default;
    Host(const Host&) = delete;
    Host& operator=(const Host&) = delete;
    ~Host() {
        if (context) {
            wglMakeCurrent(dc, context);
            if (glyphs) glDeleteLists(glyphs, 128);
            if (boardTexture) glDeleteTextures(1, &boardTexture);
            if (program) deleteProgram(program);
            wglMakeCurrent(nullptr, nullptr); wglDeleteContext(context);
        }
        if (dc && window) ReleaseDC(window, dc);
        if (window && IsWindow(window)) DestroyWindow(window);
    }
    void log(const std::string& value) { writeLog(logPath, value + "\n"); }
    void open(HINSTANCE instance, const wchar_t* title, const wchar_t* fragment, const wchar_t* logName) {
        logPath = besideExecutable(logName);
        DeleteFileW(logPath.c_str());
        WNDCLASSW type{}; type.style = CS_OWNDC; type.lpfnWndProc = procedure;
        type.hInstance = instance; type.lpszClassName = L"PenguinShaderGame";
        type.hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512));
        if (!RegisterClassW(&type)) throw std::runtime_error("Cannot register the Win32 window.");
        RECT size{0, 0, Width, Height}; AdjustWindowRect(&size, WS_OVERLAPPEDWINDOW, FALSE);
        window = CreateWindowExW(0, type.lpszClassName, title, WS_OVERLAPPEDWINDOW,
            CW_USEDEFAULT, CW_USEDEFAULT, size.right-size.left, size.bottom-size.top, nullptr, nullptr, instance, this);
        if (!window) throw std::runtime_error("Cannot create the Win32 window.");
        dc = GetDC(window);
        PIXELFORMATDESCRIPTOR pixel{}; pixel.nSize = sizeof(pixel); pixel.nVersion = 1;
        pixel.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
        pixel.iPixelType = PFD_TYPE_RGBA; pixel.cColorBits = 32;
        const int format = ChoosePixelFormat(dc, &pixel);
        if (!format || !SetPixelFormat(dc, format, &pixel)) throw std::runtime_error("No suitable OpenGL pixel format.");
        context = wglCreateContext(dc);
        if (!context || !wglMakeCurrent(dc, context)) throw std::runtime_error("Cannot create the WGL context.");
#define LOAD(name, api) load(name, api)
        LOAD(createShader,"glCreateShader"); LOAD(shaderSource,"glShaderSource");
        LOAD(compileShader,"glCompileShader"); LOAD(getShaderiv,"glGetShaderiv");
        LOAD(getShaderInfoLog,"glGetShaderInfoLog"); LOAD(deleteShader,"glDeleteShader");
        LOAD(createProgram,"glCreateProgram"); LOAD(attachShader,"glAttachShader");
        LOAD(linkProgram,"glLinkProgram"); LOAD(getProgramiv,"glGetProgramiv");
        LOAD(getProgramInfoLog,"glGetProgramInfoLog"); LOAD(deleteProgram,"glDeleteProgram");
        LOAD(useProgram,"glUseProgram"); LOAD(getUniformLocation,"glGetUniformLocation");
        LOAD(uniform1f,"glUniform1f"); LOAD(uniform2f,"glUniform2f");
        LOAD(uniform4f,"glUniform4f"); LOAD(uniform2fv,"glUniform2fv");
#undef LOAD
        for (GLenum field : {GL_VENDOR, GL_RENDERER, GL_VERSION, GL_SHADING_LANGUAGE_VERSION}) {
            const GLubyte* value = glGetString(field);
            log(value ? reinterpret_cast<const char*>(value) : "unknown GL string");
        }
        FILE* file = _wfopen(besideExecutable(fragment).c_str(), L"rb");
        if (!file) throw std::runtime_error("Shader file missing. Keep the .frag files beside the .exe.");
        std::string source; char chunk[4096]; size_t n;
        while ((n = fread(chunk, 1, sizeof(chunk), file))) source.append(chunk, n);
        fclose(file);
        GLuint vertex = shader(GL_VERTEX_SHADER,
            "#version 120\nvarying vec2 uv;void main(){uv=gl_MultiTexCoord0.xy;gl_Position=gl_Vertex;}");
        GLuint fragmentShader = 0;
        try { fragmentShader = shader(GL_FRAGMENT_SHADER, source); }
        catch (...) { deleteShader(vertex); throw; }
        program = createProgram(); attachShader(program, vertex); attachShader(program, fragmentShader);
        linkProgram(program); deleteShader(vertex); deleteShader(fragmentShader);
        GLint ok = 0; getProgramiv(program, GL_LINK_STATUS, &ok);
        if (!ok) {
            char error[4096]{}; getProgramInfoLog(program, sizeof(error), nullptr, error);
            throw std::runtime_error(std::string("GLSL link failed:\n") + error);
        }
        log("SHADERS_OK");
        glGenTextures(1, &boardTexture); glBindTexture(GL_TEXTURE_2D, boardTexture);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        glyphs = glGenLists(128);
        HFONT font = CreateFontW(23,0,0,0,FW_BOLD,FALSE,FALSE,FALSE,DEFAULT_CHARSET,
            OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,ANTIALIASED_QUALITY,DEFAULT_PITCH,L"Segoe UI");
        HGDIOBJ old = SelectObject(dc, font);
        bool fontOK = glyphs && wglUseFontBitmapsW(dc, 0, 128, glyphs);
        SelectObject(dc, old); if (font) DeleteObject(font);
        if (!fontOK) throw std::runtime_error("Cannot create the HUD font.");
        ShowWindow(window, SW_SHOW); UpdateWindow(window);
    }
    bool pump() {
        MSG message{};
        while (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
            if (message.message == WM_QUIT) alive = false;
            TranslateMessage(&message); DispatchMessageW(&message);
        }
        return alive;
    }
    void key(UINT message, WPARAM value) { SendMessageW(window, message, value, 0); }
    void resize(int w, int h) { SetWindowPos(window,nullptr,0,0,w,h,SWP_NOMOVE|SWP_NOZORDER); }
    void begin() {
        RECT size{}; GetClientRect(window, &size);
        const float scale = std::min(float(size.right) / Width, float(size.bottom) / Height);
        viewW = std::max(1, int(Width * scale)); viewH = std::max(1, int(Height * scale));
        viewX = (size.right - viewW) / 2; viewY = (size.bottom - viewH) / 2;
        glViewport(0,0,size.right,size.bottom); glClearColor(.015f,.02f,.04f,1); glClear(GL_COLOR_BUFFER_BIT);
        glViewport(viewX,viewY,viewW,viewH); useProgram(program);
        number("uTime", time); pair("uResolution", Width, Height);
    }
    void number(const char* name, float value) { uniform1f(getUniformLocation(program,name),value); }
    void pair(const char* name, float x, float y) { uniform2f(getUniformLocation(program,name),x,y); }
    void four(const char* name, float a, float b, float c, float d) { uniform4f(getUniformLocation(program,name),a,b,c,d); }
    void trail(const float* points, int count) { uniform2fv(getUniformLocation(program,"uTrail"),count,points); }
    void board(const unsigned char* pixels) {
        glBindTexture(GL_TEXTURE_2D,boardTexture);
        glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA,10,20,0,GL_RGBA,GL_UNSIGNED_BYTE,pixels);
    }
    void scene() {
        glBegin(GL_QUADS);
        glTexCoord2f(0,0); glVertex2f(-1,-1); glTexCoord2f(1,0); glVertex2f(1,-1);
        glTexCoord2f(1,1); glVertex2f(1,1); glTexCoord2f(0,1); glVertex2f(-1,1);
        glEnd(); useProgram(0);
        glMatrixMode(GL_PROJECTION); glLoadIdentity(); glOrtho(0,Width,Height,0,-1,1);
        glMatrixMode(GL_MODELVIEW); glLoadIdentity();
    }
    void text(float x, float y, const std::string& value, float r=0.8f, float g=0.9f, float b=1.f) {
        glColor3f(r,g,b); glRasterPos2f(x,y); glListBase(glyphs);
        glCallLists(GLsizei(value.size()),GL_UNSIGNED_BYTE,value.c_str());
    }
    bool screenshot(const wchar_t* name) {
        const int pitch = (viewW * 3 + 3) & ~3;
        std::vector<unsigned char> pixels(size_t(pitch) * viewH);
        glReadPixels(viewX, viewY, viewW, viewH, GL_BGR, GL_UNSIGNED_BYTE, pixels.data());
        bool varied = false;
        for (size_t i = 3; i + 2 < pixels.size(); i += 3)
            if (pixels[i] != pixels[0] || pixels[i+1] != pixels[1] || pixels[i+2] != pixels[2]) { varied = true; break; }
        BITMAPFILEHEADER header{}; header.bfType=0x4d42; header.bfOffBits=sizeof(header)+sizeof(BITMAPINFOHEADER);
        header.bfSize=DWORD(header.bfOffBits+pixels.size());
        BITMAPINFOHEADER info{}; info.biSize=sizeof(info); info.biWidth=viewW; info.biHeight=viewH;
        info.biPlanes=1; info.biBitCount=24;
        FILE* file = _wfopen(besideExecutable(name).c_str(),L"wb");
        if (!file) return false;
        bool saved = fwrite(&header,sizeof(header),1,file)==1 && fwrite(&info,sizeof(info),1,file)==1 &&
                     fwrite(pixels.data(),pixels.size(),1,file)==1;
        fclose(file); return saved && varied && glGetError()==GL_NO_ERROR;
    }
    void present() { SwapBuffers(dc); }
};

template<class Game> int run(HINSTANCE instance, const char* args, const wchar_t* title,
                             const wchar_t* fragment, const wchar_t* logName, const wchar_t* imageName,
                             int transpose) {
    if (std::strcmp(args,"--self-test")==0) return Game::selfTest() ? 0 : 1;
    const bool smoke = std::strcmp(args,"--smoke-test")==0;
    Host host;
    try {
        host.open(instance,title,fragment,logName);
        host.audioReady = host.music.start(transpose);
        host.log(host.audioReady ? "WINMM_AUDIO_OPEN_OK" : "WINMM_AUDIO_UNAVAILABLE");
        Game game; LARGE_INTEGER frequency{}, previous{};
        QueryPerformanceFrequency(&frequency); QueryPerformanceCounter(&previous);
        int frames = 0; bool muteChecked = false;
        while (host.pump()) {
            LARGE_INTEGER now{}; QueryPerformanceCounter(&now);
            const double elapsed = double(now.QuadPart-previous.QuadPart)/frequency.QuadPart;
            if (elapsed < 1./60) { Sleep(1); continue; }
            previous = now;
            const float dt = smoke ? 1.f/60 : float(std::min(elapsed,.05));
            ++frames; host.time += dt;
            if (smoke) {
                if (frames==1) host.key(WM_KEYDOWN,VK_SPACE);
                if (frames==2) host.key(WM_KEYUP,VK_SPACE);
                if (frames==10) host.key(WM_KEYDOWN,VK_LEFT);
                if (frames==20) host.key(WM_KEYUP,VK_LEFT);
                if (frames==25) host.key(WM_KEYDOWN,'M');
                if (frames==26) host.key(WM_KEYUP,'M');
                if (frames==40) host.key(WM_KEYDOWN,'M');
                if (frames==41) host.key(WM_KEYUP,'M');
                if (frames==50) host.resize(740,560);
                if (frames==65) host.resize(1100,820);
                if (frames==75) host.key(WM_KEYDOWN,VK_UP);
                if (frames==76) host.key(WM_KEYUP,VK_UP);
                if (frames==90) host.key(WM_KEYDOWN,VK_SPACE);
                if (frames==91) host.key(WM_KEYUP,VK_SPACE);
            }
            if (host.input.pressed['M']) {
                bool toggled = host.music.toggle(); muteChecked = muteChecked || toggled;
            }
            game.update(host,dt); host.focusLost=false;
            host.begin(); game.draw(host); host.input.finishFrame();
            host.text(32,695,host.audioReady ? (host.music.enabled ? "M: MUSIC ON" : "M: MUSIC OFF") : "AUDIO DEVICE UNAVAILABLE");
            host.text(710,695,"WIN32 / GLSL / WINMM");
            if (smoke && frames==120) {
                const bool image = host.screenshot(imageName);
                host.log(image ? "FRAMEBUFFER_OK" : "FRAMEBUFFER_FAILED");
                host.log("AUDIO_POSITION="+std::to_string(host.music.position()));
                host.log(muteChecked ? "MUSIC_TOGGLE_OK" : "MUSIC_TOGGLE_UNAVAILABLE");
                host.log(game.smokeOK() ? "GAME_INPUT_OK" : "GAME_INPUT_FAILED");
                return image && game.smokeOK() ? 0 : 2;
            }
            host.present();
        }
        return 0;
    } catch (const std::exception& error) {
        host.log(error.what());
        if (!smoke) MessageBoxA(nullptr,error.what(),"Penguin shader demo",MB_OK|MB_ICONERROR);
        return 1;
    }
}
} // namespace platform
