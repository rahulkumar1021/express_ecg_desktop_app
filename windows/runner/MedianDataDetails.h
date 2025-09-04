#pragma once

#include <vector>
#include "Constant.h" // Assuming you have Constant.h with MAX_MED_WIDTH

class MedianDataDetails
{
private:
    float msStAmplitude;
    float msWidth;
    float msMiddlePoint;
    float msRRInterval;
    float msStSlope;
    bool mbOk;
    float msFault;

    std::vector<float> mcPoints;
    std::vector<double> miMedData;

public:
    // Constructor
    MedianDataDetails(float msStAmplitude, float msWidth, float msMiddlePoint,
                      float msRRInterval, float msStSlope, bool mbOk, float msFault)
        : msStAmplitude(msStAmplitude),
          msWidth(msWidth),
          msMiddlePoint(msMiddlePoint),
          msRRInterval(msRRInterval),
          msStSlope(msStSlope),
          mbOk(mbOk),
          msFault(msFault) {}

    // Getters and setters
    float getMsStAmplitude() const { return msStAmplitude; }
    void setMsStAmplitude(float val) { msStAmplitude = val; }

    float getMsWidth() const { return msWidth; }
    void setMsWidth(float val) { msWidth = val; }

    float getMsMiddlePoint() const { return msMiddlePoint; }
    void setMsMiddlePoint(float val) { msMiddlePoint = val; }

    float getMsRRInterval() const { return msRRInterval; }
    void setMsRRInterval(float val) { msRRInterval = val; }

    float getMsStSlope() const { return msStSlope; }
    void setMsStSlope(float val) { msStSlope = val; }

    bool isMbOk() const { return mbOk; }
    void setMbOk(bool val) { mbOk = val; }

    float getMsFault() const { return msFault; }
    void setMsFault(float val) { msFault = val; }

    // Median Points methods
    const std::vector<float> &GetMedianPoints() const
    {
        return mcPoints;
    }

    void SetMedianPoints(size_t iIndex, float iMedPoint)
    {
        if (iIndex < mcPoints.size())
        {
            mcPoints[iIndex] = iMedPoint;
        }
        // else ignore or throw error if you want
    }

    void addMedianPoints(float iMedPoint)
    {
        mcPoints.push_back(iMedPoint);
    }

    // Median Data methods
    void SetMedianData(const std::vector<double> &iMedData)
    {
        miMedData.clear();
        size_t maxWidth = Constant::MAX_MED_WIDTH;
        size_t toCopy = (iMedData.size() < maxWidth) ? iMedData.size() : maxWidth;
        for (size_t i = 0; i < toCopy; ++i)
        {
            miMedData.push_back(iMedData[i]);
        }
        // If you want to pad with zeros in case of less data, you can add it here
    }

    const std::vector<double> &GetMedianData() const
    {
        return miMedData;
    }
};
