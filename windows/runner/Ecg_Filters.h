// Ecg_Filters.h
#ifndef ECG_FILTERS_H
#define ECG_FILTERS_H

#include "EcgParameters.h"
#include <vector>

class Ecg_Filters {
public:
    EcgParameters* ecgParameters;
    long long previousLpfiltValue = 0;
    long long previousPreviousLpfiltValue = 0;
    std::vector<int> lpfiltBuffer;
    int lpfiltIndex = 0;
    long long previousHpfiltValue = 0;
    std::vector<int> hpfiltBuffer;
    int hpfiltIndex = 0;

    Ecg_Filters(EcgParameters* paramEcgParameters)
        : ecgParameters(paramEcgParameters),
          lpfiltBuffer(paramEcgParameters->lowPassFilterWindow, 0),
          hpfiltBuffer(paramEcgParameters->highPassFilterWindow, 0) {}

    double lowPassFilter(double paramInt) {
        int lpfiltHalfWindowIndex = lpfiltIndex - ecgParameters->lowPassFilterWindow / 2;
        if (lpfiltHalfWindowIndex < 0) lpfiltHalfWindowIndex += ecgParameters->lowPassFilterWindow;
        // Use int64_t for all intermediate calculations, and cast paramInt to int for buffer
        int64_t prevLpfiltValue2x = previousLpfiltValue << 1;
        int64_t lpfiltBufferHalf = static_cast<int64_t>(lpfiltBuffer[lpfiltHalfWindowIndex]) << 1;
        int64_t lpfiltValue = prevLpfiltValue2x - previousPreviousLpfiltValue + static_cast<int64_t>(paramInt) - lpfiltBufferHalf + lpfiltBuffer[lpfiltIndex];
        previousPreviousLpfiltValue = previousLpfiltValue;
        previousLpfiltValue = lpfiltValue;
        int window = ecgParameters->lowPassFilterWindow;
        int64_t denom = static_cast<int64_t>(window) * window / 4;
        int filteredValue = static_cast<int>(lpfiltValue / denom);
        lpfiltBuffer[lpfiltIndex] = static_cast<int>(paramInt);
        if (++lpfiltIndex == window) lpfiltIndex = 0;
        return static_cast<double>(filteredValue);
    }

    double highPassFilter(double paramInt) {
        // Use int64_t for all intermediate calculations, and cast paramInt to int for buffer
        previousHpfiltValue += static_cast<int64_t>(paramInt) - hpfiltBuffer[hpfiltIndex];
        int window = ecgParameters->highPassFilterWindow;
        int hpfiltHalfWindowIndex = hpfiltIndex - window / 2;
        if (hpfiltHalfWindowIndex < 0) hpfiltHalfWindowIndex += window;
        int64_t avg = previousHpfiltValue / window;
        int filteredValue = hpfiltBuffer[hpfiltHalfWindowIndex] - static_cast<int>(avg);
        hpfiltBuffer[hpfiltIndex] = static_cast<int>(paramInt);
        if (++hpfiltIndex == window) hpfiltIndex = 0;
        return static_cast<double>(filteredValue);
    }
};

#endif // ECG_FILTERS_H
