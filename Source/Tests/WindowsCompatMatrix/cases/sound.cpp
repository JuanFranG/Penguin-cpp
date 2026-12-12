// Sound: PlaySound from memory and waveOut. Needs -lwinmm, like Dev-C++.
#include <windows.h>
#include <mmsystem.h>
#include <math.h>
#include <string.h>
#include <vector>
#include "check.h"

int main()
{
    const int rate = 22050, samples = rate / 5;
    std::vector<unsigned char> wav(44 + samples * 2);
    unsigned char *p = wav.data();
    auto u32 = [](unsigned char *d, unsigned v) { memcpy(d, &v, 4); };
    auto u16 = [](unsigned char *d, unsigned short v) { memcpy(d, &v, 2); };
    memcpy(p, "RIFF", 4); u32(p + 4, (unsigned)wav.size() - 8); memcpy(p + 8, "WAVEfmt ", 8);
    u32(p + 16, 16); u16(p + 20, 1); u16(p + 22, 1); u32(p + 24, rate); u32(p + 28, rate * 2);
    u16(p + 32, 2); u16(p + 34, 16); memcpy(p + 36, "data", 4); u32(p + 40, samples * 2);
    for (int i = 0; i < samples; ++i) {
        short s = (short)(8000 * sin(2 * 3.14159265 * 440 * i / rate));
        memcpy(p + 44 + i * 2, &s, 2);
    }

    UINT devices = waveOutGetNumDevs();
    printf("INFO sound.waveOutGetNumDevs %u\n", devices);
    BOOL played = PlaySoundA((LPCSTR)wav.data(), NULL, SND_MEMORY | SND_SYNC | SND_NODEFAULT);
    // Without an audio device Windows also returns FALSE; record both facts.
    printf("INFO sound.PlaySoundA returned %d\n", (int)played);
    CHECK("sound.PlaySoundA_links_and_returns", devices == 0 || played);

    WAVEFORMATEX fmt = {WAVE_FORMAT_PCM, 1, (DWORD)rate, (DWORD)rate * 2, 2, 16, 0};
    HWAVEOUT out;
    MMRESULT opened = waveOutOpen(&out, WAVE_MAPPER, &fmt, 0, 0, CALLBACK_NULL);
    printf("INFO sound.waveOutOpen result %u\n", opened);
    if (opened == MMSYSERR_NOERROR) {
        WAVEHDR hdr = {};
        hdr.lpData = (LPSTR)(wav.data() + 44);
        hdr.dwBufferLength = samples * 2;
        waveOutPrepareHeader(out, &hdr, sizeof hdr);
        waveOutWrite(out, &hdr, sizeof hdr);
        DWORD t0 = GetTickCount();
        while (!(hdr.dwFlags & WHDR_DONE) && GetTickCount() - t0 < 5000) Sleep(20);
        CHECK("sound.waveOutWrite_done", hdr.dwFlags & WHDR_DONE);
        waveOutUnprepareHeader(out, &hdr, sizeof hdr);
        waveOutClose(out);
    } else {
        CHECK("sound.waveOutOpen_without_device", devices == 0);
    }
    return matrix_done();
}
