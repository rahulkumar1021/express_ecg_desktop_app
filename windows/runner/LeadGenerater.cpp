#include "LeadGenerater.h"
#include <iostream>
#include <algorithm>

LeadGenerater::LeadGenerater()
    : dividparam(300), minusparam(120), addparam(50), ecgp(800), filterL1(&ecgp), filterL2(&ecgp), filterL3(&ecgp), filterLAvf(&ecgp), filterLAvl(&ecgp), filterLAvr(&ecgp), filterLV1(&ecgp), filterLV2(&ecgp), filterLV3(&ecgp), filterLV4(&ecgp), filterLV5(&ecgp), filterLV6(&ecgp)
{
}

std::vector<double> LeadGenerater::processLeadDataWithScaling(EcgSample &sampleData, bool withScale)
{
    if (withScale)
    {
        return {
            scale(filterL1.highPassFilter(filterL1.lowPassFilter(sampleData.getL1()))),
                scale(filterL2.highPassFilter(filterL2.lowPassFilter(sampleData.getL2()))),
                scale(filterL3.highPassFilter(filterL3.lowPassFilter(sampleData.getL3()))),
                scale(filterLAvr.highPassFilter(filterLAvr.lowPassFilter(sampleData.getLAvr()))),
                scale(filterLAvl.highPassFilter(filterLAvl.lowPassFilter(sampleData.getLAvl()))),
                scale(filterLAvf.highPassFilter(filterLAvf.lowPassFilter(sampleData.getLAvf()))),
                scale(filterLV1.highPassFilter(filterLV1.lowPassFilter(sampleData.getLV1()))),
                scale(filterLV2.highPassFilter(filterLV2.lowPassFilter(sampleData.getLV2()))),
                scale(filterLV3.highPassFilter(filterLV3.lowPassFilter(sampleData.getLV3()))),
                scale(filterLV4.highPassFilter(filterLV4.lowPassFilter(sampleData.getLV4()))),
                scale(filterLV5.highPassFilter(filterLV5.lowPassFilter(sampleData.getLV5()))),
                scale(filterLV6.highPassFilter(filterLV6.lowPassFilter(sampleData.getLV6())))
        };
    }
    else
    {
        return {
            filterL1.highPassFilter(filterL1.lowPassFilter(sampleData.getL1())),
            filterL2.highPassFilter(filterL2.lowPassFilter(sampleData.getL2())),
            filterL3.highPassFilter(filterL3.lowPassFilter(sampleData.getL3())),
            filterLAvr.highPassFilter(filterLAvr.lowPassFilter(sampleData.getLAvr())),
            filterLAvl.highPassFilter(filterLAvl.lowPassFilter(sampleData.getLAvl())),
            filterLAvf.highPassFilter(filterLAvf.lowPassFilter(sampleData.getLAvf())),
            filterLV1.highPassFilter(filterLV1.lowPassFilter(sampleData.getLV1())),
            filterLV2.highPassFilter(filterLV2.lowPassFilter(sampleData.getLV2())),
            filterLV3.highPassFilter(filterLV3.lowPassFilter(sampleData.getLV3())),
            filterLV4.highPassFilter(filterLV4.lowPassFilter(sampleData.getLV4())),
            filterLV5.highPassFilter(filterLV5.lowPassFilter(sampleData.getLV5())),
            filterLV6.highPassFilter(filterLV6.lowPassFilter(sampleData.getLV6()))};
    }
}

double LeadGenerater::scale(double val)
{
    return static_cast<double>(minusparam - val) / dividparam + addparam;
}
