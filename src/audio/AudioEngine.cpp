#include "AudioEngine.h"

#include <QAudioFormat>
#include <QMediaMetaData>
#include <QDebug>
#include <QFileInfo>
#include <QFile>
#include <QImage>
#include <QBuffer>
#include <QByteArray>
#include <QRegularExpression>
#include <QVariant>
#include <taglib/fileref.h>
#include <taglib/tpropertymap.h>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

namespace {
QString tagString(const TagLib::String &value)
{
    const auto bytes = value.to8Bit(true);
    return QString::fromUtf8(bytes.data(), static_cast<int>(bytes.size()));
}

QString embeddedLyrics(const QString &path)
{
    TagLib::FileRef file(path.toUtf8().constData());
    if (file.isNull() || !file.file())
        return {};

    const TagLib::PropertyMap properties = file.file()->properties();
    for (const char *key : {"SYNCEDLYRICS", "LYRICS", "UNSYNCEDLYRICS"}) {
        const auto values = properties[TagLib::String(key, TagLib::String::Latin1)];
        if (!values.isEmpty()) {
            const QString text = tagString(values.front()).trimmed();
            if (!text.isEmpty())
                return text;
        }
    }
    return {};
}
}

AudioEngine::AudioEngine(QObject *parent)
    : QObject(parent)
    , m_player(this)
    , m_audioOutput(this)
    , m_bufferOutput(this)
{
    m_waveformUpdateClock.start();
    m_spectrumUpdateClock.start();
    m_waveformSamples.reserve(4096);
    m_sampleWindow.reserve(AudioSpectrumAnalyzer::FftSize * 2);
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
    connect(&m_player, &QMediaPlayer::positionChanged, this, &AudioEngine::updateCurrentLyric);
    connect(&m_player, &QMediaPlayer::metaDataChanged, this, &AudioEngine::refreshEmbeddedCover);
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

bool AudioEngine::playing() const { return m_player.playbackState() == QMediaPlayer::PlayingState; }
qint64 AudioEngine::duration() const { return m_player.duration(); }
qint64 AudioEngine::position() const { return m_player.position(); }
QVariantList AudioEngine::waveform() const
{
    QVariantList values;
    constexpr int points = 160;
    if (m_waveformSamples.isEmpty()) return values;
    values.reserve(points);
    for (int i = 0; i < points; ++i) {
        const int index = static_cast<int>((static_cast<qint64>(i) * (m_waveformSamples.size() - 1)) / (points - 1));
        values.append(m_waveformSamples[index]);
    }
    return values;
}

QVariantList AudioEngine::spectrum() const
{
    QVariantList values;
    values.reserve(m_spectrum.size());
    for (float value : m_spectrum) values.append(value);
    return values;
}
QString AudioEngine::coverData() const { return m_coverData; }
QVariantList AudioEngine::lyricLines() const { return m_lyricLines; }
int AudioEngine::currentLyricIndex() const { return m_currentLyricIndex; }

qint64 AudioEngine::clampPosition(qint64 current, qint64 delta, qint64 duration)
{
    const qint64 upper = std::max(qint64(0), duration);
    current = std::clamp(current, qint64(0), upper);
    if (delta >= 0) {
        if (delta >= upper - current) return upper;
        return current + delta;
    }
    if (delta <= -current) return 0;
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
    m_waveformSamples.clear();
    m_hasPublishedWaveform = true;
    m_hasPublishedSpectrum = true;
    m_waveformUpdateClock.restart();
    m_spectrumUpdateClock.restart();
    emit waveformChanged();
    emit spectrumChanged();
    m_manualCover = false;
    setCoverImage(QImage());
    setLyricsText(embeddedLyrics(fileInfo.absoluteFilePath()));
    m_player.setSource(url);
    m_player.play();
}

void AudioEngine::loadCover(const QUrl &url)
{
    if (!url.isLocalFile()) {
        emit errorOccurred(QStringLiteral("Cover image must be a local file."));
        return;
    }
    QImage image(url.toLocalFile());
    if (image.isNull()) {
        emit errorOccurred(QStringLiteral("Could not read the dropped cover image."));
        return;
    }
    m_manualCover = true;
    setCoverImage(image);
}

void AudioEngine::loadLyrics(const QUrl &url)
{
    if (!url.isLocalFile()) {
        emit errorOccurred(QStringLiteral("Lyrics must be a local file."));
        return;
    }
    QFile file(url.toLocalFile());
    if (!file.open(QIODevice::ReadOnly)) {
        emit errorOccurred(QStringLiteral("Could not open the dropped lyrics file."));
        return;
    }
    setLyricsText(QString::fromUtf8(file.readAll()));
}

void AudioEngine::setCoverImage(const QImage &image)
{
    if (image.isNull()) {
        if (m_coverData.isEmpty()) return;
        m_coverData.clear();
        emit coverChanged();
        return;
    }
    QByteArray bytes;
    QBuffer buffer(&bytes);
    buffer.open(QIODevice::WriteOnly);
    image.save(&buffer, "PNG");
    const QString data = QStringLiteral("data:image/png;base64,") + QString::fromLatin1(bytes.toBase64());
    if (m_coverData == data) return;
    m_coverData = data;
    emit coverChanged();
}

void AudioEngine::refreshEmbeddedCover()
{
    if (m_manualCover)
        return;
    const QVariant cover = m_player.metaData().value(QMediaMetaData::CoverArtImage);
    if (cover.canConvert<QImage>()) {
        const QImage image = cover.value<QImage>();
        if (!image.isNull()) setCoverImage(image);
    }
}

void AudioEngine::setLyricsText(const QString &text)
{
    m_lyricLines.clear();
    m_lyricTimestamps.clear();
    m_currentLyricIndex = -1;

    const QRegularExpression timestampPattern(R"((\[)(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\])");
    const QStringList rawLines = text.split(QRegularExpression(QStringLiteral("\\r?\\n")));
    for (const QString &rawLine : rawLines) {
        QString lineText = rawLine;
        QVector<qint64> times;
        auto match = timestampPattern.globalMatch(rawLine);
        while (match.hasNext()) {
            const auto m = match.next();
            const int minutes = m.captured(2).toInt();
            const int seconds = m.captured(3).toInt();
            QString fraction = m.captured(4);
            if (fraction.size() == 1) fraction += "00";
            else if (fraction.size() == 2) fraction += "0";
            const int millis = fraction.isEmpty() ? 0 : fraction.toInt();
            times.append((minutes * 60LL + seconds) * 1000 + millis);
        }
        if (!times.isEmpty()) {
            lineText = lineText.replace(timestampPattern, QString()).trimmed();
            for (qint64 time : times) {
                m_lyricLines.append(QVariantMap{{"text", lineText}, {"time", time}});
                m_lyricTimestamps.append(time);
            }
        } else if (!rawLine.trimmed().isEmpty()) {
            m_lyricLines.append(QVariantMap{{"text", rawLine.trimmed()}, {"time", -1}});
            m_lyricTimestamps.append(-1);
        }
    }
    emit lyricsChanged();
    emit currentLyricChanged();
}

void AudioEngine::updateCurrentLyric()
{
    int index = -1;
    const qint64 pos = m_player.position();
    for (int i = 0; i < m_lyricTimestamps.size(); ++i) {
        if (m_lyricTimestamps[i] >= 0 && m_lyricTimestamps[i] <= pos)
            index = i;
        else if (m_lyricTimestamps[i] > pos)
            break;
    }
    if (index != m_currentLyricIndex) {
        m_currentLyricIndex = index;
        emit currentLyricChanged();
    }
}

void AudioEngine::togglePlayback()
{
    if (m_player.source().isEmpty()) return;
    if (playing()) m_player.pause();
    else m_player.play();
}

void AudioEngine::seekBy(qint64 milliseconds)
{
    if (m_player.source().isEmpty()) return;
    if (duration() <= 0) {
        if ((milliseconds > 0 && m_pendingSeek > std::numeric_limits<qint64>::max() - milliseconds)
            || (milliseconds < 0 && m_pendingSeek < std::numeric_limits<qint64>::min() - milliseconds)) {
            m_pendingSeek = milliseconds > 0 ? std::numeric_limits<qint64>::max()
                                             : std::numeric_limits<qint64>::min();
        } else m_pendingSeek += milliseconds;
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
            case QAudioFormat::Float: { float value = 0.0f; std::memcpy(&value, raw + offset, sizeof(value)); sample = value; break; }
            case QAudioFormat::Int16: { qint16 value = 0; std::memcpy(&value, raw + offset, sizeof(value)); sample = value / 32768.0; break; }
            case QAudioFormat::Int32: { qint32 value = 0; std::memcpy(&value, raw + offset, sizeof(value)); sample = value / 2147483648.0; break; }
            case QAudioFormat::UInt8: sample = (static_cast<unsigned char>(raw[offset]) - 128) / 128.0; break;
            default: emit errorOccurred(QStringLiteral("Unsupported audio sample format.")); return;
            }
            sum += std::isfinite(sample) ? sample : 0.0;
        }
        mono.append(static_cast<float>(sum / channels));
    }
    m_waveformSamples += mono;
    if (m_waveformSamples.size() > 4096)
        m_waveformSamples.remove(0, m_waveformSamples.size() - 4096);
    if (!m_hasPublishedWaveform || m_waveformUpdateClock.elapsed() >= 33) {
        m_hasPublishedWaveform = true;
        m_waveformUpdateClock.restart();
        emit waveformChanged();
    }
    m_sampleWindow += mono;
    bool spectrumUpdated = false;
    while (m_sampleWindow.size() >= AudioSpectrumAnalyzer::FftSize) {
        const QVector<float> window = m_sampleWindow.mid(0, AudioSpectrumAnalyzer::FftSize);
        const auto fresh = AudioSpectrumAnalyzer::analyze(window, format.sampleRate());
        for (int i = 0; i < m_spectrum.size(); ++i)
            m_spectrum[i] = 0.72f * m_spectrum[i] + 0.28f * fresh[i];
        m_sampleWindow.remove(0, AudioSpectrumAnalyzer::FftSize / 4);
        spectrumUpdated = true;
    }
    if (spectrumUpdated && (!m_hasPublishedSpectrum || m_spectrumUpdateClock.elapsed() >= 33)) {
        m_hasPublishedSpectrum = true;
        m_spectrumUpdateClock.restart();
        emit spectrumChanged();
    }
}
