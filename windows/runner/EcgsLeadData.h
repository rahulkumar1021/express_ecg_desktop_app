#ifndef ECGS_LEAD_DATA_H
#define ECGS_LEAD_DATA_H

#include <array>

class EcgsLeadData
{
private:
    int L1, L2, L3, L4, L5, L6, L7, L8, L9, L10, L11, L12;

public:
    EcgsLeadData() : L1(0), L2(0), L3(0), L4(0), L5(0), L6(0),
                     L7(0), L8(0), L9(0), L10(0), L11(0), L12(0) {}

    EcgsLeadData(const std::array<int, 12> &leadData)
        : L1(leadData[0]), L2(leadData[1]), L3(leadData[2]), L4(leadData[3]),
          L5(leadData[4]), L6(leadData[5]), L7(leadData[6]), L8(leadData[7]),
          L9(leadData[8]), L10(leadData[9]), L11(leadData[10]), L12(leadData[11]) {}

    EcgsLeadData(int l1, int l2, int l3, int l4, int l5, int l6, int l7,
                 int l8, int l9, int l10, int l11, int l12)
        : L1(l1), L2(l2), L3(l3), L4(l4), L5(l5), L6(l6),
          L7(l7), L8(l8), L9(l9), L10(l10), L11(l11), L12(l12) {}

    void setAllLeads(int leadData)
    {
        L1 = L2 = L3 = L4 = L5 = L6 = L7 = L8 = L9 = L10 = L11 = L12 = leadData;
    }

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
    void setL1(int l1) { L1 = l1; }
    void setL2(int l2) { L2 = l2; }
    void setL3(int l3) { L3 = l3; }
    void setL4(int l4) { L4 = l4; }
    void setL5(int l5) { L5 = l5; }
    void setL6(int l6) { L6 = l6; }
    void setL7(int l7) { L7 = l7; }
    void setL8(int l8) { L8 = l8; }
    void setL9(int l9) { L9 = l9; }
    void setL10(int l10) { L10 = l10; }
    void setL11(int l11) { L11 = l11; }
    void setL12(int l12) { L12 = l12; }

    int getValueByLeadName(int l) const
    {
        switch (l)
        {
        case 1:
            return getL1();
        case 2:
            return getL2();
        case 3:
            return getL3();
        case 4:
            return getL4();
        case 5:
            return getL5();
        case 6:
            return getL6();
        case 7:
            return getL7();
        case 8:
            return getL8();
        case 9:
            return getL9();
        case 10:
            return getL10();
        case 11:
            return getL11();
        case 12:
            return getL12();
        default:
            return 0;
        }
    }

    int getvalueByLeadname(int l) const
    {
        return getValueByLeadName(l);
    }
};

#endif // ECGS_LEAD_DATA_H
