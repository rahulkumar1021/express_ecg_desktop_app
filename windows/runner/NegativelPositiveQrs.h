#ifndef NEGATIVELPOSITIVE_QRS_H
#define NEGATIVELPOSITIVE_QRS_H

class NegativelPositiveQrs
{
private:
    float n;
    float p;

public:
    NegativelPositiveQrs(float lNegativeQrs, float lPositiveQrs)
        : n(lNegativeQrs), p(lPositiveQrs) {}

    float getN() const { return n; }
    void setN(float n1) { this->n = n1; }

    float getP() const { return p; }
    void setP(float p1) { this->p = p1; }
};

#endif // NEGATIVELPOSITIVE_QRS_H
