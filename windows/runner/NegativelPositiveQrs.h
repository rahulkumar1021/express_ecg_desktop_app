#pragma once

class NegativelPositiveQrs
{
private:
    float n;
    float p;

public:
    // Constructor
    NegativelPositiveQrs(float lNegativeQrs, float lPositiveQrs)
        : n(lNegativeQrs), p(lPositiveQrs) {}

    // Getter for n
    float getN() const
    {
        return n;
    }

    // Setter for n
    void setN(float value)
    {
        n = value;
    }

    // Getter for p
    float getP() const
    {
        return p;
    }

    // Setter for p
    void setP(float value)
    {
        p = value;
    }
};
