#include "EcgSample.h"

EcgSample::EcgSample(const std::vector<int>& sample) : rawSample(sample) {
}

EcgSample::EcgSample() : rawSample(8, 0) {
}

int EcgSample::getL1() {
    return rawSample[0];
}

int EcgSample::getL2() {
    return rawSample[1];
}

int EcgSample::getL3() {
    return getLead3(rawSample[0], rawSample[1]);
}

int EcgSample::getLAvr() {
    return getAvrLead(rawSample[0], rawSample[1]);
}

int EcgSample::getLAvl() {
    return getAvlLead(rawSample[0], rawSample[1]);
}

int EcgSample::getLAvf() {
    return getAvfLead(rawSample[0], rawSample[1]);
}

int EcgSample::getLV1() {
    return rawSample[2];
}

int EcgSample::getLV2() {
    return rawSample[3];
}

int EcgSample::getLV3() {
    return rawSample[4];
}

int EcgSample::getLV4() {
    return rawSample[5];
}

int EcgSample::getLV5() {
    return rawSample[6];
}

int EcgSample::getLV6() {
    return rawSample[7];
}

int EcgSample::getLead3(int sampleFirst, int sampleSecond) {
    return (sampleSecond - sampleFirst) + 8388608;
}

int EcgSample::getAvrLead(int sampleFirst, int sampleSecond) {
    return -(sampleFirst + sampleSecond) / 2;
}

int EcgSample::getAvlLead(int sampleFirst, int sampleSecond) {
    return (sampleFirst - (sampleSecond / 2));
}

int EcgSample::getAvfLead(int sampleFirst, int sampleSecond) {
    return (sampleSecond - (sampleFirst / 2));
}
