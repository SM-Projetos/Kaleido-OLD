#pragma once

#include <QVector>

class AudioSpectrumAnalyzer
{
public:
    static constexpr int FftSize = 2048;
    static constexpr int BandCount = 48;

    static int bandCount();
    static int bandForFrequency(double frequency, int sampleRate);
    static QVector<float> analyze(const QVector<float> &samples, int sampleRate);
};
