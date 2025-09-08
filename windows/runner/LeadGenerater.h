#pragma once
#include <vector>
#include "EcgParameters.h"
#include "Ecg_Filters.h"
#include "EcgSample.h"

class LeadGenerater
{
public:
    LeadGenerater();
    ~LeadGenerater() = default;

    std::vector<double> processLeadDataWithScaling(EcgSample &sampleData, bool withScale);
    double scale(double val);

private:
       int dividparam;
    int minusparam;
    int addparam;
    EcgParameters ecgp;
    Ecg_Filters filterL1;
    Ecg_Filters filterL2;
    Ecg_Filters filterL3;
    Ecg_Filters filterLAvr;
    Ecg_Filters filterLAvl;
    Ecg_Filters filterLAvf;
    Ecg_Filters filterLV1;
    Ecg_Filters filterLV2;
    Ecg_Filters filterLV3;
    Ecg_Filters filterLV4;
    Ecg_Filters filterLV5;
    Ecg_Filters filterLV6;
};
