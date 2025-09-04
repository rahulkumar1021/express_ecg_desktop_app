#pragma once

#include <vector>
#include <string>
#include <cmath>
#include <sstream>
#include <iomanip>
#include <iostream>

#include "AnalysisObjectConstant.h"
#include "Tana.h"
#include "Trace.h"
#include "Uanar.h"
#include "EcgsLeadData.h"
#include "Axis.h"
#include "CalculetedObject.h"
#include "InterpretationResult.h"

#include <vector>
#include <string>
#include <iomanip>
#include <sstream>

class Interpretation1
{
public:
    float pd, pr, qt, qrs, rr;
    double qtc;
    double intercommonhret;
    int ptq, ptj, ptst, pttend;
    int pdcnt, prcnt, hrat, hratcnt, rrcnt, qrscnt;
    int qtcnt, qtccnt;

    std::vector<int> tf1;
    std::vector<int> tv1;
    std::vector<int> tv2;
    std::vector<float> poGlobIntervals;
    std::vector<int> poGlobDurations;
    std::vector<Tana> tanaDetails;
    Uanar uanaObject;
    std::vector<Trace> traceDetails;
    std::vector<Trace> traceList;
    std::vector<int> pts;
    bool giLog = false;
    std::vector<float> Res;

    void InitializeAnalysis(double commonhret)
    {
        intercommonhret = commonhret;

        int i, j;
        for (i = 0; i < AnalysisObjectConstant::MAXTRACE; i++)
        {
            std::vector<int> emptyPts;
            Tana tanaObject(emptyPts, false, false, false, 0, 0, 0.0f, 0.0f, 0.0f, 0.0f, -1, -1, 0, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0);
            std::vector<int> emptyTraceData;
            Trace traceObject("", 0, 0, 0, 0, emptyTraceData, 0, 0, 0);
            for (j = 0; j < AnalysisObjectConstant::TRACEWID; j++)
                tanaObject.getPts().push_back(-1);
            tanaDetails.push_back(tanaObject);
            traceList.push_back(traceObject);
        }
        if (giLog)
        {
        }
        std::vector<float> emptyFloatVector;
        uanaObject = Uanar(0, 0, 0, 0, 0.0f, 0.0f, 0.0, 0.0, 0.0f, 0.0f, 0, 0.0f, 0.0f, 0.0f, emptyFloatVector);
        pd = pr = qt = rr = qrs = 0.0f;
        qtc = 0.0;
        pdcnt = prcnt = 0;
        hrat = hratcnt = rrcnt = qrscnt = qtcnt = qtccnt = 0;
    }

    // DecimalFormat equivalent function
    std::string formatDecimal(double value)
    {
        std::ostringstream stream;
        stream << std::fixed << std::setprecision(2) << value;
        return stream.str();
    }

    void SendClassPointers(float poInterval, int poDuration, int iLeadIndex)
    {
        poGlobIntervals.insert(poGlobIntervals.begin() + iLeadIndex, poInterval);
        poGlobDurations.insert(poGlobDurations.begin() + iLeadIndex, poDuration);
    }

    void FillInputData(std::vector<EcgsLeadData> siRawData, std::vector<double> siAnalysisPoints, float siPostJpoint, float iAge)
    {
        giLog = false;
        for (int i = 0; i < AnalysisObjectConstant::MAXTRACE; i++)
        {

            for (int j = 0; j < AnalysisObjectConstant::TRACEWID; j++)
            {
                traceList[i].getArr().push_back(siRawData[j].getValueByLeadName(i + 1));

                if (siAnalysisPoints[j] == AnalysisObjectConstant::POINT_Q)
                {
                    tanaDetails[i].getPts()[j] = AnalysisObjectConstant::QON;
                    if (giLog)
                    {
                    }
                }
                else if (siAnalysisPoints[j] == AnalysisObjectConstant::POINT_J)
                {
                    tanaDetails[i].getPts()[j] = AnalysisObjectConstant::J;
                    if (giLog)
                    {
                    }
                    float iIndex = j + (siPostJpoint + 1) * 10 * AnalysisObjectConstant::TEAK_PER_SECOND / 1000;
                    if (iIndex < AnalysisObjectConstant::TRACEWID)
                    {
                        tanaDetails[i].getPts()[(int)iIndex] = AnalysisObjectConstant::ST;
                    }
                }
            }
        }
        uanaObject.setAge(iAge);
    }

    InterpretationResult analyse(Axis poAxis)
    {
        giLog = false;

        for (int i = 0; i < AnalysisObjectConstant::MAXTRACE; i++)
        {
            anaP(i);
            anaT(i);
            anaparam(i);
            upuana(i);
        }

        anaaxis(poAxis);

        std::string strHr = std::to_string(intercommonhret);
        size_t dotPos = strHr.find('.');
        if (dotPos != std::string::npos)
        {
            strHr = strHr.substr(0, dotPos);
        }

        if (strHr == "0")
        {
            std::string tempHr = std::to_string(tanaDetails[1].getHrat());
            size_t dotPos2 = tempHr.find('.');
            if (dotPos2 != std::string::npos)
            {
                strHr = tempHr.substr(0, dotPos2);
            }
        }

        return InterpretationResult(
            strHr,
            std::to_string(std::stod(formatDecimal(uanaObject.getPr()))),
            std::to_string(std::stod(formatDecimal(tanaDetails[1].getSt()))),
            std::to_string(std::stod(formatDecimal(tanaDetails[1].getRr()))),
            std::to_string(std::stod(formatDecimal(uanaObject.getQt()))),
            std::to_string(std::stod(formatDecimal(uanaObject.getQtc()))),
            std::to_string(std::stod(formatDecimal(tanaDetails[1].getQrs()))),
            std::to_string(std::stod(formatDecimal(uanaObject.getPaxis()))),
            std::to_string(std::stod(formatDecimal(uanaObject.getQaxis()))),
            std::to_string(std::stod(formatDecimal(uanaObject.getTaxis()))));
    }

    void anaP(int lead)
    {
        int i = 0, j = 0, jmin = 0, prevq = 0;
        bool done = false;
        giLog = false;

        tv1.clear(); // Clear previous data
        tv1.resize(AnalysisObjectConstant::TRACEWID, 0);
        for (i = AnalysisObjectConstant::PSTICK; i < AnalysisObjectConstant::TRACEWID; i++)
        {
            tv1[i] = (traceList[lead].getArr()[i] - traceList[lead].getArr()[i - AnalysisObjectConstant::PSTICK]);
            if (giLog)
            {
            }
        }
        for (prevq = -1, i = 0; i < AnalysisObjectConstant::TRACEWID; i++)
        {
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::QON && prevq >= 0)
            {
                jmin = prevq + 84; /* 42 is @350ms */
                if (giLog)
                {
                }
                for (done = false, j = i; !done && j > jmin; j--)
                {
                    if (tv1[j] > AnalysisObjectConstant::PSLOPE && tv1[j - 1] > AnalysisObjectConstant::PSLOPE)
                    {                                    // upright
                        done = isP(lead, j, jmin, true); // true indicates
                        // +ve slope
                        if (giLog)
                        {
                        }
                    }
                    else if (tv1[j] < (-1 * AnalysisObjectConstant::PSLOPE) && tv1[j - 1] < (-1 * AnalysisObjectConstant::PSLOPE))
                    {
                        done = isP(lead, j, jmin, false); // false indicates -ve slope
                        if (giLog)
                        {
                        }
                    }
                    else
                    {
                    }
                }
            }
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::QON)
            {
                prevq = i;
            }
        }
    }

    bool isP(int lead, int j, int jmin, bool posslop)
    {
        int k = 0, l = 0, stpt = 0, peakpt = 0, endpt = 0;
        int side1 = 0, side2 = 0;
        bool done = false;
        if (posslop)
        {
            for (done = false, k = j; !done && k >= jmin; k--)
            {
                if (tv1[k] < (-1 * AnalysisObjectConstant::PSLOPE) && tv1[k - 1] < (-1 * AnalysisObjectConstant::PSLOPE))
                {
                    done = true;
                }
                else
                {
                }
            }
            if (!done)
            {
                return (true);
            }
            for (k++; k >= jmin; k--)
            {

                for (done = true, l = 0; done == true && l < AnalysisObjectConstant::PSTICKL; l++)
                {
                    if (tv1[k - l] < (-1 * AnalysisObjectConstant::PSLOPE))
                    {
                        done = false;
                    }
                }
                if (done)
                {
                    for (endpt = j, l = 1; l <= AnalysisObjectConstant::PSTICK; l++)
                        if (traceList[lead].getArr()[endpt] <= traceList[lead].getArr()[j - l])
                        {
                            endpt = j - l;
                        }
                        else
                        {
                        }
                    for (stpt = k, l = 1; l <= AnalysisObjectConstant::PSTICK; l++)

                        if (traceList[lead].getArr()[stpt] < traceList[lead].getArr()[k - l])
                        {
                            stpt = k - l;
                        }
                        else
                        {
                        }
                    for (peakpt = stpt, l = stpt + 1; l <= endpt; l++)
                        if (traceList[lead].getArr()[l] < traceList[lead].getArr()[peakpt])
                        {
                            peakpt = l;
                        }
                        else
                        {
                        }
                    side1 = traceList[lead].getArr()[stpt] - traceList[lead].getArr()[peakpt];
                    side2 = traceList[lead].getArr()[endpt] - traceList[lead].getArr()[peakpt];

                    if ((endpt - stpt) > AnalysisObjectConstant::PWIDMIN && (endpt - stpt) < AnalysisObjectConstant::PWIDMAX && side1 > AnalysisObjectConstant::PHITMIN && side2 > AnalysisObjectConstant::PHITMIN)
                    {
                        tanaDetails[lead].getPts()[stpt] = AnalysisObjectConstant::PON;
                        tanaDetails[lead].getPts()[peakpt] = AnalysisObjectConstant::PPEAK;
                        if (tanaDetails[lead].getPts()[endpt] != AnalysisObjectConstant::QON)
                        {
                            tanaDetails[lead].getPts()[endpt] = AnalysisObjectConstant::PEND;
                        }
                        else
                        {
                            tanaDetails[lead].getPts()[endpt - 1] = AnalysisObjectConstant::PEND;
                        }
                        return (true);
                    }
                }
            }
            return (true);
        }
        else
        {

            for (done = false, k = j; !done && k >= jmin; k--)
            {
                if (tv1[k] > AnalysisObjectConstant::PSLOPE && tv1[k - 1] > AnalysisObjectConstant::PSLOPE)
                {
                    done = true;
                }
                else
                {
                }
            }
            if (!done)
            {
                return (false);
            }
            for (k++; k >= jmin; k--)
            {

                for (done = true, l = 0; done == true && l < AnalysisObjectConstant::PSTICKL; l++)
                {
                    if (tv1[k - l] > AnalysisObjectConstant::PSLOPE)
                    {
                        done = false;
                    }
                }
                if (done)
                {
                    for (endpt = j, l = 1; l <= AnalysisObjectConstant::PSTICK; l++)
                    {
                        if (traceList[lead].getArr()[endpt] >= traceList[lead].getArr()[j - l])
                        {
                            endpt = j - l;
                        }
                        else
                        {
                        }
                    }
                    for (stpt = k, l = 1; l <= AnalysisObjectConstant::PSTICK; l++)
                    {
                        if (traceList[lead].getArr()[stpt] > traceList[lead].getArr()[k - l])
                        {
                            stpt = k - l;
                            if (giLog)
                            {
                                // Log equivalent - you can replace with your logging mechanism
                                // std::cout << "stpt=" << stpt << "  k=" << k << "  l=" << l << std::endl;
                            }
                        }
                        else
                        {
                        }
                    }
                    for (peakpt = stpt, l = stpt + 1; l <= endpt; l++)
                    {
                        if (traceList[lead].getArr()[l] > traceList[lead].getArr()[peakpt])
                        {
                            peakpt = l;
                        }
                        else
                        {
                        }
                    }
                    side1 = traceList[lead].getArr()[peakpt] - traceList[lead].getArr()[stpt];
                    side2 = traceList[lead].getArr()[peakpt] - traceList[lead].getArr()[endpt];
                    if ((endpt - stpt) > AnalysisObjectConstant::PWIDMIN && (endpt - stpt) < AnalysisObjectConstant::PWIDMAX && side1 > AnalysisObjectConstant::PHITMIN && side2 > AnalysisObjectConstant::PHITMIN)
                    {

                        tanaDetails[lead].getPts()[stpt] = AnalysisObjectConstant::PON;
                        tanaDetails[lead].getPts()[peakpt] = AnalysisObjectConstant::PPEAK;
                        if (tanaDetails[lead].getPts()[endpt] != AnalysisObjectConstant::QON)
                        {
                            tanaDetails[lead].getPts()[endpt] = AnalysisObjectConstant::PEND;
                        }
                        else
                        {
                            tanaDetails[lead].getPts()[endpt - 1] = AnalysisObjectConstant::PEND;
                        }
                        return (true);
                    }
                }
            }
            return (false);
        }
    }

    void anaT(int lead)
    {
        giLog = false;
        int i;

        if (tv1.size() != AnalysisObjectConstant::TRACEWID)
        {
            tv1.resize(AnalysisObjectConstant::TRACEWID, 0);
        }

        for (i = 0; i < AnalysisObjectConstant::TRACEWID; i++)
        {
            tv1[i] = 0;
        }
        for (i = AnalysisObjectConstant::TSTICK; i < AnalysisObjectConstant::TRACEWID; i++)
        {
            tv1[i] = traceList[lead].getArr()[i] - traceList[lead].getArr()[i - AnalysisObjectConstant::TSTICK];
        }
        for (i = 0; i < AnalysisObjectConstant::TRACEWID; i++)
        {
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::ST)
            {
                isT(lead, i);
            }
        }
    }

    bool anaparam(int lead)
    {
        giLog = false;

        bool done;
        int qons[3];
        int i, j, jmax, qcnt;
        int pos1, pos2, pos3, val, val1, val2, vmin, vmax;
        int lenp1, lenp2;
        double dval1, dval2;

        float pval, tval;
        int qpeak, ppeak, npeak, speak, ppeakat, npeakat, qrcross, rscross; // added.
        int center, off;
        float vall;
        float valst;

        tval = vall = 0;
        pval = 0;
        valst = 0;

        ptq = ptj = ptst = -1;

        lenp1 = lenp2 = -1;

        for (qcnt = 0, i = 0; qcnt < 3 && i < AnalysisObjectConstant::TRACEWID; i++)
        {

            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::QON)
            {
                qons[qcnt] = i;
                qcnt++;
            }
        }

        if (qcnt < 2)
        {

            return false;
        }
        else // till the end of the function.
        {

            val = (qons[qcnt - 1] - qons[0]) / (qcnt - 1);
            // Log.d equivalent - replace with your logging mechanism
            // std::cout << "hrat:-" << ((60000.0 / (val * 8.25)) * 2) << std::endl;
            tanaDetails[lead].setHrat((60000.0 / (val * 8.25)) * 2);
            if (tanaDetails[lead].getHrat() > 0)
            {
                hratcnt++;

                hrat += tanaDetails[lead].getHrat();
            }

            tanaDetails[lead].setRr(val * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
            if (tanaDetails[lead].getRr() > 0)
            {
                rrcnt++;
                rr += tanaDetails[lead].getRr();
            }

            if (giLog)
            {
                // std::cout << "\nlead='" << lead << "' qcnt='" << qcnt << "'" << std::endl;
            }
            ptq = qons[1];
            jmax = (qcnt > 2) ? qons[2] : AnalysisObjectConstant::TRACEWID;

            for (j = qons[1]; j < jmax; j++)
            {
                if (tanaDetails[lead].getPts()[j] == AnalysisObjectConstant::J)
                {
                    tanaDetails[lead].setQrs((j - qons[1]) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                    qrscnt++;
                    qrs += tanaDetails[lead].getQrs();
                    ptj = j;
                    tanaDetails[lead].setQrsok(true);
                }
                else
                {
                }

                if (tanaDetails[lead].getPts()[j] == AnalysisObjectConstant::ST) // todo
                {
                    if (giLog)
                    {
                        // std::cout << "tan[" << lead << "].pts[" << j << "] == " << AnalysisObjectConstant::ST << "=" << j << std::endl;
                    }
                    ptst = j;
                }
                else
                {
                }
            }

            ppeak = npeak = traceList[lead].getArr()[ptq]; // QON(1)
            ppeakat = npeakat = ptq;
            for (j = (int)(ptq + 1); j < ptj; j++)
            {
                if (traceList[lead].getArr()[j] > ppeak)
                {
                    ppeak = traceList[lead].getArr()[j];
                    ppeakat = j;
                }
                if (traceList[lead].getArr()[j] < npeak)
                {
                    npeak = traceList[lead].getArr()[j];
                    npeakat = j;
                }
            }

            if (ppeak > traceList[lead].getArr()[(int)ptq] && ppeak > traceList[lead].getArr()[(int)ptj])
            {

                tanaDetails[lead].setVat((ppeakat - ptq) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                if (giLog)
                {
                    // std::cout << "Interpretation1 tana['" << lead << "'].vat= '" << tanaDetails[lead].getVat() << "'\n" << std::endl;
                }

                tanaDetails[lead].setRa((ppeak - traceList[lead].getArr()[(int)ptq]) / 819.2);
                qpeak = traceList[lead].getArr()[(int)ptq];
                qrcross = round(ptq);
                for (j = (int)(ptq + 1); j <= ppeakat; j++)
                {
                    if (traceList[lead].getArr()[j] < qpeak)
                    {
                        qpeak = traceList[lead].getArr()[j];
                        if (giLog)
                        {
                            // std::cout << "qpeak=" << qpeak << " trace[" << lead << "].arr[" << j << "]=" << traceList[lead].getArr()[j] << std::endl;
                        }
                    }
                    // if(traceList[lead].arr[j] < traceList[lead].arr[ptq])
                    if (traceList[lead].getArr()[j] < traceList[lead].getArr()[(int)ptq])
                    {
                        qrcross = j;
                    }
                }

                speak = traceList[lead].getArr()[(int)ptj];
                rscross = (int)ptj;
                for (j = (int)(ptj - 1); j >= ppeakat; j--)
                {
                    if (traceList[lead].getArr()[j] < speak)
                    {
                        speak = traceList[lead].getArr()[j];
                    }
                    if (traceList[lead].getArr()[j] < traceList[lead].getArr()[(int)ptq])
                    {
                        rscross = j;
                    }
                }

                if (tanaDetails[lead].getQrsok())
                {

                    tanaDetails[lead].setQd((qrcross - ptq) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                    tanaDetails[lead].setSd((ptj - rscross) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                    tanaDetails[lead].setQa((qpeak - traceList[lead].getArr()[ptq]) / 819.2);

                    if (ptj > rscross)
                    {
                        tanaDetails[lead].setSa((speak - traceList[lead].getArr()[qons[1]]) / 819.2);
                    }
                    else
                    {
                        tanaDetails[lead].setSa(0.0);
                    }
                }
                else
                {

                    tanaDetails[lead].setQd(0.0);
                    tanaDetails[lead].setQa(0.0);
                    tanaDetails[lead].setSd(0.0);
                }
            }
            else
            {
                tanaDetails[lead].setQd(0.0);
                tanaDetails[lead].setVat(0.0);
                if (ptj > 0)
                {
                    tanaDetails[lead].setSd((ptj - ptq) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                    // std::cout << "tanaDetails.get(lead).setQd::" << tanaDetails[lead].getSd() << std::endl;
                }
                else
                {
                    // tanaDetails[lead].sd = 0;//later
                    tanaDetails[lead].setSd(0.0);
                    // std::cout << "tanaDetails.get(lead).setQd::" << tanaDetails[lead].getSd() << std::endl;
                }
                tanaDetails[lead].setQa(0.0);
                tanaDetails[lead].setRa(0.0);
                tanaDetails[lead].setSa((npeak - traceList[lead].getArr()[(int)ptq]) / 819.2);
            }
            pos1 = pos2 = pos3 = -1;
            for (i = qons[0] + 1; i < qons[1]; i++)
            {                                                                     // if(
                if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::PON) // todo
                {
                    pos1 = i;
                }
                if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::PPEAK) // todo
                {
                    pos2 = i;
                }
                if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::PEND) // todo
                {
                    pos3 = i;
                }
            }
            if (pos1 >= 0)
            {
                tanaDetails[lead].setPok(true);
                lenp1 = pos1;
                val = traceList[lead].getArr()[pos2] - traceList[lead].getArr()[pos1];
                val += (traceList[lead].getArr()[pos2] - traceList[lead].getArr()[pos3]);
                pval = (float)(val / 2.0 / 820.0);
                if (pval >= 0)
                {
                    tanaDetails[lead].setPapos(pval);

                    tanaDetails[lead].setPtype(AnalysisObjectConstant::PUP);
                }
                else
                {
                    tanaDetails[lead].setPaneg(pval);

                    tanaDetails[lead].setPtype(AnalysisObjectConstant::PINV);
                }

                pd += (pos3 - pos1) * 1000.0 / AnalysisObjectConstant::TICKPERSEC;

                tanaDetails[lead].setPr((float)((i - pos1) * 1000.0 / AnalysisObjectConstant::TICKPERSEC));
                pr += (i - pos1) * 1000.0 / AnalysisObjectConstant::TICKPERSEC;
                if (giLog)
                {
                    // std::cout << "\n gaurav pd = " << pd << " pr = " << pr << " pos3 =" << pos3 << " pos1=" << pos1 << " i=" << i << " pdcnt=" << pdcnt << " prcnt=" << prcnt << "QRS:" << qrs << std::endl;
                }
                pdcnt++;
                prcnt++;
            }

            jmax = (qcnt > 2) ? qons[2] : AnalysisObjectConstant::TRACEWID;
            pos1 = pos2 = -1;
            for (j = qons[1]; j < jmax; j++)
            {

                if (tanaDetails[lead].getPts()[j] == AnalysisObjectConstant::ST)
                {
                    pos1 = j;
                    if (giLog)
                    {
                        // std::cout << "\n pos1=" << pos1 << " j=" << j << std::endl;
                    }
                }

                if (tanaDetails[lead].getPts()[j] == AnalysisObjectConstant::TEND)
                {
                    pos2 = j;
                    if (giLog)
                    {
                        // std::cout << "\n pos2=" << pos2 << " j=" << j << " " << std::endl;
                    }
                }
            }
            if (pos1 >= 0 && pos2 >= 0)
            {
                tanaDetails[lead].setTok(true);
                lenp2 = pos2;
                vmin = vmax = traceList[lead].getArr()[pos1];
                for (j = pos1 + 1; j <= pos2; j++)
                {
                    if (traceList[lead].getArr()[j] < vmin)
                    {
                        vmin = traceList[lead].getArr()[j];
                        if (giLog)
                        {
                            // std::cout << "\n vmin='" << vmin << "' trace[" << lead << "].arr[" << j << "]= " << traceList[lead].getArr()[j] << std::endl;
                        }
                    }
                    // if( traceList[lead].arr[j] > vmax)
                    if (traceList[lead].getArr()[j] > vmax)
                    {
                        // vmax = traceList[lead].arr[j];
                        vmax = traceList[lead].getArr()[j];
                        if (giLog)
                        {
                            // std::cout << "\n vmax=" << vmax << " trace[" << lead << "].arr[" << j << "]=" << traceList[lead].getArr()[j] << " " << std::endl;
                        }
                    }
                }
                tval = (float)((vmax - vmin) / 820.0);

                tanaDetails[lead].setQt((pos2 - qons[1]) * 1000.0 / AnalysisObjectConstant::TICKPERSEC);
                qt += tanaDetails[lead].getQt();
                qtcnt++;
                dval1 = tanaDetails[lead].getQt() / 1000.0;
                dval2 = tanaDetails[lead].getRr() / 1000.0;
                if (dval2 > 0)
                {
                    tanaDetails[lead].setQtc((dval1 / sqrt(dval2)) * 1000);

                    qtc += tanaDetails[lead].getQtc();
                    qtccnt++;
                }
                val = (vmax - vmin) * 2 / 10;
                if ((vmax - val) > traceList[lead].getArr()[pos1] && (vmax - val) > traceList[lead].getArr()[pos2] && (vmin + val) < traceList[lead].getArr()[pos1] && (vmin + val) < traceList[lead].getArr()[pos2])
                {
                    tanaDetails[lead].setTtype(AnalysisObjectConstant::TBI);
                    if ((vmax - val) > (vmin + val))
                    {
                        tanaDetails[lead].setTapos(tval);
                    }
                    else
                    {
                        tanaDetails[lead].setTaneg(-1 * tval);
                    }
                    if (giLog)
                    {
                        // std::cout << "\n tana[" << lead << "].tapos=" << tanaDetails[lead].getTapos() << "  tana[ tapos ].taneg=" << tanaDetails[lead].getTaneg() << std::endl;
                    }
                }
                else
                {
                    for (done = false, j = pos1 + 1; !done && j < pos2; j++)
                    {
                        val1 = traceList[lead].getArr()[j - 1] - traceList[lead].getArr()[j - 1 - AnalysisObjectConstant::TSTICK];
                        val2 = traceList[lead].getArr()[j] - traceList[lead].getArr()[j - AnalysisObjectConstant::TSTICK];

                        if (val1 > AnalysisObjectConstant::TSLOPMIN && val2 > AnalysisObjectConstant::TSLOPMIN)
                        {
                            done = true;
                            tanaDetails[lead].setTtype(AnalysisObjectConstant::TUP);
                        }
                        else if (val1 < (-1 * AnalysisObjectConstant::TSLOPMIN) && val2 < (-1 * AnalysisObjectConstant::TSLOPMIN))
                        {
                            done = true;
                            tanaDetails[lead].setTtype(AnalysisObjectConstant::TINV);
                        }
                        else
                        {
                        }
                    }
                }
            }
            if (tanaDetails[lead].getTtype() == AnalysisObjectConstant::TUP)
            {
                tanaDetails[lead].setTapos(tval);
            }
            else if (tanaDetails[lead].getTtype() == AnalysisObjectConstant::TINV)
            {
                tanaDetails[lead].setTaneg(-1 * tval);
            }

            tanaDetails[lead].setLen((qons[qcnt - 1] - qons[0]) / (qcnt - 1));
            if (lenp1 >= 0)
            {
                tanaDetails[lead].setSpt(lenp1 - 15);
            }
            else
            {

                tanaDetails[lead].setSpt(qons[1] - tanaDetails[lead].getLen() * 3 / 10);
            }

            if (lenp2 >= 0 && (lenp2 - tanaDetails[lead].getSpt() + 10) > tanaDetails[lead].getLen())
            {
                tanaDetails[lead].setLen(lenp2 - tanaDetails[lead].getSpt() + 5);
            }
            if ((tanaDetails[lead].getSpt() + tanaDetails[lead].getLen()) > AnalysisObjectConstant::TRACEWID)
            {
                tanaDetails[lead].setLen(AnalysisObjectConstant::TRACEWID - tanaDetails[lead].getSpt());
            }

            if (tanaDetails[lead].getQrsok())
            {
                valst = traceList[lead].getArr()[(int)ptst] - traceList[lead].getArr()[(int)ptq];
                tanaDetails[lead].setSt(((valst * 500) / 4096) / 10);

                if (tanaDetails[lead].getSt() < -5 || tanaDetails[lead].getSt() > 7)
                    tanaDetails[lead].setSt(0);

                center = (ptj + 9);
                if (giLog)
                {
                    // std::cout << "\ncenter=" << center << " ptj=" << ptj << std::endl;
                }
                off = (20 * AnalysisObjectConstant::TICKPERSEC / 1000) + 1; // 20MS
                if ((center + off) < AnalysisObjectConstant::TRACEWID && (center - off) > 0)
                {

                    vall = traceList[lead].getArr()[(int)(center + off)] - traceList[lead].getArr()[(int)(center - off)];

                    vall = vall * 1000 / 40;

                    tanaDetails[lead].setStslop(((vall * 50) / 4096) / 10);
                    if (giLog)
                    {

                        // std::cout << "\ntana[" << lead << "].sts =" << tanaDetails[lead].getStslop() << " " << std::endl;
                    }
                }
                else
                {
                }
            }

            return true;

        } // end of else loop
    }

    void isT(int lead, int i)
    {
        giLog = false;
        int j = 0, k = 0;
        int jmin, jmax, slope, vmin, vmax;
        bool done, gotit;
        jmin = i + AnalysisObjectConstant::TSEARCHL; // todo not found in file
        jmax = i + AnalysisObjectConstant::TSEARCHR; // todo not found in file

        for (k = i; k < (AnalysisObjectConstant::TRACEWID - AnalysisObjectConstant::TSTICKL) && tanaDetails[lead].getPts()[k] != AnalysisObjectConstant::PON && tanaDetails[lead].getPts()[k] != AnalysisObjectConstant::QON; k++)
            ;

        if (jmax > k)
        {
            jmax = k;
        }
        slope = 0;
        for (j = (int)jmin; j < jmax; j++)
        {
            if (abs(tv1[j]) > slope)
            {
                slope = abs(tv1[j]);
            }
        }
        slope = slope / AnalysisObjectConstant::TSLOPDIV;

        if (slope < AnalysisObjectConstant::TSLOPMIN)
        {
            slope = AnalysisObjectConstant::TSLOPMIN;
        }
        if (slope > AnalysisObjectConstant::TSLOPMAX)
        {
            slope = AnalysisObjectConstant::TSLOPMAX;
        }
        for (done = false, j = (int)jmin; !done && j < jmax; j++)
        {
            for (gotit = true, k = 0; gotit && k < AnalysisObjectConstant::TSTICKL; k++)
            {
                if (abs(tv1[j + k]) > slope)
                {
                    gotit = false;
                }
            }
            if (gotit)
            {
                done = true;
            }
        }
        if (done)
        {
            j = j - 1;
            vmin = vmax = traceList[lead].getArr()[i];
            for (k = i + 1; k <= j; k++)
            {
                if (traceList[lead].getArr()[k] < vmin)
                {
                    vmin = traceList[lead].getArr()[k];
                }
                if (traceList[lead].getArr()[k] > vmax)
                {
                    vmax = traceList[lead].getArr()[k];
                }
            }
            if ((j - i) > AnalysisObjectConstant::TWIDMIN && (j - i) < AnalysisObjectConstant::TWIDMAX && (vmax - vmin) > AnalysisObjectConstant::THITMIN)
            {
                tanaDetails[lead].getPts()[j] = AnalysisObjectConstant::TEND;
                pttend = j;
            }
        }
    }

    void anaaxis(Axis poAxis)
    {
        giLog = false;
        int leadI, leadaVF, iLeadII;
        double iValII;
        double valIp = 0, valaVFp = 0, valIqrs = 0, valaVFqrs = 0, valIt = 0, valaVFt = 0;
        float valIIqrs = 0, valIIt = 0;
        std::vector<std::string> str;
        std::string str1;
        std::vector<CalculetedObject> aftercalculetedObject;
        leadI = 0;
        leadaVF = 5;
        iLeadII = 1;

        for (int p = 0; p < AnalysisObjectConstant::TOTAL_LEADS; p++)
        {
            aftercalculetedObject.push_back(CalculetedObject(0, 0, 0, 0, 0, 0, 0, 0, 0));
        }
        iValII = (tanaDetails[iLeadII].getPapos() + tanaDetails[iLeadII].getPaneg()) * 1000;
        valaVFp = (tanaDetails[leadaVF].getPapos() + tanaDetails[leadaVF].getPaneg()) * 1000;
        valIp = (tanaDetails[leadI].getPapos() + tanaDetails[leadI].getPaneg()) * 1000;

        if (valaVFp == 0 && valIp == 0)
        {
            tanaDetails[0].setPok(false);
            tanaDetails[5].setPok(false);
        }
        else
        {
            tanaDetails[0].setPok(true);
            tanaDetails[5].setPok(true);
            if (valaVFp == 0 && valIp != 0)
            {
                if (valIp > iValII) // If lead I is > lead II value, then can't calculate.
                    valaVFp = 0;
                else
                    valaVFp = sqrt((iValII * iValII) - (valIp * valIp));
            }
            if (valIp == 0 && valaVFp != 0)
            {
                if (valaVFp > iValII) // If lead aVF is > lead II value, then can't calculate.
                    valIp = 0;
                else
                    valIp = sqrt((iValII * iValII) - (valaVFp * valaVFp));
            }
        }
        aftercalculetedObject[leadI] = anaaxisval(leadI, valIqrs, valIt);
        aftercalculetedObject[leadaVF] = anaaxisval(leadaVF, valaVFqrs, valaVFt);
        aftercalculetedObject[iLeadII] = anaaxisval(iLeadII, valIIqrs, valIIt);
        if (valIt == 0 && valaVFt == 0)
        {
            tanaDetails[0].setTok(false);
            tanaDetails[5].setTok(false);
        }
        else
        {
            tanaDetails[0].setTok(true);
            tanaDetails[5].setTok(true);
            if (valaVFt == 0 && valIt != 0)
            {
                if (valIt > iValII) // If lead I is > lead II value, then can't calculate.
                    valaVFt = 0;
                else
                    valaVFt = sqrt((iValII * iValII) - (valIt * valIt));
            }
            if (valIt == 0 && valaVFt != 0)
            {
                if (valaVFp > iValII) // If lead aVF is > lead II value, then can't calculate.
                    valIp = 0;
                else
                    valIp = sqrt((iValII * iValII) - (valaVFp * valaVFp));
            }
        }
        uanaObject.setPaxis(anaaxiscal(valIp, valaVFp));
        uanaObject.setQaxis(anaaxiscal(aftercalculetedObject[leadI].getValqrs(), aftercalculetedObject[leadaVF].getValqrs()));
        uanaObject.setTaxis(anaaxiscal(aftercalculetedObject[leadI].getValt(), aftercalculetedObject[leadaVF].getValt()));
    }

    CalculetedObject anaaxisval(int lead, double valqrs, double valt)
    {
        giLog = false;
        int i = 0;
        double imax = 0, ptqon = 0, valmin = 0, valmax = 0;
        ptj = 0;
        ptst = 0;
        pttend = 0;

        imax = tanaDetails[lead].getSpt() + tanaDetails[lead].getLen();
        ptqon = ptj = ptst = pttend = -1;
        if (giLog)
        {
            // std::cout << "imax =" << imax << " tana[" << lead << "].spt =" << tanaDetails[lead].getSpt() << "  tana[" << lead << "].len =" << tanaDetails[lead].getLen() << std::endl;
        }
        for (i = round(tanaDetails[lead].getSpt()); i < imax; i++)
        {

            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::QON)
            {
                ptqon = i;
            }
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::J)
            {
                ptj = i;
            }
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::ST)
            {
                ptst = i;
            }
            if (tanaDetails[lead].getPts()[i] == AnalysisObjectConstant::TEND)
            {
                pttend = i;
            }
        }
        if (ptqon >= 0 && ptj >= 0)
        {
            valmin = valmax = traceList[lead].getArr()[(int)ptqon];
            for (i = (int)(ptqon + 1); i <= ptj; i++)
            {
                if (valmin > traceList[lead].getArr()[i])
                {
                    valmin = traceList[lead].getArr()[i];
                }
                if (valmax < traceList[lead].getArr()[i])
                {
                    valmax = traceList[lead].getArr()[i];
                }
            }
            valqrs = (valmax - traceList[lead].getArr()[(int)ptqon]) - (traceList[lead].getArr()[(int)ptqon] - valmin);
        }
        else
        {
            valqrs = 0;
        }

        if (ptst >= 0 && pttend >= 0)
        {
            valmin = valmax = traceList[lead].getArr()[(int)pttend];
            for (i = (int)ptst; i < pttend; i++)
            {
                if (valmin > traceList[lead].getArr()[i])
                {
                    valmin = traceList[lead].getArr()[i];
                }
                if (valmax < traceList[lead].getArr()[i])
                {
                    valmax = traceList[lead].getArr()[i];
                }
            }
            valt = (valmax - traceList[lead].getArr()[(int)pttend]) - (traceList[lead].getArr()[(int)pttend] - valmin);
        }
        else
        {
            valt = 0;
        }
        return CalculetedObject(imax, ptqon, ptj, ptst, pttend, valmin, valmax, valt, valqrs);
    }

    double anaaxiscal(double valI, double valaVF)
    {
        double dia, ang;
        if (valaVF == 0 && valI >= 0)
        {
            return (0);
        }
        if (valaVF == 0 && valI < 0)
        {
            return (180);
        }
        if (valI == 0 && valaVF > 0)
        {
            return (90);
        }
        if (valI == 0 && valaVF < 0)
        {
            return (-90);
        }
        dia = sqrt((valI * valI) + (valaVF * valaVF));
        if (valI > 0 && valaVF > 0)
        {
            ang = asin(valaVF / dia);
        }
        else if (valI < 0 && valaVF > 0)
        {
            ang = asin(valI * -1.0 / dia) + (3.14 / 2.0); // M_PI
        }
        else if (valI < 0 && valaVF < 0)
        {
            ang = (asin((valI * -1.0 / dia) * -1.0) * -1.0) - (3.14 / 2.0); // M_PI
        }
        else if (valI > 0 && valaVF < 0)
        {
            ang = asin(valaVF * -1.0 / dia) * -1.0;
        }
        else
        {
            ang = 0.0;
        }
        return ((ang * 180.0 / 3.14)); // M_PI
    }

    void upuana(int lead)
    {
        giLog = false;
        if (hratcnt > 0)
        {
            uanaObject.setHr(hrat / hratcnt);
        }
        if (prcnt > 0)
        {
            uanaObject.setPr(pr / prcnt);
        }
        if (pdcnt > 0)
        {
            uanaObject.setPd(pd / pdcnt);
        }
        if (rrcnt > 0)
        {
            uanaObject.setRr(rr / rrcnt);
        }
        if (qrscnt > 0)
        {
            uanaObject.setQrs(qrs / qrscnt);
        }
        if (qtcnt > 0)
        {
            uanaObject.setQt((double)(qt / qtcnt));
        }
        if (qtccnt > 0)
        {
            uanaObject.setQtc((qtc / qtccnt));
        }
    }
};