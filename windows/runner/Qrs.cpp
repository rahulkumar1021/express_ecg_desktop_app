#include "QRS.h"
#include "Constant.h"
#include "NegativelPositiveQrs.h"
#include <vector>
#include <cmath>
#include <iostream>
#include "Interpretation1.h"
#include "Axis.h"
#include "InterpretationResult.h"
#include <algorithm>

int QRS::msTotalQRSComplex = 0;

QRS::QRS() : moAnaSetup(Constant::POSTJ_POINT)
{
    // Optional constructor code
}

std::vector<EcgsLeadData> QRS::convert5000To2400(const std::vector<EcgsLeadData> &data10sec)
{
    std::vector<EcgsLeadData> outputArray;
    outputArray.reserve(2400);

    if (!data10sec.empty())
    {
        // Match Java logic exactly: take odd indices that are not multiples of 25
        int counter = 0;
        for (size_t i = 0; i < data10sec.size() && counter < 2400; ++i)
        {
            if ((i % 2) != 0) // odd indices
            {
                if ((i % 25) != 0) // not multiples of 25
                {
                    outputArray.push_back(data10sec[i]);
                    counter++;
                }
            }
        }
    }
    return outputArray;
}
std::vector<EcgsLeadData> QRS::convert2400To800(const std::vector<EcgsLeadData> &data10sec)
{
    std::vector<EcgsLeadData> outputArray;

    if (!data10sec.empty())
    {
        for (size_t i = 0; i < data10sec.size(); ++i)
        {
            if ((i % 2) != 0 && (i % 3) != 0 && (i % 20) != 0)
            {
                outputArray.push_back(data10sec[i]);
            }
        }
    }
    return outputArray;
}

void QRS::init(const std::vector<EcgsLeadData> &_12leadArray5000)
{
    samples2400 = convert5000To2400(_12leadArray5000);
    iHistoryDataSize = static_cast<int>(samples2400.size());

    // Initialize all variables to match Java exactly
    msFault = 0.0;
    msWidth = 0.0;
    msMiddlePoint = 0.0;
    msRRInterval = 0.0f;
    msStAmplitude = 0.0;
    msStSlope = 0.0;

    // FIX: Initialize counter to 0 (missing in C++)
    counter = 0;

    // Initialize boolean flags
    mbMonoPhasicLeads = true;
    iQrsDet = false;
    giLog = false;

    // FIX: Clear and resize all arrays with proper initialization
    miMedData.clear();
    miMedData.resize(Constant::MAX_MED_WIDTH, 0.0);

    mcPoints.clear();
    mcPoints.resize(Constant::MAX_MED_WIDTH, 0.0);

    // FIX: Resize to iHistoryDataSize, not constant size
    msAnaPoints.clear();
    msAnaPoints.resize(iHistoryDataSize, 0.0);

    msAnaRhythmCheck.clear();
    msAnaRhythmCheck.resize(iHistoryDataSize, 0.0);

    msAbsoluteAnaDataDifference.clear();
    msAbsoluteAnaDataDifference.resize(iHistoryDataSize, 0.0);

    // FIX: Initialize QRS arrays properly
    msQPoint.clear();
    msQPoint.resize(Constant::MAX_QRS_COUNT, 0.0);

    msMaximumPoint.clear();
    msMaximumPoint.resize(Constant::MAX_QRS_COUNT, 0.0);

    msPosPoint.clear();
    msPosPoint.resize(Constant::MAX_QRS_COUNT, 0.0);

    msNegPoint.clear();
    msNegPoint.resize(Constant::MAX_QRS_COUNT, 0.0);

    msQrsCheck.clear();
    msQrsCheck.resize(Constant::MAX_QRS_COUNT, false);

    mlMedDataSummation.clear();
    mlMedDataSummation.resize(Constant::MAX_MED_WIDTH, 0.0);

    msTraceQrs.clear();
    msTraceQrs.resize(Constant::TOTAL_LEADS, false);

    msTraceRhythmLeads.clear();
    msTraceRhythmLeads.resize(Constant::TOTAL_RHYTHM_LEADS, 0);

    // Initialize median data details
    moMedDataDetails.clear();
    moMedDataDetails.reserve(Constant::TOTAL_LEADS);
    for (int i = 0; i < Constant::TOTAL_LEADS; i++)
    {
        moMedDataDetails.emplace_back(0, 0, 0, 0, 0, false, 0);
    }

    // Initialize analysis setup with correct constant
    moAnaSetup = AnalysisSetup(Constant::POSTJ_POINT);

    std::cout << LOG_TAG << ": QRS initialized with " << iHistoryDataSize << " samples" << std::endl;
}

InterpretationResult QRS::findPositiveNegativeQrs()
{
    // Clear and initialize difference array
    msAnaDataDifference.clear();
    // Add dummy zero-initialized EcgsLeadData at start
    msAnaDataDifference.emplace_back(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

    // Initialize AnalysisSetup instance with the POSTJ_POINT constant
    moAnaSetup = AnalysisSetup(Constant::POSTJ_POINT);

    // Compute difference between consecutive samples
    for (int j = 1; j < iHistoryDataSize; ++j)
    {
        const EcgsLeadData &a = samples2400[j];
        const EcgsLeadData &b = samples2400[j - 1];
        msAnaDataDifference.push_back(getdiff(a, b));
    }

    // Detect positive and negative QRS complexes for each lead
    for (int i = 0; i < Constant::TOTAL_LEADS; ++i)
    {
        int Lead = i + 1;
        NegativelPositiveQrs nPObject = QRSdetection(msAnaDataDifference, Lead, i);
        NParray.push_back(nPObject);
    }

    iQrsDet = true; // Assumed logic; you may want to control this dynamically

    if (iQrsDet)
    {
        rs_qs_wave_detection_auto(samples2400, iHistoryDataSize);
    }
    else
    {
        // Your original Java code commented this out:
        // //module.exports.qs_wave_detection_RHYTHM(i);
        // Implement rhythm detection here if needed
    }

    FindQRSComplex(samples2400);

    for (int i = 0; i < Constant::TOTAL_LEADS; ++i)
    {
        int Lead = i + 1;
        if (giLog)
        {
            // Replace with your project's logging or std::cout
            // Example:
            // std::cout << "L" << Lead << std::endl;
        }
        findMedianData(Lead, samples2400, i);
    }

    dynamicMedianSelection();

    return DetailedAnalysis(samples2400);
}

NegativelPositiveQrs QRS::QRSdetection(const std::vector<EcgsLeadData> &msDataDifference, int LNo, int i)
{
    // const bool giLog = false; // set true to enable logs

    iCount = 0;
    std::vector<float> lPositiveQrs = {0.0f};
    std::vector<float> lNegativeQrs = {0.0f};

    int k = 0, l = 0;
    iDone = false;

    for (int j = 0; j < iHistoryDataSize; j++)
    {
        float leadValue = static_cast<float>(std::abs(msDataDifference[j].getValueByLeadName(LNo)));

        if (leadValue >= Constant::AQRSTHRESH) // Threshold check, e.g., 102
        {
            iDone = false;

            for (k = j; !iDone && k < (iHistoryDataSize - Constant::AQRSPAUSE); k++)
            {
                // Inner loop to check continuous below-threshold for AQRSPAUSE samples
                for (l = 0; l < Constant::AQRSPAUSE &&
                            std::abs(msDataDifference[k + l].getValueByLeadName(LNo)) < Constant::AQRSTHRESH;
                     l++)
                {
                    // Empty body - just iterating
                }
                if (l == Constant::AQRSPAUSE)
                {
                    iDone = true;
                }
            }

            if (giLog)
            {
                std::cout << LOG_TAG << ": Found AQRSTHRESH at '" << j << "' Width '" << (k - j) << "'" << std::endl;
            }

            // Check if width criteria satisfied
            if (iDone && (k - j) > Constant::AQRSWIDMIN && (k - j) < Constant::AQRSWIDMAX)
            {
                if (giLog)
                {
                    std::cout << LOG_TAG << ": Width Criteria Satisfied" << std::endl;
                }

                iPositiveAt = j;
                iNegativeAt = j;

                // Find positive max and negative min within window [j+1, k)
                for (l = j + 1; l < k; l++)
                {
                    if (msDataDifference[iPositiveAt].getValueByLeadName(LNo) < msDataDifference[l].getValueByLeadName(LNo))
                    {
                        iPositiveAt = l;
                    }
                    if (msDataDifference[iNegativeAt].getValueByLeadName(LNo) > msDataDifference[l].getValueByLeadName(LNo))
                    {
                        iNegativeAt = l;
                    }
                }

                if (giLog)
                {
                    std::cout << LOG_TAG << ": PositiveAt '" << iPositiveAt << "' NegativeAt '" << iNegativeAt << "'" << std::endl;
                }

                // Aggregate positive or negative QRS based on which occurs first
                if (iPositiveAt < iNegativeAt)
                {
                    lPositiveQrs[0] += static_cast<float>(msDataDifference[iPositiveAt].getValueByLeadName(LNo));
                }
                else
                {
                    lNegativeQrs[0] += static_cast<float>(std::abs(msDataDifference[iNegativeAt].getValueByLeadName(LNo)));
                }

                iCount++;
                j = k + Constant::AQRSPAUSE - 1; // Skip ahead
            }
            else
            {
                j = k; // Move j forward to k
            }
        }
    }

    if (iCount != 0)
    {
        lPositiveQrs[0] /= iCount;
        lNegativeQrs[0] /= iCount;

        if (giLog)
        {
            std::cout << LOG_TAG << ": Count " << iCount << std::endl;
        }
    }
    else
    {
        // If count is zero, values remain zero - no action needed here
    }

    if (giLog)
    {
        std::cout << LOG_TAG << ": Count " << iCount << " lPositiveQrs " << lPositiveQrs[0]
                  << " lNegativeQrs " << lNegativeQrs[0] << std::endl;
    }

    return NegativelPositiveQrs(lNegativeQrs[0], lPositiveQrs[0]);
}

int QRS::getabsvalue(int value)
{
    return (std::abs(value) < Constant::AQRSTHRESH) ? 0 : value;
}

EcgsLeadData QRS::getdiff(const EcgsLeadData &a, const EcgsLeadData &b)
{
    return EcgsLeadData(
        getabsvalue(a.getL1() - b.getL1()),
        getabsvalue(a.getL2() - b.getL2()),
        getabsvalue(a.getL3() - b.getL3()),
        getabsvalue(a.getL4() - b.getL4()),
        getabsvalue(a.getL5() - b.getL5()),
        getabsvalue(a.getL6() - b.getL6()),
        getabsvalue(a.getL7() - b.getL7()),
        getabsvalue(a.getL8() - b.getL8()),
        getabsvalue(a.getL9() - b.getL9()),
        getabsvalue(a.getL10() - b.getL10()),
        getabsvalue(a.getL11() - b.getL11()),
        getabsvalue(a.getL12() - b.getL12()));
}

// Fix 1: Correct the rs_qs_wave_detection_auto method
void QRS::rs_qs_wave_detection_auto(const std::vector<EcgsLeadData> &msAnalysisArray, int /*k*/)
{
    giLog = false;
    lTotalPosQrs = 0;
    iPosQrsCount = 0;

    if (giLog)
        std::cout << LOG_TAG << ": rs_qs_wave_detection_auto" << std::endl;

    iPosQrsLead.clear();
    iPosQrsLead.resize(Constant::TOTAL_RHYTHM_LEADS, -1);

    // RS wave detection (fix: use set for iPosQrsLead & keep structure as Java)
    for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
    {
        val = 0;
        for (int j = 0; j < Constant::TOTAL_LEADS; j++)
        {
            NegativelPositiveQrs NParrayObject = NParray[j];
            if (giLog)
                std::cout << LOG_TAG << ": RS wave lPositiveQrs['" << j << "']='" << NParrayObject.getP() << "'" << std::endl;

            if (val < NParrayObject.getP())
            {
                val = static_cast<int>(NParrayObject.getP());
                iPosQrsLead[i] = j;
            }
        }
        if (giLog)
            std::cout << LOG_TAG << ": RS wave val= '" << val << "'" << std::endl;
        if (val > 0)
        {
            if (giLog)
                std::cout << LOG_TAG << ": Found '" << iPosQrsLead[i] << "', PositiveQRS is '" << val << "'" << std::endl;
            lTotalPosQrs += val;
            NParray[iPosQrsLead[i]].setP(0);
            iPosQrsCount++;
        }
    }
    if (giLog)
        std::cout << LOG_TAG << ": TotalPosQRS '" << lTotalPosQrs << "' PosQRSCount '" << iPosQrsCount << "'" << std::endl;

    lTotalNegQrs = 0;
    iNegQrsCount = 0;
    iNegQrsLead.clear();
    iNegQrsLead.resize(Constant::TOTAL_RHYTHM_LEADS, -1);

    // QS wave detection
    for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
    {
        val = 0;
        for (int j = 0; j < Constant::TOTAL_LEADS; j++)
        {
            NegativelPositiveQrs nObject = NParray[j];
            if (giLog)
                std::cout << LOG_TAG << ": QS wave lNegativeQrs['" << j << "']='" << nObject.getN() << "'" << std::endl;
            if (val < nObject.getN())
            {
                val = static_cast<int>(nObject.getN());
                iNegQrsLead[i] = j;
            }
        }
        if (giLog)
            std::cout << LOG_TAG << ": QS wave val='" << val << "'" << std::endl;
        if (val > 0)
        {
            if (giLog)
                std::cout << LOG_TAG << ": Found '" << iNegQrsLead[i] << "' NegativeQRS is '" << val << "'" << std::endl;
            lTotalNegQrs += val;
            NParray[iNegQrsLead[i]].setN(0);
            iNegQrsCount++;
        }
    }
    if (giLog)
        std::cout << LOG_TAG << ": TotalNegQRS '" << lTotalNegQrs << "' NegQRSCount '" << iNegQrsCount << "'" << std::endl;

    iQrsLead.clear();
    if (iPosQrsCount == Constant::TOTAL_RHYTHM_LEADS && iNegQrsCount == Constant::TOTAL_RHYTHM_LEADS)
    {
        if (giLog)
            std::cout << LOG_TAG << ": (1) iPosQrsCount= '" << iPosQrsCount << "' iNegQrsCount= '" << iNegQrsCount << "'" << std::endl;
        if (lTotalPosQrs > lTotalNegQrs)
        {
            if (giLog)
            {
                std::cout << LOG_TAG << ": (1-1) lTotalPosQrs='" << lTotalPosQrs << "'\tlTotalNegQrs='" << lTotalNegQrs << "'" << std::endl;
                std::cout << LOG_TAG << ": Equal count, RS wins" << std::endl;
            }
            for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
                iQrsLead.push_back(iPosQrsLead[i]);
            msTraceAllQrst = (lTotalPosQrs > Constant::AQRSTALL) ? lTotalPosQrs : 0;
        }
        else
        {
            if (giLog)
            {
                std::cout << LOG_TAG << ": (1-2) lTotalPosQrs='" << lTotalPosQrs << "'\tlTotalNegQrs='" << lTotalNegQrs << "'" << std::endl;
                std::cout << LOG_TAG << ": Equal count, QS wins" << std::endl;
            }
            for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
                iQrsLead.push_back(iNegQrsLead[i]);
            msTraceAllQrst = (lTotalNegQrs > Constant::AQRSTALL) ? lTotalNegQrs : 0;
        }
    }
    else if (iPosQrsCount == Constant::TOTAL_RHYTHM_LEADS && iNegQrsCount < Constant::TOTAL_RHYTHM_LEADS)
    {
        if (giLog)
        {
            std::cout << LOG_TAG << ": (2) iPosQrsCount='" << iPosQrsCount << "'\tiNegQrsCount='" << iNegQrsCount << "'" << std::endl;
            std::cout << LOG_TAG << ": RS wins" << std::endl;
        }
        for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
            iQrsLead.push_back(iPosQrsLead[i]);
        msTraceAllQrst = (lTotalPosQrs > Constant::AQRSTALL) ? lTotalPosQrs : 0;
    }
    else if (iPosQrsCount < Constant::TOTAL_RHYTHM_LEADS && iNegQrsCount == Constant::TOTAL_RHYTHM_LEADS)
    {
        if (giLog)
        {
            std::cout << LOG_TAG << ": (3) iPosQrsCount='" << iPosQrsCount << "'\tiNegQrsCount='" << iNegQrsCount << "'" << std::endl;
            std::cout << LOG_TAG << ": QS wins" << std::endl;
        }
        for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
            iQrsLead.push_back(iNegQrsLead[i]);
        msTraceAllQrst = (lTotalNegQrs > Constant::AQRSTALL) ? lTotalNegQrs : 0;
    }
    else
    {
        if (giLog)
        {
            std::cout << LOG_TAG << ": (4) iPosQrsCount='" << iPosQrsCount << "'\tiNegQrsCount='" << iNegQrsCount << "'" << std::endl;
            std::cout << LOG_TAG << ": No luck, default Rhythm leads selected" << std::endl;
        }
        for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
            iQrsLead.push_back(msTraceRhythmLeads[i]);
        msTraceAllQrst = 0;
    }

    int iAnaLeads = Constant::TOTAL_RHYTHM_LEADS;
    for (int i = 1; i < iHistoryDataSize; i++)
    {
        val = 0;
        for (int j = 0; j < Constant::TOTAL_RHYTHM_LEADS; j++)
        {
            int LNumber = iQrsLead[j] + 1;
            val += msAnalysisArray[i].getValueByLeadName(LNumber) - msAnalysisArray[i - 1].getValueByLeadName(LNumber);
        }
        int valDiv = val / iAnaLeads;
        if (i < static_cast<int>(msAnaDataDifference.size()))
        {
            msAnaDataDifference[i].setL1(valDiv);
            msAnaDataDifference[i].setL2(valDiv);
            msAnaDataDifference[i].setL3(valDiv);
            msAnaDataDifference[i].setL4(valDiv);
            msAnaDataDifference[i].setL5(valDiv);
            msAnaDataDifference[i].setL6(valDiv);
            msAnaDataDifference[i].setL7(valDiv);
            msAnaDataDifference[i].setL8(valDiv);
            msAnaDataDifference[i].setL9(valDiv);
            msAnaDataDifference[i].setL10(valDiv);
            msAnaDataDifference[i].setL11(valDiv);
            msAnaDataDifference[i].setL12(valDiv);
        }
    }

    msTraceQrs.clear();
    msTraceQrs.resize(Constant::TOTAL_LEADS, false);
    for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
    {
        int idx = iQrsLead[i];
        if (idx >= 0 && idx < static_cast<int>(msTraceQrs.size()))
        {
            msTraceQrs[idx] = true;
        }
    }
}

// Key fixes needed in your C++ FindQRSComplex method:

void QRS::FindQRSComplex(const std::vector<EcgsLeadData> &msAnalysisArray)
{
    int i, j, iEndPoint;
    int iCuts = 0;
    int iMaximumValue = 0, iMaximumValueAt = 0;
    int iQpointAt = 0, iJpointAt = 0;
    int iAverageQpointAt = 0, iAverageJpointAt = 0;
    int iHeartRateCount = 0, iPVC_Count = 0;
    int iCurrent_Q_Point = 0, iPrevious_Q_Point = 0;
    int iRR_Interval_Summation = 0, iTotal_RR_Intervals = 0;
    int iDifferenceValue = 0;
    int localMinflatv = 0;
    iCount = 0;

    std::vector<float> iQRS_Points;
    // iQRS_Points.reserve(50);

    iHistoryDataSize = static_cast<int>(msAnalysisArray.size());

    // SAMPLING RATE DEBUG - Fixed sampling rate calculation
    std::cout << LOG_TAG << ": =====SAMPLING RATE DEBUG=====" << std::endl;
    std::cout << LOG_TAG << ": iHistoryDataSize=" << iHistoryDataSize << " samples" << std::endl;
    std::cout << LOG_TAG << ": TOTAL_ANALYSIS_TIME=" << Constant::TOTAL_ANALYSIS_TIME << " seconds" << std::endl;
    std::cout << LOG_TAG << ": TEAK_PER_SECOND=" << Constant::TEAK_PER_SECOND << " Hz" << std::endl;

    // Key Fix: Use actual sampling rate from constants
    float actualSamplingRate = static_cast<float>(Constant::TEAK_PER_SECOND);
    std::cout << LOG_TAG << ": Using sampling rate = " << actualSamplingRate << " Hz" << std::endl;

    // Key Fix 2: Improved initial threshold calculation with signal analysis
    int iThresholdQRSValue = Constant::THRESHOLD_QRS_VALUE;

    // Calculate signal statistics for adaptive thresholding
    float signalMean = 0.0f;
    float signalStd = 0.0f;
    float signalMax = 0.0f;

    // Calculate mean and max
    for (i = 0; i < iHistoryDataSize; i++)
    {
        float value = mbMonoPhasicLeads ? static_cast<float>(std::abs(msAnaDataDifference[i].getL1())) : static_cast<float>(msAbsoluteAnaDataDifference[i]);
        signalMean += value;
        signalMax = std::max(signalMax, value);
    }
    signalMean /= iHistoryDataSize;

    // Calculate standard deviation
    for (i = 0; i < iHistoryDataSize; i++)
    {
        float value = mbMonoPhasicLeads ? static_cast<float>(std::abs(msAnaDataDifference[i].getL1())) : static_cast<float>(msAbsoluteAnaDataDifference[i]);
        signalStd += (value - signalMean) * (value - signalMean);
    }
    signalStd = std::sqrt(signalStd / iHistoryDataSize);

    // Key Fix 3: Dynamic threshold based on signal characteristics
    int adaptiveThreshold = static_cast<int>(signalMean + 1.5f * signalStd);
    int maxBasedThreshold = static_cast<int>(signalMax * 0.15f); // 15% of max signal

    iThresholdQRSValue = std::max({iThresholdQRSValue, adaptiveThreshold, maxBasedThreshold});

    std::cout << LOG_TAG << ": Signal Analysis - Mean=" << signalMean
              << " Std=" << signalStd << " Max=" << signalMax << std::endl;
    std::cout << LOG_TAG << ": Initial Threshold=" << iThresholdQRSValue << std::endl;

    msTotalQRSComplex = 0;

    localMinflatv = (msTraceAllQrst != 0) ? msTraceAllQrst / 30 : Constant::MINFLATV;
    localMinflatv = std::max(localMinflatv, iThresholdQRSValue / 2);
    localMinflatv = std::max(localMinflatv, Constant::MINFLATV);
    localMinflatv = std::min(localMinflatv, Constant::MAXFLATV);

    // Key Fix 4: Improved adaptive thresholding loop
    int minCutsRequired = 6;  // Minimum for 30 BPM (5 beats in 10 seconds)
    int maxCutsExpected = 35; // Maximum for 200+ BPM
    int targetCutsLow = 8;    // For 48 BPM
    int targetCutsHigh = 25;  // For 150 BPM

    do
    {
        iCuts = 0;
        for (i = 0; i < iHistoryDataSize; i++)
        {
            if (mbMonoPhasicLeads)
            {
                iDifferenceValue = std::abs(msAnaDataDifference[i].getL1());
            }
            else
            {
                iDifferenceValue = static_cast<int>(msAbsoluteAnaDataDifference[i]);
            }

            if (iDifferenceValue > iThresholdQRSValue)
            {
                ++iCuts;
                // Skip ahead by refractory period to avoid double counting
                int skipDistance = std::max(
                    static_cast<int>(actualSamplingRate * 0.2f), // 200ms refractory period
                    Constant::MAXIMUM_QRS_WIDTH);
                i += skipDistance;
            }
        }

        std::cout << LOG_TAG << ": Threshold=" << iThresholdQRSValue
                  << " Cuts=" << iCuts << std::endl;

        // Key Fix 5: Smarter threshold adjustment
        if (iCuts > maxCutsExpected)
        {
            // Too many detections - increase threshold aggressively
            iThresholdQRSValue += static_cast<int>(iThresholdQRSValue * 0.3f);
        }
        else if (iCuts > targetCutsHigh)
        {
            // Moderately high - increase threshold moderately
            iThresholdQRSValue += static_cast<int>(iThresholdQRSValue * 0.15f);
        }
        else if (iCuts < minCutsRequired)
        {
            // Too few detections - decrease threshold
            if (iThresholdQRSValue > 100)
                iThresholdQRSValue -= 15;
            else if (iThresholdQRSValue > 50)
                iThresholdQRSValue -= 10;
            else
                iThresholdQRSValue -= 5;
        }
        else
        {
            // Good range - fine tune
            if (iCuts < targetCutsLow)
                iThresholdQRSValue -= 5;
            else if (iCuts > targetCutsHigh)
                iThresholdQRSValue += 5;
            else
                break; // Perfect range
        }

        // Safety bounds
        if (iThresholdQRSValue < 25)
            iThresholdQRSValue = 25;
        if (iThresholdQRSValue > static_cast<int>(signalMax * 0.8f))
            iThresholdQRSValue = static_cast<int>(signalMax * 0.8f);

    } while (iThresholdQRSValue > 25 && iThresholdQRSValue < static_cast<int>(signalMax * 0.8f));

    std::cout << LOG_TAG << ": Final threshold: iCuts=" << iCuts
              << " Final_iThresholdQRSValue=" << iThresholdQRSValue << std::endl;

    // Key Fix 6: Proceed with detection if we have reasonable number of cuts
    if (iCuts >= minCutsRequired && iCuts <= maxCutsExpected)
    {
        localMinflatv = std::max(iThresholdQRSValue / 2, Constant::MINFLATV);
        localMinflatv = std::min(localMinflatv, Constant::MAXFLATV);

        iThresholdQRSValue = static_cast<int>(iThresholdQRSValue * 0.9); // Slight reduction for detection
        if (iThresholdQRSValue <= localMinflatv)
        {
            iThresholdQRSValue = localMinflatv + 1;
        }

        // Initialize variables
        iAverageQpointAt = 0;
        iAverageJpointAt = 0;
        iCount = 0;
        msTotalQRSComplex = 0;
        iCurrent_Q_Point = -1;
        iPrevious_Q_Point = -1;
        msMinRRInterval = iHistoryDataSize;
        msMaxRRInterval = 0;
        iHeartRateCount = 0;
        iPVC_Count = 0;
        iRR_Interval_Summation = 0;
        iTotal_RR_Intervals = 0;

        for (i = 0; i < iHistoryDataSize; ++i)
        {
            msAnaPoints[i] = 0.0;
            msAnaRhythmCheck[i] = 0.0;
        }

        msQPoint.clear();
        msQPoint.resize(Constant::MAX_QRS_COUNT, 0.0);

        std::cout << LOG_TAG << ": Starting QRS detection with threshold=" << iThresholdQRSValue << std::endl;

        // Key Fix 7: Enhanced QRS detection with proper refractory period
        int lastQRSPosition = -static_cast<int>(actualSamplingRate * 0.3f); // 300ms initial offset

        for (i = 0; i < iHistoryDataSize; i++)
        {
            // Enforce physiological refractory period (200ms minimum)
            int minRefractoryDistance = static_cast<int>(actualSamplingRate * 0.2f);
            if (i - lastQRSPosition < minRefractoryDistance)
            {
                continue;
            }

            if (mbMonoPhasicLeads)
            {
                iDifferenceValue = msAnaDataDifference[i].getL1();
            }
            else
            {
                iDifferenceValue = static_cast<int>(msAbsoluteAnaDataDifference[i]);
            }

            if (std::abs(iDifferenceValue) > iThresholdQRSValue)
            {
                iMaximumValue = std::abs(iDifferenceValue);
                iMaximumValueAt = i;

                iEndPoint = i + Constant::MAXIMUM_QRS_WIDTH;
                if (iEndPoint >= iHistoryDataSize)
                    iEndPoint = iHistoryDataSize - 1;

                // Find the true peak within the QRS window
                for (j = i + 1; j < iEndPoint; j++)
                {
                    int currentValue;
                    if (mbMonoPhasicLeads)
                    {
                        currentValue = std::abs(msAnaDataDifference[j].getL1());
                    }
                    else
                    {
                        currentValue = static_cast<int>(msAbsoluteAnaDataDifference[j]);
                    }

                    if (currentValue > iMaximumValue)
                    {
                        iMaximumValue = currentValue;
                        iMaximumValueAt = j;
                    }
                }

                // Find Q and J points with improved logic
                iQpointAt = -1;
                iJpointAt = -1;

                // Q point detection - look backwards from peak
                iEndPoint = iMaximumValueAt - Constant::MAXIMUM_QRS_WIDTH;
                if (iEndPoint < Constant::MINFLATH)
                    iEndPoint = Constant::MINFLATH;

                for (j = iMaximumValueAt; j > iEndPoint && iQpointAt < 0; j--)
                {
                    int kLoop;
                    bool isFlat = true;
                    for (kLoop = 0; kLoop < Constant::MINFLATH && (j - kLoop) >= 0; ++kLoop)
                    {
                        if (std::abs(msAnaDataDifference[j - kLoop].getL1()) >= localMinflatv)
                        {
                            isFlat = false;
                            break;
                        }
                    }
                    if (isFlat && kLoop == Constant::MINFLATH)
                    {
                        iQpointAt = j;
                    }
                }

                // J point detection - look forwards from peak
                if (iQpointAt >= 0)
                {
                    iEndPoint = iMaximumValueAt + Constant::MAXIMUM_QRS_WIDTH;
                    if (iEndPoint > (iHistoryDataSize - Constant::MINFLATH))
                        iEndPoint = iHistoryDataSize - Constant::MINFLATH;

                    for (j = iMaximumValueAt; j < iEndPoint && iJpointAt < 0; ++j)
                    {
                        int kLoop2;
                        bool isFlat = true;
                        for (kLoop2 = 0; kLoop2 < Constant::MINFLATH && (j + kLoop2) < iHistoryDataSize; ++kLoop2)
                        {
                            if (std::abs(msAnaDataDifference[j + kLoop2].getL1()) >= localMinflatv)
                            {
                                isFlat = false;
                                break;
                            }
                        }
                        if (isFlat && kLoop2 == Constant::MINFLATH)
                        {
                            iJpointAt = j;
                        }
                    }
                }

                // Key Fix 8: Enhanced QRS validation
                if (iQpointAt >= 0 && iJpointAt >= 0)
                {
                    int qrsWidth = iJpointAt - iQpointAt;

                    // Validate QRS width (40-120ms for normal, up to 160ms for wide)
                    int minQRSWidth = static_cast<int>(actualSamplingRate * 0.04f); // 40ms
                    int maxQRSWidth = static_cast<int>(actualSamplingRate * 0.16f); // 160ms

                    if (qrsWidth >= minQRSWidth && qrsWidth <= maxQRSWidth)
                    {
                        msAnaPoints[iMaximumValueAt] = static_cast<double>(Constant::MAXIMUM_POINT);
                        msAnaPoints[iQpointAt] = static_cast<double>(Constant::POINT_Q);
                        msAnaPoints[iJpointAt] = static_cast<double>(Constant::POINT_J);

                        lastQRSPosition = iMaximumValueAt;

                        std::cout << LOG_TAG << ": Valid QRS found - Q:" << iQpointAt
                                  << " R:" << iMaximumValueAt << " J:" << iJpointAt
                                  << " Width:" << qrsWidth << "samples ("
                                  << (qrsWidth * 1000.0f / actualSamplingRate) << "ms)" << std::endl;

                        // Classify QRS based on width
                        int normalQRSWidth = static_cast<int>(actualSamplingRate * 0.10f); // 100ms
                        if (qrsWidth < normalQRSWidth)
                        {
                            iAverageQpointAt += iMaximumValueAt - iQpointAt;
                            iAverageJpointAt += iJpointAt - iMaximumValueAt;
                            iCount++;
                            msAnaRhythmCheck[i] = 1.0;
                        }
                        else
                        {
                            msAnaRhythmCheck[i] = 2.0;
                            iPVC_Count++;
                        }

                        // Key Fix 9: Improved RR interval validation with dynamic ranges
                        if (iPrevious_Q_Point >= 0)
                        {
                            iCurrent_Q_Point = iQpointAt;
                            int currentRRInterval = iCurrent_Q_Point - iPrevious_Q_Point;

                            // Dynamic RR interval validation based on expected ranges
                            // 30 BPM = 2.0s = 480 samples at 240Hz
                            // 200 BPM = 0.3s = 72 samples at 240Hz
                            int maxValidRR = static_cast<int>(actualSamplingRate * 2.2f);  // 30 BPM + margin
                            int minValidRR = static_cast<int>(actualSamplingRate * 0.25f); // 240 BPM + margin

                            std::cout << LOG_TAG << ": RR validation: current=" << currentRRInterval
                                      << " samples (" << (currentRRInterval / actualSamplingRate) << "s)"
                                      << " range=[" << minValidRR << "-" << maxValidRR << "] samples" << std::endl;

                            if (currentRRInterval >= minValidRR && currentRRInterval <= maxValidRR)
                            {
                                float currentBPM = 60.0f * actualSamplingRate / currentRRInterval;

                                iRR_Interval_Summation += currentRRInterval;
                                iTotal_RR_Intervals++;

                                // Update min/max RR for rhythm analysis
                                if (currentRRInterval < msMinRRInterval)
                                    msMinRRInterval = currentRRInterval;
                                if (currentRRInterval > msMaxRRInterval)
                                    msMaxRRInterval = currentRRInterval;

                                std::cout << LOG_TAG << ": Valid RR_Interval[" << iTotal_RR_Intervals << "]="
                                          << currentRRInterval << " samples, BPM=" << currentBPM << std::endl;
                            }
                            else
                            {
                                std::cout << LOG_TAG << ": RR_Interval REJECTED: " << currentRRInterval
                                          << " samples (" << (currentRRInterval / actualSamplingRate) << "s)" << std::endl;
                            }
                        }
                        iPrevious_Q_Point = iQpointAt;

                        // Skip ahead by smaller amount to avoid missing beats
                        i = iJpointAt + minRefractoryDistance / 2;
                        msTotalQRSComplex++;
                    }
                    else
                    {
                        std::cout << LOG_TAG << ": QRS width rejected: " << qrsWidth
                                  << " samples (" << (qrsWidth * 1000.0f / actualSamplingRate) << "ms)" << std::endl;
                    }
                }
            }
        }
    }
    else
    {
        std::cout << LOG_TAG << ": ERROR: Unsuitable number of QRS candidates (iCuts="
                  << iCuts << " not in range [" << minCutsRequired << "-" << maxCutsExpected << "])" << std::endl;
        msHeartRate = 0.0f;
        msTotalPVC = 0.0f;
        msRRInterval = 0.0f;
        return;
    }

    // Key Fix 10: Enhanced heart rate calculation with validation
    std::cout << LOG_TAG << ": =====HEART RATE CALCULATION DEBUG=====" << std::endl;
    std::cout << LOG_TAG << ": Total QRS complexes found: " << msTotalQRSComplex << std::endl;
    std::cout << LOG_TAG << ": Valid RR intervals: " << iTotal_RR_Intervals << std::endl;

    if (iTotal_RR_Intervals >= 2) // Need at least 2 valid intervals for 3 beats
    {
        msRRInterval = static_cast<float>(iRR_Interval_Summation) / static_cast<float>(iTotal_RR_Intervals);
        msHeartRate = 60.0f * actualSamplingRate / msRRInterval;
        msHeartRate = std::round(msHeartRate);

        // Calculate PVC rate
        msTotalPVC = static_cast<float>(iPVC_Count) * (60.0f / Constant::TOTAL_ANALYSIS_TIME);

        std::cout << LOG_TAG << ": Average RR Interval=" << msRRInterval << " samples ("
                  << (msRRInterval / actualSamplingRate) << " seconds)" << std::endl;
        std::cout << LOG_TAG << ": Calculated HR=" << msHeartRate << " BPM" << std::endl;

        // Enhanced validation with rhythm regularity check
        if (iTotal_RR_Intervals >= 3)
        {
            float rrVariability = static_cast<float>(msMaxRRInterval - msMinRRInterval) / msRRInterval;
            std::cout << LOG_TAG << ": RR Variability=" << (rrVariability * 100.0f) << "%" << std::endl;

            if (rrVariability > 0.3f) // More than 30% variability
            {
                std::cout << LOG_TAG << ": WARNING: High RR variability detected - possible arrhythmia" << std::endl;
            }
        }

        // Final physiological range check
        if (msHeartRate < 25.0f || msHeartRate > 250.0f)
        {
            std::cout << LOG_TAG << ": WARNING: Calculated HR outside physiological range" << std::endl;
            if (msHeartRate < 25.0f && iTotal_RR_Intervals >= 2)
            {
                // For very low HR, might need to use total QRS count method
                float alternativeHR = static_cast<float>(msTotalQRSComplex) * 60.0f / Constant::TOTAL_ANALYSIS_TIME;
                if (alternativeHR >= 25.0f && alternativeHR <= 250.0f)
                {
                    msHeartRate = alternativeHR;
                    std::cout << LOG_TAG << ": Using alternative HR calculation: " << msHeartRate << " BPM" << std::endl;
                }
            }
        }
    }
    else if (msTotalQRSComplex >= 3)
    {
        // Fallback: use total QRS count for HR calculation
        float rawHr = static_cast<float>(msTotalQRSComplex) * 60.0f / Constant::TOTAL_ANALYSIS_TIME;
        // std::cout << LOG_TAG << ": Using QRS count method: " << msHeartRate << " BPM" << std::endl;
        msHeartRate = std::round(rawHr);

        if (msHeartRate >= 25.0f && msHeartRate <= 250.0f)
        {
            // Estimate average RR interval
            msRRInterval = actualSamplingRate * 60.0f / msHeartRate;
            msTotalPVC = static_cast<float>(iPVC_Count) * (60.0f / Constant::TOTAL_ANALYSIS_TIME);
        }
        else
        {
            msHeartRate = 0.0f;
            msTotalPVC = 0.0f;
            msRRInterval = 0.0f;
        }
    }
    else
    {
        std::cout << LOG_TAG << ": ERROR: Insufficient data for HR calculation" << std::endl;
        msHeartRate = 0.0f;
        msTotalPVC = 0.0f;
        msRRInterval = 0.0f;
    }

    commonhret = msHeartRate;

    std::cout << LOG_TAG << ": =====FINAL RESULTS=====" << std::endl;
    std::cout << LOG_TAG << ": msHeartRate=" << msHeartRate
              << " msTotalQRSComplex=" << msTotalQRSComplex
              << " ValidRRIntervals=" << iTotal_RR_Intervals
              << " PVCs=" << iPVC_Count << std::endl;
    std::cout << LOG_TAG << ": msRRInterval=" << msRRInterval << " samples" << std::endl;
    std::cout << LOG_TAG << ": ======================" << std::endl;
}

// Assuming this is a member method of QRS class:
void QRS::findMedianData(int iLeadName, const std::vector<EcgsLeadData> &msAnalysisArray, int iLeadNamei)
{
    giLog = false; // set true to activate debugging output

    int iEndPoint = 0, iMedDataDifference = 0;
    int iPositivePeakPoint = 0, iNegativePeakPoint = 0;
    int iPositiveMinimum = 0, iPositiveMaximum = 0;
    int iNegativeMinimum = 0, iNegativeMaximum = 0;

    int i = 0, j = 0, iIndex = 0, iQrsCount = 0;
    int iCenterPoint = 0, iOffSet = 0;
    int lPositive = 0, lNegative = 0;

    float lSTvalue = 0;
    double dGrad = 0.0;
    double dDiff = 0;
    float iMedianWidth = 0;
    int iPosition = 0;

    std::vector<double> iMedianData;
    iMedianData.reserve(Constant::MAX_MED_WIDTH);
    iMedianData.push_back(0.0); // first add 0d like Java code

    int sMedianFault = 0;
    int sPostJpoint = 0;
    int ihistoryDataSize = static_cast<int>(msAnalysisArray.size());
    int miRpoint = 0;

    if (giLog)
    {
        std::cout << LOG_TAG << ": In findMedianData for lead " << iLeadName << std::endl;
    }

    // Fill moMedDataDetails at index iLeadNamei with zeros for median points
    for (i = 0; i < Constant::MAX_MED_WIDTH; i++)
    {
        moMedDataDetails[iLeadNamei].addMedianPoints(0.0f);
        iMedianData.push_back(0.0);
    }

    lPositive = lNegative = 0;

    for (i = 0; i < msTotalQRSComplex; i++)
    {
        iPositivePeakPoint = 0;
        iNegativePeakPoint = 0;

        iEndPoint = static_cast<int>(msQPoint[i] + msQRSWidth);

        for (j = static_cast<int>(msQPoint[i] + 1); j <= iEndPoint && j < ihistoryDataSize; j++)
        {
            iMedDataDifference = msAnalysisArray[j].getValueByLeadName(iLeadName) -
                                 msAnalysisArray[static_cast<int>(msQPoint[i])].getValueByLeadName(iLeadName);

            if (iMedDataDifference > 0)
            {
                if (iMedDataDifference > iPositivePeakPoint)
                {
                    iPositivePeakPoint = iMedDataDifference;
                }
            }
            else if (iMedDataDifference < 0)
            {
                if (iMedDataDifference < iNegativePeakPoint)
                {
                    iNegativePeakPoint = iMedDataDifference;
                }
            }
        }

        if (i < static_cast<int>(msPosPoint.size()))
            msPosPoint[i] = static_cast<double>(iPositivePeakPoint);

        if (i < static_cast<int>(msNegPoint.size()))
            msNegPoint[i] = static_cast<double>(iNegativePeakPoint);

        lPositive += iPositivePeakPoint;
        lNegative += iNegativePeakPoint;
    }

    if (msTotalQRSComplex != 0)
    {
        lPositive /= msTotalQRSComplex;
        lNegative /= msTotalQRSComplex;
    }

    iMedDataDifference = lPositive * 2 / 10;
    if (iMedDataDifference < 82)
        iMedDataDifference = 82; // 0.1 mV threshold

    iPositiveMinimum = lPositive - iMedDataDifference;
    iPositiveMaximum = lPositive + iMedDataDifference;

    iMedDataDifference = lNegative * 2 / 10;
    if (iMedDataDifference > -82)
        iMedDataDifference = -82; // 0.1 mV threshold negative

    iNegativeMinimum = lNegative + iMedDataDifference;
    iNegativeMaximum = lNegative - iMedDataDifference;

    iMedianWidth = (Constant::MIN_MED_WIDTH > msRRInterval) ? Constant::MIN_MED_WIDTH : msRRInterval;

    // Mark QRS checks true or false depending on Q point availability
    for (i = 0; i < msTotalQRSComplex; i++)
    {
        int qPointIndex = static_cast<int>(msQPoint[i]) - Constant::LEFT_OF_Q_POINT;
        bool qrsCheck = (qPointIndex >= 0) && ((qPointIndex + iMedianWidth) < ihistoryDataSize);
        if (i < static_cast<int>(msQrsCheck.size()))
            msQrsCheck[i] = qrsCheck;
    }

    // Clear mlMedDataSummation and fill with zeros
    for (i = 0; i < Constant::MAX_MED_WIDTH; i++)
    {
        if (i < static_cast<int>(mlMedDataSummation.size()))
            mlMedDataSummation[i] = 0.0;
    }

    iQrsCount = 0;

    if (giLog)
    {
        std::cout << LOG_TAG << ": msTotalQRSComplex=" << msTotalQRSComplex << ", In actual analysis" << std::endl;
    }

    // Compute median summations
    for (i = 0; i < msTotalQRSComplex; i++)
    {
        if (i < static_cast<int>(msQrsCheck.size()) && msQrsCheck[i])
        {
            iIndex = static_cast<int>(msQPoint[i]) - Constant::LEFT_OF_Q_POINT;
            if (iIndex < 0)
                continue;

            iMedDataDifference = msAnalysisArray[static_cast<int>(msQPoint[i])].getValueByLeadName(iLeadName);

            for (j = 0; j < static_cast<int>(iMedianWidth); iIndex++, j++)
            {
                if (j >= static_cast<int>(mlMedDataSummation.size()) || iIndex >= ihistoryDataSize)
                    break;

                // Sum median data
                mlMedDataSummation[j] += msAnalysisArray[iIndex].getValueByLeadName(iLeadName) + iMedDataDifference;

                // If any extra processing for lead 7 is needed, add here (Java code had empty block)
            }
            if (giLog)
            {
                std::cout << LOG_TAG << ": Data end for QRS " << i << std::endl;
            }
            iQrsCount++;
        }
    }

    if (iQrsCount > 0)
    {
        double iDisplayOffset = 0.0;
        for (i = 0; i < static_cast<int>(iMedianWidth); i++)
        {
            iMedianData[i] = mlMedDataSummation[i] / iQrsCount;
        }

        iDisplayOffset = iMedianData[Constant::LEFT_OF_Q_POINT];

        int rrInterpIndex = static_cast<int>(std::round(msRRInterval == 0 ? 1.f : msRRInterval)) - 1;
        if (rrInterpIndex < 0)
            rrInterpIndex = 0;

        dGrad = (iMedianData[rrInterpIndex] - iMedianData[0]) / msRRInterval;

        iMedianData[0] = iMedianData[0] - iDisplayOffset;

        for (i = 1; i < static_cast<int>(iMedianWidth); i++)
        {
            iMedianData[i] = iMedianData[i] - static_cast<int>(dGrad * i);
            iMedianData[i] -= iDisplayOffset;
        }

        for (i = static_cast<int>(std::round(iMedianWidth)); i < Constant::MAX_MED_WIDTH; i++)
        {
            iMedianData[i] = iMedianData[static_cast<int>(std::round(iMedianWidth)) - 1];
        }

        iPositivePeakPoint = iNegativePeakPoint = static_cast<int>(std::round(iMedianData[0]));

        for (i = 1; i < static_cast<int>(iMedianWidth); i++)
        {
            if (iPositivePeakPoint < static_cast<int>(iMedianData[i]))
                iPositivePeakPoint = static_cast<int>(std::round(iMedianData[i]));
            if (iNegativePeakPoint > static_cast<int>(iMedianData[i]))
                iNegativePeakPoint = static_cast<int>(std::round(iMedianData[i]));
        }

        sPostJpoint = moAnaSetup.getMsPostJpoint();

        iPosition = Constant::LEFT_OF_Q_POINT;
        moMedDataDetails[iLeadNamei].SetMedianPoints(iPosition, static_cast<float>(Constant::POINT_Q));

        iPosition = static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msStartOfQRSComplex));
        miRpoint = iPosition;
        moMedDataDetails[iLeadNamei].SetMedianPoints(iPosition, static_cast<float>(Constant::MAXIMUM_POINT));

        iPosition = static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth));
        moMedDataDetails[iLeadNamei].SetMedianPoints(iPosition, static_cast<float>(Constant::POINT_J));

        giLog = false;

        if (giLog)
        {
            std::cout << LOG_TAG << ": POINT_J set at '" << iPosition << std::endl;
        }

        iMedDataDifference = (sPostJpoint + 1) * 10 * Constant::TEAK_PER_SECOND / 1000;
        iPosition = static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth + iMedDataDifference));

        moMedDataDetails[iLeadNamei].SetMedianPoints(iPosition, static_cast<float>(Constant::POINT_ST));
        if (iPosition < static_cast<int>(msAnaPoints.size()))
            msAnaPoints[iPosition] = static_cast<double>(Constant::POINT_ST);

        lSTvalue = static_cast<float>(iMedianData[static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth + iMedDataDifference))] - iMedianData[Constant::LEFT_OF_Q_POINT]);

        moMedDataDetails[iLeadNamei].setMsStAmplitude(lSTvalue * 500 / 4096);

        if (sPostJpoint > 3)
        {
            iCenterPoint = static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth + (iMedDataDifference / 2)));
            iOffSet = (20 * Constant::TEAK_PER_SECOND / 1000) + 1;

            lSTvalue = static_cast<float>(iMedianData[iCenterPoint + iOffSet] - iMedianData[iCenterPoint - iOffSet]);
            lSTvalue = lSTvalue * 1000 / 40;

            moMedDataDetails[iLeadNamei].setMsStSlope(lSTvalue * 50 / 4096);
        }
        else
        {
            lSTvalue = static_cast<float>(iMedianData[static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth + iMedDataDifference))] -
                                          iMedianData[static_cast<int>(std::round(Constant::LEFT_OF_Q_POINT + msQRSWidth))]);
            lSTvalue = static_cast<float>(lSTvalue * 1000 / ((sPostJpoint + 1) * 10L));
            moMedDataDetails[iLeadNamei].setMsStSlope(lSTvalue * 50 / 4096);
        }

        moMedDataDetails[iLeadNamei].setMbOk(true);
        moMedDataDetails[iLeadNamei].setMsFault(0);
        moMedDataDetails[iLeadNamei].setMsWidth(iMedianWidth);
        moMedDataDetails[iLeadNamei].setMsMiddlePoint((static_cast<float>(iPositivePeakPoint) + static_cast<float>(iNegativePeakPoint)) / 2.0f);
        moMedDataDetails[iLeadNamei].setMsRRInterval(msRRInterval);
        moMedDataDetails[iLeadNamei].SetMedianData(iMedianData);
    }
    else if ((sMedianFault = static_cast<int>(std::round(moMedDataDetails[iLeadNamei].getMsFault()))) < Constant::MAXFAULT)
    {
        double iDisplayOffset = iMedianData[Constant::LEFT_OF_Q_POINT];

        if (std::round(msRRInterval) != 0)
        {
            dGrad = (iMedianData[static_cast<int>(std::round(msRRInterval)) - 1] - iMedianData[0]) / msRRInterval;
        }
        else
        {
            dGrad = (iMedianData[static_cast<int>(std::round(msRRInterval))] - iMedianData[0]) / msRRInterval;
        }

        iMedianData[0] = iMedianData[0] - iDisplayOffset;

        for (i = 1, dDiff = dGrad; i < static_cast<int>(iMedianWidth); i++, dDiff += dGrad)

        {
            iMedianData[i] = iMedianData[i] - dDiff;
            iMedianData[i] = iMedianData[i] - iDisplayOffset;
        }

        for (i = static_cast<int>(std::round(iMedianWidth)); i < Constant::MAX_MED_WIDTH; i++)
        {
            iMedianData[i] = iMedianData[static_cast<int>(iMedianWidth) - 1];
        }

        iPositivePeakPoint = iNegativePeakPoint = static_cast<int>(std::round(iMedianData[0]));

        for (i = 1; i < static_cast<int>(iMedianWidth); i++)
        {
            if (iPositivePeakPoint < static_cast<int>(iMedianData[i]))
                iPositivePeakPoint = static_cast<int>(std::round(iMedianData[i]));
            if (iNegativePeakPoint > static_cast<int>(iMedianData[i]))
                iNegativePeakPoint = static_cast<int>(std::round(iMedianData[i]));
        }

        moMedDataDetails[iLeadNamei].setMbOk(true);
        sMedianFault++;
        moMedDataDetails[iLeadNamei].setMsWidth(iMedianWidth);
        moMedDataDetails[iLeadNamei].setMsRRInterval(msRRInterval);
    }
    else
    {
        moMedDataDetails[iLeadNamei].setMbOk(false);
    }
}

void QRS::dynamicMedianSelection()
{
    giLog = false; // Set true to enable logging

    std::vector<float> iStAmplitude;
    std::vector<bool> bDynamicOk;

    // Initialize vectors and gather values
    for (int i = 0; i < Constant::TOTAL_LEADS; ++i)
    {
        bool ok = moMedDataDetails[i].isMbOk();
        bDynamicOk.push_back(ok);

        if (giLog)
        {
            std::cout << LOG_TAG << ": moMedDataDetails[" << i << "].isMbOk() = " << ok << std::endl;
        }

        float amplitude = moMedDataDetails[i].getMsStAmplitude();
        if (i == 3)
        {
            amplitude = -amplitude; // invert amplitude for lead index 3
        }
        // Otherwise, amplitude stays the same

        iStAmplitude.push_back(amplitude);

        if (giLog && i != 3)
        {
            std::cout << LOG_TAG << ": iStAmplitude[" << i << "] = " << amplitude << std::endl;
        }
    }

    // Find first index where bDynamicOk is false
    int i = 0;
    for (; i < Constant::TOTAL_LEADS && !bDynamicOk[i]; ++i)
    {
        // Loop to find the smallest amplitude lead which is OK
        if (i < Constant::TOTAL_LEADS)
        {
            int iDynamicLead = i;
            for (++i; i < Constant::TOTAL_LEADS; ++i)
            {
                if (bDynamicOk[i] && iStAmplitude[i] < iStAmplitude[iDynamicLead])
                {
                    iDynamicLead = i;
                    if (giLog)
                    {
                        std::cout << LOG_TAG << ": iDynamicLead = " << iDynamicLead << std::endl;
                    }
                }
                // else do nothing
            }
            // After this inner loop, iDynamicLead has the index with minimal amplitude among the OK leads beyond i
            // You can use iDynamicLead as needed here if further logic follows (not shown in original code)
        }
        else
        {
            // This else block was empty in Java, so nothing to do here
        }
    }
}

InterpretationResult QRS::DetailedAnalysis(const std::vector<EcgsLeadData> &msAnalysisArray)
{
    giLog = false; // Set true to enable logging if needed

    int iYY = 0;
    int siPostJpoint = moAnaSetup.getMsPostJpoint();

    Interpretation1 obj;
    obj.InitializeAnalysis(commonhret);

    obj.FillInputData(samples2400, msAnaPoints, static_cast<float>(siPostJpoint), static_cast<float>(iYY));

    return obj.analyse(opAxis);
}