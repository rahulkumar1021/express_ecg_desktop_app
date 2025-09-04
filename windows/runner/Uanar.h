#pragma once

#include <vector>

class Uanar
{
private:
  float age;
  double paxis;
  double qaxis;
  double taxis;
  float pd;
  float qrs;
  double qt;
  double qtc;
  float pr; // typeana
  float rr;
  float hr;
  float rrave;
  float rrmin;
  float rrmax;
  std::vector<float> res;

public:
  // Default constructor
  Uanar() : age(0.0f), paxis(0.0), qaxis(0.0), taxis(0.0), pd(0.0f), qrs(0.0f),
            qt(0.0), qtc(0.0), pr(0.0f), rr(0.0f), hr(0.0f), rrave(0.0f),
            rrmin(0.0f), rrmax(0.0f), res() {}

  // Constructor with single float parameter
  Uanar(float Age) : age(Age), paxis(0.0), qaxis(0.0), taxis(0.0), pd(0.0f), qrs(0.0f),
                     qt(0.0), qtc(0.0), pr(0.0f), rr(0.0f), hr(0.0f), rrave(0.0f),
                     rrmin(0.0f), rrmax(0.0f), res() {}

  // Full constructor
  Uanar(float Age, double Paxis, double Qaxis, double Taxis, float Pd, float Qrs,
        double Qt, double Qtc, float Pr, float Rr, float Hr, float Rrave, float Rrmin,
        float Rrmax, const std::vector<float> &res2)
      : age(Age), paxis(Paxis), qaxis(Qaxis), taxis(Taxis), pd(Pd), qrs(Qrs),
        qt(Qt), qtc(Qtc), pr(Pr), rr(Rr), hr(Hr), rrave(Rrave), rrmin(Rrmin),
        rrmax(Rrmax), res(res2) {}

  // Getters
  float getAge() const { return age; }
  double getPaxis() const { return paxis; }
  double getQaxis() const { return qaxis; }
  double getTaxis() const { return taxis; }
  float getPd() const { return pd; }
  float getQrs() const { return qrs; }
  double getQt() const { return qt; }
  double getQtc() const { return qtc; }
  float getPr() const { return pr; }
  float getRr() const { return rr; }
  float getHr() const { return hr; }
  float getRrave() const { return rrave; }
  float getRrmin() const { return rrmin; }
  float getRrmax() const { return rrmax; }
  const std::vector<float> &getRes() const { return res; }

  // Setters
  void setAge(float iAge) { age = iAge; }
  void setPaxis(double val) { paxis = val; }
  void setQaxis(double val) { qaxis = val; }
  void setTaxis(double val) { taxis = val; }
  void setPd(float val) { pd = val; }
  void setQrs(float val) { qrs = val; }
  void setQt(double val) { qt = val; }
  void setQtc(double val) { qtc = val; }
  void setPr(float val) { pr = val; }
  void setRr(float val) { rr = val; }
  void setHr(float val) { hr = val; }
  void setRrave(float val) { rrave = val; }
  void setRrmin(float val) { rrmin = val; }
  void setRrmax(float val) { rrmax = val; }
  void setRes(const std::vector<float> &val) { res = val; }
};