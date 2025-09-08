#ifndef CALCULATED_OBJECT_H
#define CALCULATED_OBJECT_H

class CalculetedObject
{
private:
    double imax;
    double ptqon;
    double ptj;
    double ptst;
    double pttend;
    double valmin;
    double valmax;
    double valt;
    double valqrs;

public:
    CalculetedObject(double Imax, double Ptqon, double Ptj, double Ptst,
                     double Pttend, double Valmin, double Valmax, double Valt,
                     double Valqrs)
        : imax(Imax), ptqon(Ptqon), ptj(Ptj), ptst(Ptst), pttend(Pttend),
          valmin(Valmin), valmax(Valmax), valt(Valt), valqrs(Valqrs) {}

    // Getters
    double getImax() const { return imax; }
    double getPtqon() const { return ptqon; }
    double getPtj() const { return ptj; }
    double getPtst() const { return ptst; }
    double getPttend() const { return pttend; }
    double getValmin() const { return valmin; }
    double getValmax() const { return valmax; }
    double getValt() const { return valt; }
    double getValqrs() const { return valqrs; }

    // Setters
    void setImax(double localimax) { this->imax = localimax; }
    void setPtqon(double localptqon) { this->ptqon = localptqon; }
    void setPtj(double localptj) { this->ptj = localptj; }
    void setPtst(double localptst) { this->ptst = localptst; }
    void setPttend(double localpttend) { this->pttend = localpttend; }
    void setValmin(double localvalmin) { this->valmin = localvalmin; }
    void setValmax(double localvalmax) { this->valmax = localvalmax; }
    void setValt(double localvalt) { this->valt = localvalt; }
    void setValqrs(double localvalqrs) { this->valqrs = localvalqrs; }
};

#endif // CALCULATED_OBJECT_H
