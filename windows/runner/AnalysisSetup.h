#pragma once

class AnalysisSetup
{
private:
    int msPostJpoint;

public:
    // Constructor equivalent to AnalysisSetup(int sPostJpoint)
    explicit AnalysisSetup(int sPostJpoint) : msPostJpoint(sPostJpoint) {}

    // Getter
    int getMsPostJpoint() const
    {
        return msPostJpoint;
    }

    // Setter
    void setMsPostJpoint(int sPostJpoint)
    {
        msPostJpoint = sPostJpoint;
    }
};
