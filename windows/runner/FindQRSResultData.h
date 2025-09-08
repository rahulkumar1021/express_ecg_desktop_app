#ifndef FIND_QRS_RESULT_DATA_H
#define FIND_QRS_RESULT_DATA_H

#include "EcgsLeadData.h"
#include "NegativelPositiveQrs.h"
#include "Constant.h"
#include <vector>
#include <memory>

class FindQRSResultData {
private:
    std::vector<double> msAnaPoints;
    std::vector<double> msQPoint;
    double heartRate;
    std::vector<EcgsLeadData> samples2400;
    std::vector<NegativelPositiveQrs> negativePositiveQrs;
    std::vector<EcgsLeadData> analysisDifference;

public:
    FindQRSResultData() : heartRate(0.0) {}

    FindQRSResultData(const std::vector<double>& msAnaPoints, 
                      const std::vector<double>& msQPoint, 
                      double heartRate) 
        : msAnaPoints(msAnaPoints), msQPoint(msQPoint), heartRate(heartRate) {}

    std::vector<EcgsLeadData>& getAnalysisDifference() {
        if (analysisDifference.empty() && !samples2400.empty()) {
            analysisDifference.resize(samples2400.size());
            analysisDifference[0] = EcgsLeadData(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        }
        return analysisDifference;
    }

    void setAnalysisDifference(const std::vector<EcgsLeadData>& localanalysisDifference) {
        this->analysisDifference = localanalysisDifference;
    }

    std::vector<NegativelPositiveQrs>& getNegativePositiveQrs() {
        if (negativePositiveQrs.empty()) {
            negativePositiveQrs.resize(Constant::TOTAL_LEADS, NegativelPositiveQrs(0.0f, 0.0f));
        }
        return negativePositiveQrs;
    }

    void setNegativePositiveQrs(const std::vector<NegativelPositiveQrs>& localnegativePositiveQrs) {
        this->negativePositiveQrs = localnegativePositiveQrs;
    }

    const std::vector<double>& getMsAnaPoints() const { return msAnaPoints; }
    std::vector<double>& getMsAnaPoints() { return msAnaPoints; }
    void setMsAnaPoints(const std::vector<double>& localmsAnaPoints) { this->msAnaPoints = localmsAnaPoints; }

    const std::vector<double>& getMsQPoint() const { return msQPoint; }
    void setMsQPoint(const std::vector<double>& localmsQPoint) { this->msQPoint = localmsQPoint; }

    double getHeartRate() const { return heartRate; }
    void setHeartRate(double localheartRate) { this->heartRate = localheartRate; }

    const std::vector<EcgsLeadData>& getSamples2400() const { return samples2400; }
    void setSamples2400(const std::vector<EcgsLeadData> &localsamples2400) { this->samples2400 = localsamples2400; }
};

#endif // FIND_QRS_RESULT_DATA_H
