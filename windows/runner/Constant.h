#ifndef CONSTANT_H
#define CONSTANT_H

class Constant
{
public:
    static const int PABNORMALLIMB = 2;
    static const int TOTAL_SAMPLES_PER_LEAD = 2400;
    static const int TOTAL_LEADS = 12;
    static const int AQRSPAUSE = 40;
    static const int AQRSTHRESH = 102;
    static const int THRESHOLD_QRS_VALUE = 51;
    static const int AQRSWIDMIN = 10;
    static const int AQRSWIDMAX = 40;
    static const int AQRSTALL = 800;
    static const int MINFLATH = 8;
    static const int MINFLATV = 28;
    static const int MAXFLATV = 75;
    static const int NORMAL_QRS_WIDTH = 29;
    static const int MINIMUM_QRS_WIDTH = 6;
    static const int MAXIMUM_QRS_WIDTH = 40;
    static const int TOTAL_ANALYSIS_TIME = 10;
    static const int MIN_MED_WIDTH = 112;
    static const int MAX_MED_WIDTH = 360;
    // static const int TRUE = 1;
    // static const int FALSE = 0;
    static const int TEAK_PER_SECOND = 240;
    static const int MAXIMUM_RR_INTERVAL = 360;
    static const int MINIMUM_RR_INTERVAL = 56;
    static const int RHYTHM_LEAD1 = 5;
    static const int RHYTHM_LEAD2 = 10;
    static const int RHYTHM_LEAD3 = 11;
    static const int POSTJ_POINT = 7;
    static const int POINT_Q = 1;
    static const int MAXIMUM_POINT = 2;
    static const int POINT_J = 3;
    static const int POINT_ST = 4;
    static const int T_ENDPOINT = 5;
    static const int PTPON = 6;
    static const int PTPEND = 7;
    static const int MAX_QRS_COUNT = 50;
    static const int LEFT_OF_Q_POINT = 32;
    static const int SUMAVCNT = 3;
    static const int MAXFAULT = 3;
    static const int EXPAMEDS = 1;
    static const int TOTAL_RHYTHM_LEADS = 3;
    static const int TSTICK = 12;
    static const int TSTICKL = 10;
    static const int TSLOPDIV = 5;
    static const int TSLOPMIN = 25;
};

#endif // CONSTANT_H
