// EcgParameters.h
#ifndef ECG_PARAMETERS_H
#define ECG_PARAMETERS_H

class EcgParameters {
public:
    int lowPassFilterWindow;
    int highPassFilterWindow;
    EcgParameters(int sampleRate) {
        lowPassFilterWindow = 2 * static_cast<int>(10.0 / (1000.0 / sampleRate) + 0.5);
        highPassFilterWindow = static_cast<int>(600.0 / (1000.0 / sampleRate) + 0.5);
    }
};

#endif // ECG_PARAMETERS_H
