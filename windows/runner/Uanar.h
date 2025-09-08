#ifndef UANAR_H
#define UANAR_H

#include <vector>

class Uanar
{
private:
  float age;
  double paxis;
  double qaxis;
  double taxis;
  double pd;
  double qrs;
  double qt;
  double qtc;
  double pr;
  double rr;
  double hr;
  float rrave;
  float rrmin;
  float rrmax;
  std::vector<float> res;

public:
  Uanar(float Age, int Paxis, int Qaxis, int Taxis, float Pd, float Qrs,
        double Qt, double Qtc, float Pr, float Rr, int Hr, float Rrave, float Rrmin,
        float Rrmax, const std::vector<float> &res2)
      : age(Age), paxis(Paxis), qaxis(Qaxis), taxis(Taxis), pd(Pd), qrs(Qrs),
        qt(Qt), qtc(Qtc), pr(Pr), rr(Rr), hr(Hr), rrave(Rrave), rrmin(Rrmin),
        rrmax(Rrmax), res(res2) {}

  // Getters
  float getAge() const { return age; }
  double getPaxis() const { return paxis; }
  double getQaxis() const { return qaxis; }
  double getTaxis() const { return taxis; }
  double getPd() const { return pd; }
  double getQrs() const { return qrs; }
  double getQt() const { return qt; }
  double getQtc() const { return qtc; }
  double getPr() const { return pr; }
  double getRr() const { return rr; }
  double getHr() const { return hr; }
  float getRrave() const { return rrave; }
  float getRrmin() const { return rrmin; }
  float getRrmax() const { return rrmax; }
  const std::vector<float> &getRes() const { return res; }

  // Setters
  void setAge(float localage) { this->age = localage; }
  void setPaxis(double localpaxis) { this->paxis = localpaxis; }
  void setQaxis(double localqaxis) { this->qaxis = localqaxis; }
  void setTaxis(double localtaxis) { this->taxis = localtaxis; }
  void setPd(double localpd) { this->pd = localpd; }
  void setQrs(double localqrs) { this->qrs = localqrs; }
  void setQt(double localqt) { this->qt = localqt; }
  void setQtc(double localqtc) { this->qtc = localqtc; }
  void setPr(double localpr) { this->pr = localpr; }
  void setRr(double localrr) { this->rr = localrr; }
  void setHr(double localhr) { this->hr = localhr; }
  void setRrave(float localrrave) { this->rrave = localrrave; }
  void setRrmin(float localrrmin) { this->rrmin = localrrmin; }
  void setRrmax(float localrrmax) { this->rrmax = localrrmax; }
  void setRes(const std::vector<float> &localres) { this->res = localres; }
};

#endif // UANAR_H
