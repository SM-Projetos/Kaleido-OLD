#include "AudioSpectrumAnalyzer.h"

#include <algorithm>
#include <cmath>
#include <complex>
#include <limits>

namespace {
constexpr double Pi = 3.14159265358979323846;
constexpr double MinFrequency = 40.0;
constexpr double MaxFrequency = 16000.0;

QVector<float> zeroBands()
{
    return QVector<float>(AudioSpectrumAnalyzer::BandCount, 0.0f);
}

double bandEdge(int edge, double maxFrequency)
{
    const double upper = std::min(MaxFrequency, maxFrequency);
    if (upper <= MinFrequency)
        return MinFrequency;
    return MinFrequency * std::pow(upper / MinFrequency,
                                   static_cast<double>(edge) / AudioSpectrumAnalyzer::BandCount);
}
}

int AudioSpectrumAnalyzer::bandCount()
{
    return BandCount;
}

int AudioSpectrumAnalyzer::bandForFrequency(double frequency, int sampleRate)
{
    if (sampleRate <= 0 || !std::isfinite(frequency) || frequency < MinFrequency)
        return -1;

    const double nyquist = sampleRate / 2.0;
    const double upper = std::min(MaxFrequency, nyquist);
    if (upper <= MinFrequency || frequency > upper)
        return -1;

    for (int band = 0; band < BandCount; ++band) {
        if (frequency >= bandEdge(band, nyquist) && frequency < bandEdge(band + 1, nyquist))
            return band;
    }
    return frequency == upper ? BandCount - 1 : -1;
}

QVector<float> AudioSpectrumAnalyzer::analyze(const QVector<float> &samples, int sampleRate)
{
    if (samples.size() < FftSize || sampleRate <= 0)
        return zeroBands();

    QVector<std::complex<double>> values(FftSize);
    for (int i = 0; i < FftSize; ++i) {
        const double hann = 0.5 * (1.0 - std::cos(2.0 * Pi * i / (FftSize - 1)));
        const double sample = std::isfinite(samples[i]) ? samples[i] : 0.0;
        values[i] = std::complex<double>(sample * hann, 0.0);
    }

    for (int i = 1, j = 0; i < FftSize; ++i) {
        int bit = FftSize >> 1;
        for (; j & bit; bit >>= 1)
            j ^= bit;
        j ^= bit;
        if (i < j)
            std::swap(values[i], values[j]);
    }

    for (int length = 2; length <= FftSize; length <<= 1) {
        const double angle = -2.0 * Pi / length;
        const std::complex<double> step(std::cos(angle), std::sin(angle));
        for (int start = 0; start < FftSize; start += length) {
            std::complex<double> factor(1.0, 0.0);
            const int half = length >> 1;
            for (int j = 0; j < half; ++j) {
                const auto even = values[start + j];
                const auto odd = values[start + j + half] * factor;
                values[start + j] = even + odd;
                values[start + j + half] = even - odd;
                factor *= step;
            }
        }
    }

    QVector<double> magnitudes(BandCount, 0.0);
    const double nyquist = sampleRate / 2.0;
    for (int bin = 1; bin < FftSize / 2; ++bin) {
        const double frequency = static_cast<double>(bin) * sampleRate / FftSize;
        const int band = bandForFrequency(frequency, sampleRate);
        if (band < 0)
            continue;
        const double magnitude = std::abs(values[bin]) / (FftSize / 2.0);
        magnitudes[band] = std::max(magnitudes[band], magnitude);
    }

    const double peak = *std::max_element(magnitudes.cbegin(), magnitudes.cend());
    if (!std::isfinite(peak) || peak <= std::numeric_limits<double>::epsilon())
        return zeroBands();

    QVector<float> result(BandCount);
    for (int i = 0; i < BandCount; ++i) {
        const double normalized = magnitudes[i] / peak;
        result[i] = static_cast<float>(std::clamp(normalized, 0.0, 1.0));
    }
    return result;
}
