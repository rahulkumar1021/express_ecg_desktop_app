#pragma once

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
    // Constructor
    CalculetedObject(double Imax, double Ptqon, double Ptj, double Ptst,
                     double Pttend, double Valmin, double Valmax, double Valt,
                     double Valqrs)
        : imax(Imax), ptqon(Ptqon), ptj(Ptj), ptst(Ptst), pttend(Pttend),
          valmin(Valmin), valmax(Valmax), valt(Valt), valqrs(Valqrs) {}

    // Getters
    double getImax() const
    {
        return imax;
    }
    double getPtqon() const
    {
        return ptqon;
    }
    double getPtj() const
    {
        return ptj;
    }
    double getPtst() const
    {
        return ptst;
    }
    double getPttend() const
    {
        return pttend;
    }
    double getValmin() const
    {
        return valmin;
    }
    double getValmax() const
    {
        return valmax;
    }
    double getValt() const
    {
        return valt;
    }
    double getValqrs() const
    {
        return valqrs;
    }

    // Setters
    void setImax(double value)
    {
        imax = value;
    }
    void setPtqon(double value)
    {
        ptqon = value;
    }
    void setPtj(double value)
    {
        ptj = value;
    }
    void setPtst(double value)
    {
        ptst = value;
    }
    void setPttend(double value)
    {
        pttend = value;
    }
    void setValmin(double value)
    {
        valmin = value;
    }
    void setValmax(double value)
    {
        valmax = value;
    }
    void setValt(double value)
    {
        valt = value;
    }
    void setValqrs(double value)
    {
        valqrs = value;
    }
};
