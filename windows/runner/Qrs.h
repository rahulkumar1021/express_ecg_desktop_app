#pragma once

#include <vector>
#include <string>
#include "EcgsLeadData.h"
#include "NegativelPositiveQrs.h"
#include "AnalysisSetup.h"
#include "InterpretationResult.h"
#include "Interpretation1.h"
#include "Axis.h"
#include "Constant.h"
#include "MedianDataDetails.h"

class QRS
{
public:
    QRS();
    ~QRS() = default;

    void init(const std::vector<EcgsLeadData> &_12leadArray5000);

    static std::vector<EcgsLeadData> convert5000To2400(const std::vector<EcgsLeadData> &data10sec);
    static std::vector<EcgsLeadData> convert2400To800(const std::vector<EcgsLeadData> &data10sec);

    InterpretationResult findPositiveNegativeQrs();
    NegativelPositiveQrs QRSdetection(const std::vector<EcgsLeadData> &msAnaDataDifference, int LNo, int i);
    int getabsvalue(int value);
    EcgsLeadData getdiff(const EcgsLeadData &a, const EcgsLeadData &b);
    void rs_qs_wave_detection_auto(const std::vector<EcgsLeadData> &msAnalysisArray, int k);
    void FindQRSComplex(const std::vector<EcgsLeadData> &msAnalysisArray);
    void findMedianData(int iLeadName, const std::vector<EcgsLeadData> &msAnalysisArray, int iLeadNamei);
    void dynamicMedianSelection();
    InterpretationResult DetailedAnalysis(const std::vector<EcgsLeadData> &msAnalysisArray);

private:
    // Static variable
    static int msTotalQRSComplex;

    // Member variables
    int counter = 0;
    double commonhret = 0.0;
    int val = 0;
    int iHistoryDataSize = 0;
    int iDone0 = 0;
    int iPositiveAt = 0;
    int iNegativeAt = 0;
    int iPosQrsCount = 0;
    float iCount = 0.0f;
    int iNegQrsCount = 0;
    int lTotalPosQrs = 0;
    int lTotalNegQrs = 0;

    std::vector<int> iPosQrsLead;
    std::vector<int> iNegQrsLead;
    std::vector<int> iQrsLead;
    std::vector<EcgsLeadData> msAnaDataDifference;
    bool iDone = false;
    int TOTAL_lEADS = 12;

    std::vector<NegativelPositiveQrs> NParray;

    std::vector<int> msTraceRhythmLeads;
    std::vector<bool> msTraceQrs;
    bool mbMonoPhasicLeads = true;

    std::vector<double> msAbsoluteAnaDataDifference;
    std::vector<double> msAnaPoints;
    std::vector<double> msAnaRhythmCheck;

    double minflatv = 0.0;
    int msTraceAllQrst = 0;
    std::string LOG_TAG = "QRS_LOGS";

    AnalysisSetup moAnaSetup;
    bool iQrsDet = false;
    bool giLog = false;

    std::vector<double> mlMedDataSummation;

    double msFault = 0.0;
    double msWidth = 0.0;
    double msMiddlePoint = 0.0;

    float msRRInterval = 0.0f;

    double msStAmplitude = 0.0;
    double msStSlope = 0.0;

    std::vector<double> miMedData;
    std::vector<double> mcPoints;

    std::vector<double> msQPoint;
    std::vector<double> msMaximumPoint;
    std::vector<double> msPosPoint;
    std::vector<double> msNegPoint;

    std::vector<bool> msQrsCheck;

    std::vector<EcgsLeadData> samples2400;

    std::vector<MedianDataDetails> moMedDataDetails;

    int msPostJpoint = 0;
    bool mbOk = false;
    int msMinRRInterval = 0;
    int msMaxRRInterval = 0;
    float msHeartRate = 0.0f;
    float msTotalPVC = 0.0f;
    float msQRSWidth = 0.0f;
    float msStartOfQRSComplex = 0.0f;
    Axis opAxis{0, 0, 0};

    // Add other members and methods as needed.
};
