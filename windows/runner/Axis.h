#pragma once

class Axis
{
private:
    int msTAxis;
    int msPAxis;
    int msQAxis;

public:
    // Constructor
    Axis(int msTAxis, int msPAxis, int msQAxis)
        : msTAxis(msTAxis), msPAxis(msPAxis), msQAxis(msQAxis) {}

    // Getters
    int getMsTAxis() const
    {
        return msTAxis;
    }

    int getMsPAxis() const
    {
        return msPAxis;
    }

    int getMsQAxis() const
    {
        return msQAxis;
    }

    // Setters
    void setMsTAxis(int sTaxis)
    {
        msTAxis = sTaxis;
    }

    void setMsPAxis(int sPaxis)
    {
        msPAxis = sPaxis;
    }

    void setMsQAxis(int sQaxis)
    {
        msQAxis = sQaxis;
    }

    // Reinitialize method
    void Reinitialize()
    {
        msTAxis = 0;
        msPAxis = 0;
        msQAxis = 0;
    }
};
