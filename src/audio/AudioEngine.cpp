#include "AudioEngine.h"

#include <QAudioFormat>
#include <QDebug>
#include <QFileInfo>
#include <QVariant>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

AudioEngine::AudioEngine(QObject *parent)
    : QObject(parent)
    , m_player(this)
    , m_audioOutput(this)
    , m_bufferOutput(this)
{
    m_player.setAudioOutput(&m_audioOutput);
    m_player.setAudioBufferOutput(&m_bufferOutput);

    connect(&m_player, &QMediaPlayer::playbackStateChanged, this,
            [this](QMediaPlayer::PlaybackState state) {
                emit playingChanged();
                if (state == QMediaPlayer::StoppedState) {
                    m_sampleWindow.clear();
                    if (std::any_of(m_spectrum.cbegin(), m_spectrum.cend(),
                                    [](float value) { return value != 0.0f; })) {
                        m_spectrum.fill(0.0f);
                        emit spectrumChanged();
                    }
                }
            });
    connect(&m_player, &QMediaPlayer::durationChanged, this, [this](qint64 newDuration) {
        emit durationChanged();
        if (newDuration > 0 && m_pendingSeek != 0) {
            const qint64 pending = m_pendingSeek;
            m_pendingSeek = 0;
            m_player.setPosition(clampPosition(m_player.position(), pending, newDuration));
        }
    });
    connect(&m_player, &QMediaPlayer::positionChanged, this, &AudioEngine::positionChanged);
    connect(&m_player, &QMediaPlayer::errorOccurred, this,
            [this](QMediaPlayer::Error, const QString &message) {
                emit errorOccurred(message);
            });
    connect(this, &AudioEngine::errorOccurred, this, [](const QString &message) {
        qWarning().noquote() << "Kaleido:" << message;
    });
    connect(&m_bufferOutput, &QAudioBufferOutput::audioBufferReceived,
            this, &AudioEngine::processBuffer);
}

bool AudioEngine::playing() const
{
    return m_player.playbackState() == QMediaPlayer::PlayingState;
}

qint64 AudioEngine::duration() const
{
    return m_player.duration();
}

qint64 AudioEngine::position() const
{
    return m_player.position();
}

QVariantList AudioEngine::spectrum() const
{
    QVariantList values;
    values.reserve(m_spectrum.size());
    for (float value : m_spectrum)
        values.append(value);
    return values;
}

qint64 AudioEngine::clampPosition(qint64 current, qint64 delta, qint64 duration)
{
    const qint64 upper = std::max(qint64(0), duration);
    current = std::clamp(current, qint64(0), upper);
    if (delta >= 0) {
        if (delta >= upper - current)
            return upper;
        return current + delta;
    }
    if (delta <= -current)
        return 0;
    return current + delta;
}

void AudioEngine::load(const QUrl &url)
{
    const QFileInfo fileInfo(url.toLocalFile());
    if (!url.isLocalFile() || !fileInfo.exists() || !fileInfo.isFile() || !fileInfo.isReadable()) {
        emit errorOccurred(QStringLiteral("Audio source must be an existing, readable local file."));
        return;
    }

    m_player.stop();
    m_pendingSeek = 0;
    m_spectrum.fill(0.0f);
    m_sampleWindow.clear();
    emit spectrumChanged();
    m_player.setSource(url);
    m_player.play();
}

void AudioEngine::togglePlayback()
{
    if (m_player.source().isEmpty())
        return;
    if (playing())
        m_player.pause();
    else
        m_player.play();
}

void AudioEngine::seekBy(qint64 milliseconds)
{
    if (m_player.source().isEmpty())
        return;

    if (duration() <= 0) {
        if ((milliseconds > 0 && m_pendingSeek > std::numeric_limits<qint64>::max() - milliseconds)
            || (milliseconds < 0 && m_pendingSeek < std::numeric_limits<qint64>::min() - milliseconds)) {
            m_pendingSeek = milliseconds > 0 ? std::numeric_limits<qint64>::max()
                                             : std::numeric_limits<qint64>::min();
        } else {
            m_pendingSeek += milliseconds;
        }
        return;
    }
    m_player.setPosition(clampPosition(position(), milliseconds, duration()));
}

void AudioEngine::processBuffer(const QAudioBuffer &buffer)
{
    const QAudioFormat format = buffer.format();
    const int channels = format.channelCount();
    const int bytesPerSample = format.bytesPerSample();
    const int bytesPerFrame = format.bytesPerFrame();

    if (buffer.frameCount() <= 0 || channels <= 0 || format.sampleRate() <= 0
        || bytesPerSample <= 0 || bytesPerFrame != channels * bytesPerSample
        || static_cast<qint64>(buffer.frameCount()) * bytesPerFrame > buffer.byteCount()) {
        emit errorOccurred(QStringLiteral("Received an invalid or unsupported audio buffer format."));
        return;
    }

    const char *raw = buffer.constData<char>();
    if (!raw) {
        emit errorOccurred(QStringLiteral("Received an empty audio buffer."));
        return;
    }

    QVector<float> mono;
    mono.reserve(buffer.frameCount());

    for (int frame = 0; frame < buffer.frameCount(); ++frame) {
        double sum = 0.0;
        for (int channel = 0; channel < channels; ++channel) {
            const int offset = frame * bytesPerFrame + channel * bytesPerSample;
            double sample = 0.0;
            switch (format.sampleFormat()) {
            case QAudioFormat::Float: {
                float value = 0.0f;
                std::memcpy(&value, raw + offset, sizeof(value));
                sample = value;
                break;
            }
            case QAudioFormat::Int16: {
                qint16 value = 0;
                std::memcpy(&value, raw + offset, sizeof(value));
                sample = value / 32768.0;
                break;
            }
            case QAudioFormat::Int32: {
                qint32 value = 0;
                std::memcpy(&value, raw + offset, sizeof(value));
                sample = value / 2147483648.0;
                break;
            }
            case QAudioFormat::UInt8:
                sample = (static_cast<unsigned char>(raw[offset]) - 128) / 128.0;
                break;
            default:
                emit errorOccurred(QStringLiteral("Unsupported audio sample format."));
                return;
            }
            sum += std::isfinite(sample) ? sample : 0.0;
        }
        mono.append(static_cast<float>(sum / channels));
    }

    m_sampleWindow += mono;
    bool spectrumUpdated = false;

    // Process every complete FFT window and retain a 75% overlap. This keeps
    // memory bounded even when the backend delivers unusually large buffers.
    while (m_sampleWindow.size() >= AudioSpectrumAnalyzer::FftSize) {
        const QVector<float> window = m_sampleWindow.mid(0, AudioSpectrumAnalyzer::FftSize);
        const auto fresh = AudioSpectrumAnalyzer::analyze(window, format.sampleRate());
        for (int i = 0; i < m_spectrum.size(); ++i)
            m_spectrum[i] = 0.72f * m_spectrum[i] + 0.28f * fresh[i];
        m_sampleWindow.remove(0, AudioSpectrumAnalyzer::FftSize / 4);
        spectrumUpdated = true;
    }

    if (spectrumUpdated)
        emit spectrumChanged();
}
