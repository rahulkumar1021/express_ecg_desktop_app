// LeadGenerater.cpp
#include <iostream>
#include <sstream>
#include <vector>
#include <string>
#include <algorithm>
#include "EcgParameters.h"
#include "Ecg_Filters.h"

class LeadGenerater
{
public:
    int dividparam = 300;
    int minusparam = 120;
    int addparam = 50;
    EcgParameters ecgp = EcgParameters(800);
    Ecg_Filters ecgParametersLead1 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead2 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead3 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead4 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead5 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead6 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead7 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead8 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead9 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead10 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead11 = Ecg_Filters(&ecgp);
    Ecg_Filters ecgParametersLead12 = Ecg_Filters(&ecgp);

    std::string processLeadDataWithScaling(const std::string &data)
    {
        std::string cleanedData = data;
        // Remove 'A,' and ',@' and spaces
        size_t pos;
        while ((pos = cleanedData.find("A,")) != std::string::npos)
            cleanedData.erase(pos, 2);
        while ((pos = cleanedData.find(",@")) != std::string::npos)
            cleanedData.erase(pos, 2);
        cleanedData.erase(std::remove(cleanedData.begin(), cleanedData.end(), ' '), cleanedData.end());
        if (!cleanedData.empty() && cleanedData[0] == ',')
            cleanedData = cleanedData.substr(1);
        if (!cleanedData.empty() && cleanedData[cleanedData.size() - 1] == ',')
            cleanedData.pop_back();
        // std::cout << "Cleaned data: " << cleanedData << std::endl;

        std::vector<std::string> test;
        std::stringstream ss(cleanedData);
        std::string item;
        while (std::getline(ss, item, ','))
            test.push_back(item);

        if (test.size() == 8)
        {
            int lead3 = std::stoi(test[1]) - std::stoi(test[0]) + 8388608;
            int avr = -((std::stoi(test[0]) + std::stoi(test[1])) / 2);
            int avl = std::stoi(test[0]) - (std::stoi(test[1]) / 2);
            int avf = std::stoi(test[1]) - (std::stoi(test[0]) / 2);
            std::vector<std::string> leadList = {
                test[0], test[1], std::to_string(lead3), std::to_string(avr), std::to_string(avl), std::to_string(avf),
                test[2], test[3], test[4], test[5], test[6], test[7]};
            std::string lead;
            for (size_t i = 0; i < leadList.size(); ++i)
            {
                lead += leadList[i];
                if (i != leadList.size() - 1)
                    lead += ",";
            }
            // std::cout << "Generated 12-lead data: " << lead << std::endl;

            std::vector<std::string> strarray;
            std::stringstream ss2(lead);
            while (std::getline(ss2, item, ','))
                strarray.push_back(item);

            std::string str_final =
                std::to_string(ecgParametersLead1.highPassFilter(ecgParametersLead1.lowPassFilter(std::stod(strarray[0])))) + "," +
                std::to_string(ecgParametersLead2.highPassFilter(ecgParametersLead2.lowPassFilter(std::stod(strarray[1])))) + "," +
                std::to_string(ecgParametersLead3.highPassFilter(ecgParametersLead3.lowPassFilter(std::stod(strarray[2])))) + "," +
                std::to_string(ecgParametersLead4.highPassFilter(ecgParametersLead4.lowPassFilter(std::stod(strarray[3])))) + "," +
                std::to_string(ecgParametersLead5.highPassFilter(ecgParametersLead5.lowPassFilter(std::stod(strarray[4])))) + "," +
                std::to_string(ecgParametersLead6.highPassFilter(ecgParametersLead6.lowPassFilter(std::stod(strarray[5])))) + "," +
                std::to_string(ecgParametersLead7.highPassFilter(ecgParametersLead7.lowPassFilter(std::stod(strarray[6])))) + "," +
                std::to_string(ecgParametersLead8.highPassFilter(ecgParametersLead8.lowPassFilter(std::stod(strarray[7])))) + "," +
                std::to_string(ecgParametersLead9.highPassFilter(ecgParametersLead9.lowPassFilter(std::stod(strarray[8])))) + "," +
                std::to_string(ecgParametersLead10.highPassFilter(ecgParametersLead10.lowPassFilter(std::stod(strarray[9])))) + "," +
                std::to_string(ecgParametersLead11.highPassFilter(ecgParametersLead11.lowPassFilter(std::stod(strarray[10])))) + "," +
                std::to_string(ecgParametersLead12.highPassFilter(ecgParametersLead12.lowPassFilter(std::stod(strarray[11]))));

            std::vector<std::string> strarray2;
            std::stringstream ss3(str_final);
            while (std::getline(ss3, item, ','))
                strarray2.push_back(item);
            // std::cout << "Filtered Data : " << str_final << std::endl;
            std::string _12Lead;
            for (size_t i = 0; i < strarray2.size(); ++i)
            {
                _12Lead += std::to_string(sacl(strarray2[i]));
                if (i != strarray2.size() - 1)
                    _12Lead += ",";
            }
            // std::cout << "Final 12-lead processed data: " << _12Lead << std::endl;
            return _12Lead;
        }
        else
        {
            // std::cout << "Error: Expected 8 data points after cleaning, got " << test.size() << std::endl;
            return "";
        }
    }

    double sacl(const std::string &val)
    {
        return (minusparam - std::stod(val)) / dividparam + addparam;
    }
};

// int main() {
//     LeadGenerater lg;
//     std::string testData = "A,8390282,8381502,8388197,8385430,8386067,8390207,8386866,8388733,@";
//     lg.processLeadData(testData);
//     return 0;
//}
