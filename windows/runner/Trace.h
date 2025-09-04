#pragma once

#include <string>
#include <vector>

class Trace
{
private:
    std::string name;
    int st;
    int beg;
    int end;
    int y;
    std::vector<int> arr;
    int filled;
    int gain;
    int age;

public:
    // Constructor
    Trace(const std::string &Name, int St, int Beg, int End, int Y,
          const std::vector<int> &poGlobDurations, int Filled, int Gain, int Age)
        : name(Name), st(St), beg(Beg), end(End), y(Y),
          arr(poGlobDurations), filled(Filled), gain(Gain), age(Age) {}

    // Getters
    const std::string &getName() const
    {
        return name;
    }
    int getSt() const
    {
        return st;
    }
    int getBeg() const
    {
        return beg;
    }
    int getEnd() const
    {
        return end;
    }
    int getY() const
    {
        return y;
    }
    std::vector<int> &getArr()
    {
        return arr;
    }

    // Add mutable getter for arr to allow modification
    std::vector<int> &getArrMutable()
    {
        return arr;
    }

    int getFilled() const
    {
        return filled;
    }
    int getGain() const
    {
        return gain;
    }
    int getAge() const
    {
        return age;
    }

    // Setters
    void setName(const std::string &Name)
    {
        name = Name;
    }
    void setSt(int St)
    {
        st = St;
    }
    void setBeg(int Beg)
    {
        beg = Beg;
    }
    void setEnd(int End)
    {
        end = End;
    }
    void setY(int Y)
    {
        y = Y;
    }
    void setArr(const std::vector<int> &Arr)
    {
        arr = Arr;
    }
    void setFilled(int Filled)
    {
        filled = Filled;
    }
    void setGain(int Gain)
    {
        gain = Gain;
    }
    void setAge(int Age)
    {
        age = Age;
    }
};