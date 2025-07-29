#ifndef ECG_SAMPLE_H
#define ECG_SAMPLE_H

#include <vector>

/**
 * ECG Sample class that represents the ECG data sample
 */
class EcgSample {
private:
    std::vector<int> rawSample;
    
    int getLead3(int sampleFirst, int sampleSecond);
    int getAvrLead(int sampleFirst, int sampleSecond);
    int getAvlLead(int sampleFirst, int sampleSecond);
    int getAvfLead(int sampleFirst, int sampleSecond);

public:
    EcgSample(const std::vector<int>& sample);
    EcgSample();
    
    int getL1();
    int getL2();
    int getL3();
    int getLAvr();
    int getLAvl();
    int getLAvf();
    int getLV1();
    int getLV2();
    int getLV3();
    int getLV4();
    int getLV5();
    int getLV6();
    
    const std::vector<int>& getRawSample() const { return rawSample; }
};

#endif // ECG_SAMPLE_H
