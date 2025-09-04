#pragma once

#include <array>

class EcgsLeadData
{
private:
    int L1, L2, L3, L4, L5, L6, L7, L8, L9, L10, L11, L12;

public:
    // Constructor from std::array of 12 integers
    explicit EcgsLeadData(const std::array<int, 12> &leadData)
        : L1(leadData[0]), L2(leadData[1]), L3(leadData[2]), L4(leadData[3]),
          L5(leadData[4]), L6(leadData[5]), L7(leadData[6]), L8(leadData[7]),
          L9(leadData[8]), L10(leadData[9]), L11(leadData[10]), L12(leadData[11]) {}

    // Constructor from individual lead values
    EcgsLeadData(int l1, int l2, int l3, int l4, int l5, int l6,
                 int l7, int l8, int l9, int l10, int l11, int l12)
        : L1(l1), L2(l2), L3(l3), L4(l4), L5(l5), L6(l6),
          L7(l7), L8(l8), L9(l9), L10(l10), L11(l11), L12(l12) {}

    // Getters
    int getL1() const { return L1; }
    int getL2() const { return L2; }
    int getL3() const { return L3; }
    int getL4() const { return L4; }
    int getL5() const { return L5; }
    int getL6() const { return L6; }
    int getL7() const { return L7; }
    int getL8() const { return L8; }
    int getL9() const { return L9; }
    int getL10() const { return L10; }
    int getL11() const { return L11; }
    int getL12() const { return L12; }

    // Setters
    void setL1(int val) { L1 = val; }
    void setL2(int val) { L2 = val; }
    void setL3(int val) { L3 = val; }
    void setL4(int val) { L4 = val; }
    void setL5(int val) { L5 = val; }
    void setL6(int val) { L6 = val; }
    void setL7(int val) { L7 = val; }
    void setL8(int val) { L8 = val; }
    void setL9(int val) { L9 = val; }
    void setL10(int val) { L10 = val; }
    void setL11(int val) { L11 = val; }
    void setL12(int val) { L12 = val; }

    // Return value based on lead number (1 to 12)
    int getValueByLeadName(int lead) const
    {
        switch (lead)
        {
        case 1:
            return L1;
        case 2:
            return L2;
        case 3:
            return L3;
        case 4:
            return L4;
        case 5:
            return L5;
        case 6:
            return L6;
        case 7:
            return L7;
        case 8:
            return L8;
        case 9:
            return L9;
        case 10:
            return L10;
        case 11:
            return L11;
        case 12:
            return L12;
        default:
            return 0;
        }
    }
};
