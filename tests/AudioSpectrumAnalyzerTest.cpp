#include "audio/AudioSpectrumAnalyzer.h"

#include <QtTest/QtTest>
#include <cmath>

class AudioSpectrumAnalyzerTest : public QObject
{
    Q_OBJECT

private slots:
    void silenceProducesFortyEightZeroBands()
    {
        const auto result = AudioSpectrumAnalyzer::analyze(QVector<float>(2048, 0.0f), 48000);
        QCOMPARE(result.size(), 48);
        for (float value : result)
            QCOMPARE(value, 0.0f);
    }

    void knownSineProducesEnergyInExpectedBand()
    {
        QVector<float> samples(2048);
        constexpr double frequency = 1000.0;
        constexpr double pi = 3.14159265358979323846;
        constexpr int sampleRate = 48000;
        for (int i = 0; i < samples.size(); ++i)
            samples[i] = static_cast<float>(std::sin(2.0 * pi * frequency * i / sampleRate));

        const auto result = AudioSpectrumAnalyzer::analyze(samples, sampleRate);
        const int band = AudioSpectrumAnalyzer::bandForFrequency(frequency, sampleRate);
        QVERIFY(band >= 0);
        QVERIFY(result[band] > 0.0f);
    }

    void invalidInputReturnsFiniteZeroBands()
    {
        for (const auto result : {AudioSpectrumAnalyzer::analyze({}, 48000),
                                   AudioSpectrumAnalyzer::analyze(QVector<float>(2048), 0)}) {
            QCOMPARE(result.size(), 48);
            for (float value : result)
                QCOMPARE(value, 0.0f);
        }
    }

    void allBandValuesAreFiniteAndNormalized()
    {
        QVector<float> samples(2048, 8.0f);
        const auto result = AudioSpectrumAnalyzer::analyze(samples, 48000);
        QCOMPARE(result.size(), 48);
        for (float value : result) {
            QVERIFY(std::isfinite(value));
            QVERIFY(value >= 0.0f);
            QVERIFY(value <= 1.0f);
        }
    }
};

QTEST_GUILESS_MAIN(AudioSpectrumAnalyzerTest)
#include "AudioSpectrumAnalyzerTest.moc"
