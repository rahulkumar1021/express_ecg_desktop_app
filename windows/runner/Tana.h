#pragma once

#include <vector>

class Tana
{
private:
    std::vector<int> pts;
    bool qrsok;
    bool pok;
    bool tok;
    int ttype;
    int ptype;
    double papos;
    double paneg;
    double tapos;
    double taneg;
    int spt;
    int len;
    double hrat;
    double rr;
    double qrs;
    float st;
    float stslop;
    float pd;
    float pr;
    double qt;
    double qtc;
    double qa;
    double qd;
    double ra;
    double sa;
    double sd;
    double vat;

public:
    Tana(const std::vector<int> &pts2, bool i, bool Pok, bool Tok, int Ttype, int Ptype,
         double Papos, double Paneg, double Tapos, double Taneg, int Spt, int Len,
         double Hrat, double Rr, double Qrs, float St, float Stslop, float Pd,
         float Pr, double Qt, double Qtc, double Qa, double Qd, double Ra, double Sa,
         double Sd, double Vat)
        : pts(pts2), qrsok(i), pok(Pok), tok(Tok), ttype(Ttype), ptype(Ptype),
          papos(Papos), paneg(Paneg), tapos(Tapos), taneg(Taneg), spt(Spt), len(Len),
          hrat(Hrat), rr(Rr), qrs(Qrs), st(St), stslop(Stslop), pd(Pd), pr(Pr),
          qt(Qt), qtc(Qtc), qa(Qa), qd(Qd), ra(Ra), sa(Sa), sd(Sd), vat(Vat)
    {
    }

    // Getters and setters
    std::vector<int> &getPts() { return pts; }
    std::vector<int> &getPtsMutable() { return pts; } // Added mutable version
    void setPts(const std::vector<int> &pts_) { pts = pts_; }

    bool getQrsok() const { return qrsok; }
    void setQrsok(bool b) { qrsok = b; }

    bool getPok() const { return pok; }
    void setPok(bool b) { pok = b; }

    bool getTok() const { return tok; }
    void setTok(bool b) { tok = b; }

    int getTtype() const { return ttype; }
    void setTtype(int val) { ttype = val; }

    int getPtype() const { return ptype; }
    void setPtype(int val) { ptype = val; }

    double getPapos() const { return papos; }
    void setPapos(double val) { papos = val; }

    double getPaneg() const { return paneg; }
    void setPaneg(double val) { paneg = val; }

    double getTapos() const { return tapos; }
    void setTapos(double val) { tapos = val; }

    double getTaneg() const { return taneg; }
    void setTaneg(double val) { taneg = val; }

    int getSpt() const { return spt; }
    void setSpt(int val) { spt = val; }

    int getLen() const { return len; }
    void setLen(int val) { len = val; }

    double getHrat() const { return hrat; }
    void setHrat(double val) { hrat = val; }

    double getRr() const { return rr; }
    void setRr(double val) { rr = val; }

    double getQrs() const { return qrs; }
    void setQrs(double val) { qrs = val; }

    float getSt() const { return st; }
    void setSt(float val) { st = val; }

    float getStslop() const { return stslop; }
    void setStslop(float val) { stslop = val; }

    float getPd() const { return pd; }
    void setPd(float val) { pd = val; }

    float getPr() const { return pr; }
    void setPr(float val) { pr = val; }

    double getQt() const { return qt; }
    void setQt(double val) { qt = val; }

    double getQtc() const { return qtc; }
    void setQtc(double val) { qtc = val; }

    double getQa() const { return qa; }
    void setQa(double val) { qa = val; }

    double getQd() const { return qd; }
    void setQd(double val) { qd = val; }

    double getRa() const { return ra; }
    void setRa(double val) { ra = val; }

    double getSa() const { return sa; }
    void setSa(double val) { sa = val; }

    double getSd() const { return sd; }
    void setSd(double val) { sd = val; }

    double getVat() const { return vat; }
    void setVat(double val) { vat = val; }
};