#include "audio/AudioSpectrumAnalyzer.h"

#include <QtTest/QtTest>
#include <cmath>
#include <limits>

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

    void frequenciesOutsideAnalysisRangeAreRejected()
    {
        QCOMPARE(AudioSpectrumAnalyzer::bandForFrequency(39.9, 48000), -1);
        QCOMPARE(AudioSpectrumAnalyzer::bandForFrequency(16001.0, 48000), -1);
        QCOMPARE(AudioSpectrumAnalyzer::bandForFrequency(1000.0, 0), -1);
        QCOMPARE(AudioSpectrumAnalyzer::bandForFrequency(1000.0, 16000), -1);
        QVERIFY(AudioSpectrumAnalyzer::bandForFrequency(40.0, 48000) >= 0);
        QVERIFY(AudioSpectrumAnalyzer::bandForFrequency(16000.0, 48000) >= 0);
    }

    void nonFiniteSamplesDoNotContaminateSpectrum()
    {
        QVector<float> samples(2048, std::numeric_limits<float>::quiet_NaN());
        samples[0] = std::numeric_limits<float>::infinity();
        samples[1] = -std::numeric_limits<float>::infinity();

        const auto result = AudioSpectrumAnalyzer::analyze(samples, 48000);
        QCOMPARE(result.size(), 48);
        for (float value : result) {
            QVERIFY(std::isfinite(value));
            QCOMPARE(value, 0.0f);
        }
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
