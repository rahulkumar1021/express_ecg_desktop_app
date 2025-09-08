#ifndef QRS_H
#define QRS_H

#include "EcgsLeadData.h"
#include "InterpretationResult.h"
#include "FindQRSResultData.h"
#include "NegativelPositiveQrs.h"
#include "Constant.h"
#include "AnalysisObjectConstant.h"
#include "Interpretation1.h"
#include <vector>
#include <iostream>
#include <cmath>
#include <algorithm>

class QRS
{
private:
    FindQRSResultData qrsResultData;

    EcgsLeadData getdiff(const EcgsLeadData &current, const EcgsLeadData &previous)
    {
        return EcgsLeadData(
            getabsvalue(current.getL1() - previous.getL1()),
            getabsvalue(current.getL2() - previous.getL2()),
            getabsvalue(current.getL3() - previous.getL3()),
            getabsvalue(current.getL4() - previous.getL4()),
            getabsvalue(current.getL5() - previous.getL5()),
            getabsvalue(current.getL6() - previous.getL6()),
            getabsvalue(current.getL7() - previous.getL7()),
            getabsvalue(current.getL8() - previous.getL8()),
            getabsvalue(current.getL9() - previous.getL9()),
            getabsvalue(current.getL10() - previous.getL10()),
            getabsvalue(current.getL11() - previous.getL11()),
            getabsvalue(current.getL12() - previous.getL12()));
    }

    int getabsvalue(int value)
    {
        return std::abs(value) < Constant::AQRSTHRESH ? 0 : value;
    }

    void log(const std::string &message)
    {
        std::cout << "QRS Log : " << message << std::endl;
    }

public:
    std::vector<EcgsLeadData> reduce5000To2400(const std::vector<EcgsLeadData> &data10sec)
    {
        if (data10sec.empty())
        {
            return {};
        }

        std::vector<EcgsLeadData> output;
        output.reserve(2400);

        // Start from 1 since even indices are skipped anyway
        for (size_t i = 1; i < data10sec.size() && output.size() < 2400; i += 2)
        {
            // only check %25 for odd indices
            if (i % 25 != 0)
            {
                output.push_back(data10sec[i]);
            }
        }
        return output;
    }

    NegativelPositiveQrs calculateNegativelPositiveQrs(const std::vector<EcgsLeadData> &msAnaDataDifference, int LNo)
    {
        float positiveSum = 0.0f;
        float negativeSum = 0.0f;
        int qrsCount = 0;

        int length = static_cast<int>(qrsResultData.getSamples2400().size());

        for (int j = 0; j < length; j++)
        {
            float value = std::abs(msAnaDataDifference[j].getvalueByLeadname(LNo));

            // Step 1: detect crossing threshold
            if (value >= Constant::AQRSTHRESH)
            {
                int k = j;

                // Step 2: advance k until pause satisfied
                while (k < length - Constant::AQRSPAUSE)
                {
                    int l = 0;
                    while (l < Constant::AQRSPAUSE &&
                           std::abs(msAnaDataDifference[k + l].getvalueByLeadname(LNo)) < Constant::AQRSTHRESH)
                    {
                        l++;
                    }
                    if (l == Constant::AQRSPAUSE)
                        break; // valid QRS region found
                    k++;
                }

                int width = k - j;

                // Step 3: check width limits
                if (width > Constant::AQRSWIDMIN && width < Constant::AQRSWIDMAX)
                {
                    // Step 4: find peak positive and negative indices
                    int iPositiveAt = j;
                    int iNegativeAt = j;

                    for (int l = j + 1; l < k; l++)
                    {
                        float v = msAnaDataDifference[l].getvalueByLeadname(LNo);
                        if (msAnaDataDifference[iPositiveAt].getvalueByLeadname(LNo) < v)
                        {
                            iPositiveAt = l;
                        }
                        if (msAnaDataDifference[iNegativeAt].getvalueByLeadname(LNo) > v)
                        {
                            iNegativeAt = l;
                        }
                    }
                    // Step 5: accumulate QRS amplitude
                    if (iPositiveAt < iNegativeAt)
                    {
                        positiveSum += msAnaDataDifference[iPositiveAt].getvalueByLeadname(LNo);
                    }
                    else
                    {
                        negativeSum += std::abs(msAnaDataDifference[iNegativeAt].getvalueByLeadname(LNo));
                    }

                    qrsCount++;
                    j = k + Constant::AQRSPAUSE - 1; // skip ahead to avoid re-detecting
                }
                else
                {
                    j = k; // skip invalid
                }
            }
        }

        // Step 6: average values
        float avgPositive = qrsCount > 0 ? positiveSum / qrsCount : 0.0f;
        float avgNegative = qrsCount > 0 ? negativeSum / qrsCount : 0.0f;
        return NegativelPositiveQrs(avgNegative, avgPositive);
    }

    void FindQRSComplex(const std::vector<EcgsLeadData> &msAnalysisArray,
                        const std::vector<EcgsLeadData> &analysisDifference)
    {
        std::vector<double> msAnaPoints(qrsResultData.getSamples2400().size());

        std::vector<float> iQRS_Points(50);
        float msHeartRate, msTotalPVC, msRRInterval;
        int msTotalQRSComplex = 0;
        int k = 0, iEndPoint = 0, a = 0;
        int iCuts = 0;
        int iMaximumValue = 0, iMaximumValueAt = 0, iQpointAt = 0, iJpointAt = 0, iAverageQpointAt = 0, iAverageJpointAt = 0, iCount = 0, minflatv = 0;
        int iPVC_Count = 0;
        int iCurrent_Q_Point = 0, iPrevious_Q_Point = 0, iRR_Interval_Summation = 0, iTotal_RR_Intervals = 0;
        int iDifferenceValue = 0;

        int iHistoryDataSize = 2400;
        int iThresholdQRSValue = Constant::THRESHOLD_QRS_VALUE;
        int iTotal_QRS_Complexes = 0;
        iHistoryDataSize = static_cast<int>(msAnalysisArray.size());
        minflatv = Constant::MINFLATV;

        do
        {
            iCuts = 0;
            for (int i = 0; i < iHistoryDataSize; i++)
            {
                iDifferenceValue = analysisDifference[i].getL1();

                if (iDifferenceValue > iThresholdQRSValue)
                {
                    iCuts++;
                    i = i + Constant::MAXIMUM_QRS_WIDTH;
                }
            }
            if (iThresholdQRSValue > 100)
            {
                iThresholdQRSValue -= 20;
            }
            else if (iThresholdQRSValue > 50)
            {
                iThresholdQRSValue -= 15;
            }
            else
            {
                iThresholdQRSValue -= 10;
            }

        } while (iCuts < 5 && iThresholdQRSValue > 30);

        if (iCuts >= 5)
        {
            minflatv = (iThresholdQRSValue / 2);
            if (minflatv < Constant::MINFLATV)
            {
                minflatv = Constant::MINFLATV;
            }
            if (minflatv > Constant::MAXFLATV)
            {
                minflatv = Constant::MAXFLATV;
            }

            iThresholdQRSValue = (int)((iThresholdQRSValue) * 0.9);
            if (iThresholdQRSValue <= minflatv)
            {
                iThresholdQRSValue = minflatv + 1;
            }

            for (int i = 0; i < iHistoryDataSize; i++)
            {

                iDifferenceValue = analysisDifference[i].getL1();

                if (iDifferenceValue > iThresholdQRSValue)
                {
                    iMaximumValue = iDifferenceValue;
                    iMaximumValueAt = i;
                    iEndPoint = i + Constant::MAXIMUM_QRS_WIDTH;
                    // CRITICAL: Match Java bug - use getvalueByLeadname(i) instead of getL1()
                    if (analysisDifference[i].getvalueByLeadname(i) >= 0)
                    {
                        for (int j = i + 1; j < iHistoryDataSize && j < iEndPoint && analysisDifference[j].getvalueByLeadname(j) > iThresholdQRSValue; j++)
                        {
                            iDifferenceValue = analysisDifference[j].getvalueByLeadname(j);
                            if (iMaximumValue < iDifferenceValue)
                            {
                                iMaximumValue = iDifferenceValue;
                                iMaximumValueAt = j;
                            }
                        }
                    }
                    else
                    {
                        for (int j = i + 1; j < iHistoryDataSize && j < iEndPoint && analysisDifference[j].getvalueByLeadname(j) < (-1 * iThresholdQRSValue); j++)
                        {
                            iDifferenceValue = analysisDifference[j].getvalueByLeadname(j);

                            if (iMaximumValue < iDifferenceValue)
                            {
                                iMaximumValue = iDifferenceValue;
                                iMaximumValueAt = j;
                            }
                        }
                    }
                    iQpointAt = iJpointAt = -1;
                    iEndPoint = iMaximumValueAt - Constant::MAXIMUM_QRS_WIDTH;
                    if (iEndPoint < Constant::MINFLATH)
                    {
                        iEndPoint = Constant::MINFLATH;
                    }
                    for (int j = iMaximumValueAt; j > iEndPoint && iQpointAt < 0; j--)
                    {
                        for (k = 0; k < Constant::MINFLATH && (a = std::abs(analysisDifference[j - k].getL1())) < minflatv; k++)
                        {
                        }
                        if (k == Constant::MINFLATH)
                        {
                            iQpointAt = j;
                        }
                    }
                    if (iQpointAt >= 0)
                    {
                        iEndPoint = iMaximumValueAt + Constant::MAXIMUM_QRS_WIDTH;
                        if (iEndPoint > (iHistoryDataSize - Constant::MINFLATH))
                        {
                            iEndPoint = iHistoryDataSize - Constant::MINFLATH;
                        }
                        for (int j = iMaximumValueAt; j < iEndPoint && iJpointAt < 0; j++)
                        {
                            for (k = 0; k < Constant::MINFLATH && (a = std::abs(analysisDifference[j + k].getL1())) < minflatv; k++)
                            {
                            }
                            if (k == Constant::MINFLATH)
                            {
                                iJpointAt = j;
                            }
                        }
                    }
                    if (iQpointAt >= 0 && iJpointAt >= 0 && (iJpointAt - iQpointAt) > Constant::MINIMUM_QRS_WIDTH)
                    {

                        msAnaPoints[iMaximumValueAt] = Constant::MAXIMUM_POINT;
                        if ((iJpointAt - iQpointAt) < Constant::NORMAL_QRS_WIDTH)
                        {
                            iAverageQpointAt += iMaximumValueAt - iQpointAt;
                            iAverageJpointAt += iJpointAt - iMaximumValueAt;
                            iCount++;
                        }
                        else if ((iJpointAt - iQpointAt) < Constant::MAXIMUM_QRS_WIDTH)
                        {
                            iPVC_Count++;
                        }
                        if (iPrevious_Q_Point > 0)
                        {
                            iCurrent_Q_Point = iQpointAt;
                            if ((iCurrent_Q_Point - iPrevious_Q_Point) < Constant::MAXIMUM_RR_INTERVAL && (iCurrent_Q_Point - iPrevious_Q_Point) > Constant::MINIMUM_RR_INTERVAL)
                            {
                                iRR_Interval_Summation += (iCurrent_Q_Point - iPrevious_Q_Point);
                                iTotal_RR_Intervals++;
                            }
                            iPrevious_Q_Point = iCurrent_Q_Point;
                        }
                        else
                        {
                            iPrevious_Q_Point = iQpointAt;
                        }
                        i = iJpointAt + (Constant::MAXIMUM_QRS_WIDTH / 2); // Put i ahead of current QRS
                    }
                }
            }
        }
        else
        {
            msHeartRate = msTotalPVC = 0;
            msRRInterval = 0;
        }
        if (iCount > 0)
        {
            iAverageQpointAt = ((iAverageQpointAt / iCount) + 1) + 3;
            iAverageJpointAt = (iAverageJpointAt / iCount + 1) + 3;
            int val = Constant::MINIMUM_RR_INTERVAL;

            for (int i = 0; i < iHistoryDataSize; i++)
            {

                if (msAnaPoints[i] == Constant::MAXIMUM_POINT)
                {
                    iQRS_Points[iTotal_QRS_Complexes] = (float)i;
                    iTotal_QRS_Complexes++;
                }
            }
            iTotal_QRS_Complexes = 0;
            for (int i = 0; i < iHistoryDataSize; i++)
            {
                if (msAnaPoints[i] == Constant::MAXIMUM_POINT)
                {
                    if (iTotal_QRS_Complexes != 0)
                    {
                        if ((iQRS_Points[iTotal_QRS_Complexes] - iQRS_Points[iTotal_QRS_Complexes - 1]) > val)
                        {
                            if ((i - iAverageQpointAt) >= 0 && (i + iAverageJpointAt) < iHistoryDataSize && msTotalQRSComplex < Constant::MAX_QRS_COUNT)
                            {

                                msAnaPoints[i - iAverageQpointAt] = Constant::POINT_Q;
                                msAnaPoints[i + iAverageJpointAt] = Constant::POINT_J;

                                msTotalQRSComplex++;
                            }
                            else
                            {
                                msAnaPoints[i] = 0.0;
                            }
                        }
                        else
                        {
                            msAnaPoints[i] = 0.0;
                        }
                    }
                    else
                    {
                        if ((i - iAverageQpointAt) >= 0 && (i + iAverageJpointAt) < iHistoryDataSize && msTotalQRSComplex < Constant::MAX_QRS_COUNT)
                        {
                            msAnaPoints[i - iAverageQpointAt] = Constant::POINT_Q;
                            msAnaPoints[i + iAverageJpointAt] = Constant::POINT_J;
                            msTotalQRSComplex++;
                        }
                        else
                        {
                            msAnaPoints[i] = 0.0;
                        }
                    }
                    iTotal_QRS_Complexes++;
                }
            }
        }
        if (iTotal_RR_Intervals >= 1)
        {
            // Match Java precision exactly
            msRRInterval = (float)iRR_Interval_Summation / (float)iTotal_RR_Intervals;
            if (msRRInterval < Constant::MAX_MED_WIDTH)
            {
                // Match Java formula and precision
                msHeartRate = (float)(60 * Constant::TEAK_PER_SECOND) / msRRInterval;
                msTotalPVC = (float)iPVC_Count * ((float)60 / Constant::TOTAL_ANALYSIS_TIME);
            }
            else
            {
                msHeartRate = msTotalPVC = 0;
                msRRInterval = 0;
            }
        }
        else
        {
            msHeartRate = msTotalPVC = 0;
            msRRInterval = 0;
        }
        std::cout << "QRS Info: msHeartRate= " << msHeartRate
                  << " iTotal_QRS_Complexes = " << iTotal_QRS_Complexes
                  << " msTotalPVC= " << msTotalPVC
                  << " iTotal_RR_Intervals= " << iTotal_RR_Intervals
                  << " msRRIntervalmsRRInterval= " << msRRInterval << std::endl;
        qrsResultData.setMsAnaPoints(msAnaPoints);
        qrsResultData.setMsQPoint(msAnaPoints);
        qrsResultData.setHeartRate(msHeartRate);
    }

    InterpretationResult DetailedAnalysis(const std::vector<EcgsLeadData> &msAnalysisArray, const FindQRSResultData &localqrsResultData)
    {
        const std::vector<double> &msAnaPoints = localqrsResultData.getMsAnaPoints();
        Interpretation1 obj;
        obj.initializeAnalysis();
        obj.fillInputData(msAnalysisArray, msAnaPoints, 0);
        return obj.analyse(localqrsResultData.getHeartRate());
    }

    InterpretationResult findInterpretationResult(const std::vector<EcgsLeadData> &leadArray5000)
    {
        qrsResultData.setSamples2400(reduce5000To2400(leadArray5000));
        const std::vector<EcgsLeadData> &msAnalysisArray = qrsResultData.getSamples2400();
        std::vector<NegativelPositiveQrs> &negativePositiveQrs = qrsResultData.getNegativePositiveQrs();
        std::vector<EcgsLeadData> &analysisDifference = qrsResultData.getAnalysisDifference();

        // Calculate differences
        for (size_t j = 1; j < msAnalysisArray.size(); j++)
        {
            analysisDifference[j] = getdiff(msAnalysisArray[j], msAnalysisArray[j - 1]);
        }

        // Calculate negative/positive QRS for each lead
        for (int i = 0; i < Constant::TOTAL_LEADS; i++)
        {
            negativePositiveQrs[i] = calculateNegativelPositiveQrs(analysisDifference, i + 1);
        }

        rs_qs_wave_detection_auto(msAnalysisArray, negativePositiveQrs, analysisDifference);

        FindQRSComplex(msAnalysisArray, analysisDifference);

        return DetailedAnalysis(msAnalysisArray, qrsResultData);
    }

    // Add method to get the QRS result data for detailed analysis
    const FindQRSResultData &getQRSResultData() const
    {
        return qrsResultData;
    }

private:
    void rs_qs_wave_detection_auto(const std::vector<EcgsLeadData> &msAnalysisArray,
                                   std::vector<NegativelPositiveQrs> &negativePositiveQrs,
                                   std::vector<EcgsLeadData> &msAnaDataDifference)
    {
        int iNegQrsCount = 0, lTotalPosQrs = 0, lTotalNegQrs = 0, val, iPosQrsCount = 0;
        log("rs_qs_wave_detection_auto");

        std::vector<int> iPosQrsLead(Constant::TOTAL_RHYTHM_LEADS);
        std::vector<int> iNegQrsLead(Constant::TOTAL_RHYTHM_LEADS);
        std::vector<int> iQrsLead(Constant::TOTAL_RHYTHM_LEADS);

        // --- RS wave detection (Positive QRS) ---
        for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
        {
            auto result = findMaxQrsLead(true, negativePositiveQrs);
            iPosQrsLead[i] = result[0];
            val = result[1];
            if (val > 0)
            {
                lTotalPosQrs += val;
                negativePositiveQrs[iPosQrsLead[i]].setP(0);
                iPosQrsCount++;
            }
        }
        log("TotalPosQRS = " + std::to_string(lTotalPosQrs) + " PosQRSCount = " + std::to_string(iPosQrsCount));

        // --- QS wave detection (Negative QRS) ---
        for (int i = 0; i < Constant::TOTAL_RHYTHM_LEADS; i++)
        {
            auto result = findMaxQrsLead(false, negativePositiveQrs);
            iNegQrsLead[i] = result[0];
            val = result[1];
            if (val > 0)
            {
                lTotalNegQrs += val;
                negativePositiveQrs[iNegQrsLead[i]].setN(0);
                iNegQrsCount++;
            }
        }
        log("TotalNegQRS = " + std::to_string(lTotalNegQrs) + " NegQRSCount = " + std::to_string(iNegQrsCount));

        // --- Decision Logic ---
        if (iPosQrsCount == Constant::TOTAL_RHYTHM_LEADS && iNegQrsCount == Constant::TOTAL_RHYTHM_LEADS)
        {
            if (lTotalPosQrs >= lTotalNegQrs)
            {
                log("Equal count, RS wins");
                iQrsLead = iPosQrsLead;
            }
            else
            {
                log("Equal count, QS wins");
                iQrsLead = iNegQrsLead;
            }
        }
        else if (iPosQrsCount == Constant::TOTAL_RHYTHM_LEADS)
        {
            log("RS wins");
            iQrsLead = iPosQrsLead;
        }
        else if (iNegQrsCount == Constant::TOTAL_RHYTHM_LEADS)
        {
            log("QS wins");
            iQrsLead = iNegQrsLead;
        }

        // --- Compute Analysis Differences ---
        int iAnaLeads = Constant::TOTAL_RHYTHM_LEADS;
        for (size_t i = 1; i < msAnalysisArray.size(); i++)
        {
            int diff = 0;
            for (int lead : iQrsLead)
            {
                int LNumber = lead + 1;
                diff += msAnalysisArray[i].getvalueByLeadname(LNumber) - msAnalysisArray[i - 1].getvalueByLeadname(LNumber);
            }
            msAnaDataDifference[i].setAllLeads(diff / iAnaLeads);
        }
    }

    std::array<int, 2> findMaxQrsLead(bool positive, const std::vector<NegativelPositiveQrs> &negativePositiveQrs)
    {
        int leadIndex = -1;
        int maxVal = 0;
        for (int j = 0; j < Constant::TOTAL_LEADS; j++)
        {
            const NegativelPositiveQrs &obj = negativePositiveQrs[j];
            int val = positive ? static_cast<int>(obj.getP()) : static_cast<int>(obj.getN());
            if (val > maxVal)
            {
                maxVal = val;
                leadIndex = j;
            }
        }
        return {leadIndex, maxVal};
    }
};

#endif // QRS_H
