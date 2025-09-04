#pragma once

// Equivalent of the Java 'AnalysisObjectConstant' class in C++
struct AnalysisObjectConstant
{
    static constexpr int TOTAL_LEADS = 12;
    static constexpr int POINT_Q = 1;
    static constexpr int POINT_J = 3;
    static constexpr int TEAK_PER_SECOND = 240;
    static constexpr int NAMSIZ = 64;
    static constexpr int TRACEWID = 2400;
    static constexpr int MAXTRACE = 12;

    // FOR INTERPRETATION
    static constexpr int MAXSEP = 26;
    static constexpr int MAXRINT = 47;
    static constexpr int TUP = 0;
    static constexpr int TINV = 1;
    static constexpr int TBI = 2;
    static constexpr int PUP = 0;
    static constexpr int PINV = 1;
    static constexpr int PBI = 2;
    static constexpr int QRSWID = 10;     // 5
    static constexpr int QRSWIDMAX = 50;  // 25
    static constexpr int QRSTHRESH = 100; // old 100
    static constexpr int SLOPENIL = 30;   // old 20, incremented for noisy waveform
    static constexpr int PSLOPE = 20;
    static constexpr int PSTICK = 8;
    static constexpr int PWIDMIN = 14;
    static constexpr int PWIDMAX = 40;
    static constexpr int PHITMIN = 40;
    static constexpr int TSTICK = 12; // initial 24 to 12 (see comment)
    static constexpr int TSLOPDIV = 5;
    static constexpr int TSLOPMIN = 25;
    static constexpr int TSLOPMAX = 65;
    static constexpr int TSTICKL = 12;
    static constexpr int TSEARCHL = 20;
    static constexpr int TSEARCHR = 120;
    static constexpr int TWIDMIN = 28;
    static constexpr int TWIDMAX = 100;
    static constexpr int THITMIN = 40;
    static constexpr int TICKPERSEC = 240;
    static constexpr int PSTICKL = 8;

    static constexpr int QON = 1;
    static constexpr int Q = 2;
    static constexpr int R = 3;
    static constexpr int S = 4;
    static constexpr int R_ = 5;
    static constexpr int S_ = 6;
    static constexpr int J = 7;
    static constexpr int ST = 8;
    static constexpr int PON = 9;
    static constexpr int PPEAK = 10;
    static constexpr int PEND = 11;
    static constexpr int TEND = 12;

    static constexpr int NORMAL_QRS_WIDTH = 29;
};
