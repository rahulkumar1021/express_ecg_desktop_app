#ifndef INTERPRETATION_RESULT_H
#define INTERPRETATION_RESULT_H

#include <string>
#include <vector>
#include <sstream>

struct Measurement
{
    std::string name;
    std::string value;
    std::string uom;

    Measurement(const std::string &n, const std::string &v, const std::string &u)
        : name(n), value(v), uom(u) {}
};

class InterpretationResult
{
private:
    std::vector<Measurement> measurements;
    std::string heartRate, pr, st, rr, qt, qtc, qrs, paxis, qaxis, taxis;

public:
    // Default constructor
    InterpretationResult() = default;

    // Constructor for detailed analysis
    InterpretationResult(const std::string &hr, const std::string &prInt, const std::string &stSeg,
                         const std::string &rrInt, const std::string &qtInt, const std::string &qtcInt,
                         const std::string &qrsDur, const std::string &pAx, const std::string &qAx,
                         const std::string &tAx)
        : heartRate(hr), pr(prInt), st(stSeg), rr(rrInt), qt(qtInt), qtc(qtcInt),
          qrs(qrsDur), paxis(pAx), qaxis(qAx), taxis(tAx) {}

    void addMeasurement(const std::string &name, const std::string &value, const std::string &uom)
    {
        measurements.emplace_back(name, value, uom);
    }

    // Getters for detailed measurements
    std::string getHeartRate() const { return heartRate; }
    std::string getPr() const { return pr; }
    std::string getSt() const { return st; }
    std::string getRr() const { return rr; }
    std::string getQt() const { return qt; }
    std::string getQtc() const { return qtc; }
    std::string getQrs() const { return qrs; }
    std::string getPaxis() const { return paxis; }
    std::string getQaxis() const { return qaxis; }
    std::string getTaxis() const { return taxis; }

    double getHeartRateValue() const
    {
        try
        {
            return std::stod(heartRate);
        }
        catch (...)
        {
            return 0.0;
        }
    }

    std::string jsonString() const
    {
        if (!heartRate.empty())
        {
            // Detailed analysis JSON format
            std::ostringstream oss;
            oss << "[";
            oss << "{\"uom\":\"bpm\",\"name\":\"HR\",\"value\":\"" << heartRate << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"PR\",\"value\":\"" << pr << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"ST\",\"value\":\"" << st << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"R-R\",\"value\":\"" << rr << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"QT\",\"value\":\"" << qt << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"QTc\",\"value\":\"" << qtc << "\"},";
            oss << "{\"uom\":\"ms\",\"name\":\"QRs\",\"value\":\"" << qrs << "\"},";
            oss << "{\"uom\":\"deg\",\"name\":\"P\",\"value\":\"" << paxis << "\"},";
            oss << "{\"uom\":\"deg\",\"name\":\"QRS\",\"value\":\"" << qaxis << "\"},";
            oss << "{\"uom\":\"deg\",\"name\":\"T\",\"value\":\"" << taxis << "\"}";
            oss << "]";
            return oss.str();
        }
        else
        {
            // Original measurements JSON format
            std::ostringstream oss;
            oss << "[";
            for (size_t i = 0; i < measurements.size(); ++i)
            {
                oss << "{\"uom\":\"" << measurements[i].uom << "\","
                    << "\"name\":\"" << measurements[i].name << "\"}";
                if (i < measurements.size() - 1)
                {
                    oss << ",";
                }
            }
            oss << "]";
            return oss.str();
        }
    }
};

#endif // INTERPRETATION_RESULT_H
