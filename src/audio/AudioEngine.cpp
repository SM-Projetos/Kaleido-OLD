#include "AudioEngine.h"

#include <QAudioFormat>
#include <QFileInfo>
#include <QVariant>
#include <algorithm>
#include <cmath>

AudioEngine::AudioEngine(QObject *parent)
    : QObject(parent)
    , m_player(this)
    , m_audioOutput(this)
    , m_bufferOutput(this)
{
    m_player.setAudioOutput(&m_audioOutput);
    m_player.setAudioBufferOutput(&m_bufferOutput);

    connect(&m_player, &QMediaPlayer::playbackStateChanged, this, &AudioEngine::playingChanged);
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
    if (!url.isLocalFile() || !QFileInfo::exists(url.toLocalFile())) {
        emit errorOccurred(QStringLiteral("Audio source must be an existing local file."));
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
    if (duration() <= 0) {
        m_pendingSeek += milliseconds;
        return;
    }
    m_player.setPosition(clampPosition(position(), milliseconds, duration()));
}

void AudioEngine::processBuffer(const QAudioBuffer &buffer)
{
    if (buffer.frameCount() <= 0 || buffer.format().channelCount() <= 0) {
        m_spectrum.fill(0.0f);
        emit spectrumChanged();
        return;
    }

    const QAudioFormat format = buffer.format();
    const int channels = format.channelCount();
    QVector<float> mono;
    mono.reserve(buffer.frameCount());
    const char *raw = buffer.constData<char>();

    if (!raw) {
        m_spectrum.fill(0.0f);
        emit spectrumChanged();
        return;
    }

    for (int frame = 0; frame < buffer.frameCount(); ++frame) {
        double sum = 0.0;
        for (int channel = 0; channel < channels; ++channel) {
            const int index = frame * channels + channel;
            double sample = 0.0;
            switch (format.sampleFormat()) {
            case QAudioFormat::Float:
                sample = reinterpret_cast<const float *>(raw)[index];
                break;
            case QAudioFormat::Int16:
                sample = reinterpret_cast<const qint16 *>(raw)[index] / 32768.0;
                break;
            case QAudioFormat::Int32:
                sample = reinterpret_cast<const qint32 *>(raw)[index] / 2147483648.0;
                break;
            case QAudioFormat::UInt8:
                sample = (static_cast<unsigned char>(raw[index]) - 128) / 128.0;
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
    if (m_sampleWindow.size() < AudioSpectrumAnalyzer::FftSize)
        return;

    const QVector<float> window = m_sampleWindow.mid(m_sampleWindow.size() - AudioSpectrumAnalyzer::FftSize);
    const auto fresh = AudioSpectrumAnalyzer::analyze(window, format.sampleRate());
    for (int i = 0; i < m_spectrum.size(); ++i)
        m_spectrum[i] = 0.72f * m_spectrum[i] + 0.28f * fresh[i];
    // Keep a 75% overlap to update the display smoothly without accumulating latency.
    m_sampleWindow = m_sampleWindow.mid(AudioSpectrumAnalyzer::FftSize / 4);
    emit spectrumChanged();
}
