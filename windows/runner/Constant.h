#pragma once

struct Constant
{
    // Use 'static const' instead of 'static constexpr' for older compilers
    static const int PABNORMALLIMB = 2;
    static const int TOTAL_SAMPLES_PER_LEAD = 2400;
    static const int TOTAL_LEADS = 12;
    // static const int TOTAL_RHYTHM_LEADS = 3; // commented in original, so commented here too
    static const int AQRSPAUSE = 40;
    // AQRSTHRESH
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

    static const int CONST_TRUE = 1;
    static const int CONST_FALSE = 0;
    static const int TEAK_PER_SECOND = 240;
    static const int MAXIMUM_RR_INTERVAL = 360;
    static const int MINIMUM_RR_INTERVAL = 56; // Refractory period assumed 240msec change on 22/03/06
    static const int RHYTHM_LEAD1 = 5;         // indicates Lead aVF as rhythm lead
    static const int RHYTHM_LEAD2 = 10;        // indicates Lead V5 as rhythm lead
    static const int RHYTHM_LEAD3 = 11;        // indicates Lead V6 as rhythm lead
    static const int POSTJ_POINT = 7;          // sets the default value for postj point in CST setup.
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
    static const int TSLOPMAX = 65;
    static const int TWIDMIN = 20;
    static const int TWIDMAX = 100;
    static const int PSTICK = 8;
    static const int PSTICKL = 8;
    static const int PSLOPE = 30;
    static const int PWIDMIN = 14;
    static const int PWIDMAX = 50;
    static const int TUP = 0;
    static const int TINV = 1;
    static const int TBI = 2;
    static const int PUP = 0;
    static const int PINV = 1;
    static const int PBI = 2;
    static const int pqrsok = 1;
    static const int MAXRINT = 48;
    static const int MAXSEP = 25;

    static const int NORMAL = 0;       // normal ecg
    static const int UNDETERMINED = 1; // Unable to interpret the ECG
    static const int SIN_RHY = 2;      // normal sinus rhythm

    /* HYPERTROPHY */
    static const int HYP_LA = 2;  // left atrial hypertrophy
    static const int HYP_RA = 3;  // right atrial hypertrophy
    static const int HYP_LV = 4;  // left ventricular hypertrophy
    static const int HYP_RV = 5;  // right ventricular hypertrophy
    static const int HYP_BIV = 6; // left and right ventricular hypertrophy

    /* RHYTHM */
    static const int SIN_BRADY = 7;    // sinus bradycardia
    static const int SIN_TACHY = 8;    // sinus tachycardia
    static const int SIN_ARRHY = 9;    // sinus arrhythmia
    static const int AT_ECT = 10;      // atrial ectopic
    static const int S_VEN_TACHY = 11; // supraventricular tachycardia
    static const int VPB = 12;         // ventricular premature beat
    static const int BI_VPB = 13;      // bigemini ventricular premature beat
    static const int TRI_VPB = 14;     // trigemini ventricular premature beat
    static const int VEN_TACHY = 15;   // ventricular tachycardia
    // S_VEN_ARRHY = 16; commented in Java, so omitted

    static const int AT_FLUT = 16; // atrial flutter

    /* CONDUCTION DEFECTS */
    static const int F_AVB = 17;    // first degree AV block
    static const int S_AVB = 18;    // second degree AV block
    static const int T_AVB = 19;    // third degree AV block
    static const int LBBB = 20;     // left bundle branch block
    static const int RBBB = 21;     // right bundle branch block
    static const int INC_RBBB = 22; // incomplete right bundle branch block
    static const int LAHB = 23;     // left anterior hemi block
    static const int LPHB = 24;     // left posterior hemi block
    static const int BBBB = 25;     // bilateral bundle branch block
    static const int TRI_BBB = 26;  // trifascicular bundle branch block

    /* MYOCARDIAL INFARCTION */
    static const int ANTLAT_INFA = 27;  // anterolateral myocardial infarction
    static const int ANTSEP_INFA = 28;  // anteroseptal myocardial infarction
    static const int APICAL_INFA = 29;  // apical myocardial infarction
    static const int POSTINF_INFA = 30; // posteroinferior myocardial infarction
    static const int POSTLAT_INFA = 31; // posterolateral myocardial infarction

    /* MYOCARDIAL INJURY */
    static const int ANTLAT_MYO_INJU = 32;  // anterolateral myocardial injury
    static const int ANTSEP_MYO_INJU = 33;  // anteroseptal myocardial injury
    static const int APICAL_MYO_INJU = 34;  // apical myocardial injury
    static const int POSTINF_MYO_INJU = 35; // posteroinferior myocardial injury
    static const int POSTLAT_MYO_INJU = 36; // posterolateral myocardial injury

    /* SUBENDOCARDIAL INJURY */
    static const int ANTSEP_SUB_INJU = 37;  // anteroseptal subendocardial injury
    static const int ANTLAT_SUB_INJU = 38;  // anterolateral subendocardial injury
    static const int LATERAL_SUB_INJU = 39; // lateral subendocardial injury

    /* MYOCARDIAL ISCHEMIA */
    static const int ANTSEP_ISCH = 40;   // anteroseptal myocardial ischemia
    static const int ANTLAT_ISCH = 41;   // anterolateral myocardial ischemia
    static const int LATERAL_ISCH = 42;  // lateral myocardial ischemia
    static const int INFERIOR_ISCH = 43; // inferior myocardial ischemia
    static const int GEN_INFA = 44;      // general myocardial infarction
    static const int ABNORMAL = 45;      // possibly abnormal ECG

    static const int S_VEN_ARRHY = 10;
    static const int HISTORY = 12; // History of data for filtering techniques

    /* Newly added for AnaMore.cpp */
    static const int QAXISL = 20;        // Left axis deviation
    static const int QAXISR = 21;        // Right axis deviation
    static const int QRSCHEST = 7;       // Abnormal QRS complex in chest leads
    static const int VAT = 19;           // Abnormal VAT
    static const int NO_P = 1;           // No P wave detected in 4 or more leads
    static const int PABNORMALAUG = 3;   // P wave abnormality augmented limb leads
    static const int PABNORMALCHEST = 4; // P wave abnormality chest leads
    static const int QRSINT = 17;        // Abnormal QRS interval
    static const int QRSLIMB = 5;        // Abnormal QRS complex in limb leads
    static const int STSLOPLIMB = 14;    // ST abnormality in limb leads
    static const int STSLOPAUG = 15;     // ST abnormality in augmented limb leads
    static const int STSLOPCHEST = 16;   // ST abnormality in chest leads
    static const int HRABNORMAL = 0;     // Abnormal heart rate
    static const int RRDIFF = 22;        // Irregular rhythm
    static const int TTYPE = 8;          // TTYPE abnormality
    static const int TLIMB = 9;          // Abnormal T wave in limb leads
    static const int TCHEST = 10;        // Abnormal T wave in chest leads
    static const int PR_INT = 23;        // Abnormal PR interval

    // For floating point constants, use static const with initialization
    static const double PI; // Declared here, defined in .cpp file

    static const int OTHER_NORMAL = 24; // otherwise normal ECG

    /* Types Of reports available */
    static const int MAINREPORT = 1;
    static const int SUMMARYREPORT = 2;
    static const int DETANAREPORT = 3;
    static const int LINKED_MEDIANS = 4;
    static const int BASELINE_PEAKEX = 5;
    static const int BASELINE_MAXSTDEP = 6;
    static const int BASELINE_MAXSTELE = 7;
    static const int MAXST_LINKED_MEDIANS = 8;
    static const int MAXSTELE_LINKED_MEDIANS = 9;
    static const int ST_TRENDS = 10;
    static const int TABMED_SUMMARY = 11;
    static const int EECGSUMMARY_REPORT = 12;
    static const int HRBP_TRENDS_REPORT = 13;
    static const int MEDIAN_SUMMARY = 15;
    static const int EECG_CURRENT_RAW_DATA = 16;
    static const int EECG_CURRENT_LINKED_MEDIAN_DATA = 17;
    static const int EECG_STORED_ONLINE_ECG_REPORTS = 18;

    /* For EECG */
    static const int TEN_SECONDS = 10;    // value indicates 10 seconds
    static const int ONE_MINUTE = 60;     // value indicates 60 seconds means 1 minute
    static const int TWO_MINUTES = 120;   // value indicates 120 seconds means 2 minutes
    static const int THREE_MINUTES = 180; // value indicates 180 seconds means 3 minutes

    static const int BYTES_SET = 17478;
    static const int USER_INTERVALS = 20;
    static const int HR_COUNT = 250;
    static const int BP_COUNT = 250;
};