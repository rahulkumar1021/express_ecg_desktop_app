#pragma once

#include <string>
#include <sstream>

class InterpretationResult
{
private:
    std::string hr;
    std::string pr;
    std::string st;
    std::string rr;
    std::string Qt;
    std::string Qtc;
    std::string Qrs;
    std::string pxis;
    std::string Qxis;
    std::string Txis;

    // Helper method to create a measurement JSON string manually
    std::string getMeasurementJSONString(const std::string &name, const std::string &value, const std::string &uom) const
    {
        std::ostringstream oss;
        oss << "{\"name\":\"" << name << "\",\"value\":\"" << value << "\",\"uom\":\"" << uom << "\"}";
        return oss.str();
    }

public:
    // Constructor
    InterpretationResult(const std::string &hr, const std::string &pr, const std::string &st, const std::string &rr,
                         const std::string &qt, const std::string &qtc, const std::string &qrs,
                         const std::string &pxis, const std::string &qxis, const std::string &txis)
        : hr(hr), pr(pr), st(st), rr(rr), Qt(qt), Qtc(qtc), Qrs(qrs), pxis(pxis), Qxis(qxis), Txis(txis) {}

    // Getters
    std::string getHr() const { return hr; }
    std::string getPr() const { return pr; }
    std::string getSt() const { return st; }
    std::string getRr() const { return rr; }
    std::string getQt() const { return Qt; }
    std::string getQtc() const { return Qtc; }
    std::string getQrs() const { return Qrs; }
    std::string getPxis() const { return pxis; }
    std::string getQxis() const { return Qxis; }
    std::string getTxis() const { return Txis; }

    // Setters
    void setHr(const std::string &val) { hr = val; }
    void setPr(const std::string &val) { pr = val; }
    void setSt(const std::string &val) { st = val; }
    void setRr(const std::string &val) { rr = val; }
    void setQt(const std::string &val) { Qt = val; }
    void setQtc(const std::string &val) { Qtc = val; }
    void setQrs(const std::string &val) { Qrs = val; }
    void setPxis(const std::string &val) { pxis = val; }
    void setQxis(const std::string &val) { Qxis = val; }
    void setTxis(const std::string &val) { Txis = val; }

    // Returns JSON string representation of measurements (without external JSON library)
    std::string jsonString() const
    {
        try
        {
            std::ostringstream jsonArray;
            jsonArray << "[";
            jsonArray << getMeasurementJSONString("HR", hr, "bpm") << ",";
            jsonArray << getMeasurementJSONString("PR", pr, "ms") << ",";
            jsonArray << getMeasurementJSONString("ST", st, "ms") << ",";
            jsonArray << getMeasurementJSONString("R-R", rr, "ms") << ",";
            jsonArray << getMeasurementJSONString("QT", Qt, "ms") << ",";
            jsonArray << getMeasurementJSONString("QTc", Qtc, "ms") << ",";
            jsonArray << getMeasurementJSONString("QRs", Qrs, "ms") << ",";
            jsonArray << getMeasurementJSONString("P", pxis, "deg") << ",";
            jsonArray << getMeasurementJSONString("QRS", Qxis, "deg") << ",";
            jsonArray << getMeasurementJSONString("T", Txis, "deg");
            jsonArray << "]";
            return jsonArray.str();
        }
        catch (const std::exception &)
        {
            return "[]";
        }
    }
};