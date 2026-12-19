#pragma once

#include "AudioSpectrumAnalyzer.h"

#include <QObject>
#include <QMediaPlayer>
#include <QAudioBuffer>
#include <QAudioOutput>
#include <QAudioBufferOutput>
#include <QUrl>
#include <QVariant>
#include <QVector>
#include <QString>
#include <QImage>
#include <QElapsedTimer>

class AudioEngine : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(QVariantList spectrum READ spectrum NOTIFY spectrumChanged)
    Q_PROPERTY(QVariantList waveform READ waveform NOTIFY waveformChanged)
    Q_PROPERTY(QString coverData READ coverData NOTIFY coverChanged)
    Q_PROPERTY(QVariantList lyricLines READ lyricLines NOTIFY lyricsChanged)
    Q_PROPERTY(int currentLyricIndex READ currentLyricIndex NOTIFY currentLyricChanged)

public:
    explicit AudioEngine(QObject *parent = nullptr);

    bool playing() const;
    qint64 duration() const;
    qint64 position() const;
    QVariantList spectrum() const;
    QVariantList waveform() const;
    QString coverData() const;
    QVariantList lyricLines() const;
    int currentLyricIndex() const;

    static qint64 clampPosition(qint64 current, qint64 delta, qint64 duration);

public slots:
    void load(const QUrl &url);
    void loadCover(const QUrl &url);
    void loadLyrics(const QUrl &url);
    void togglePlayback();
    void seekBy(qint64 milliseconds);

signals:
    void playingChanged();
    void durationChanged();
    void positionChanged();
    void spectrumChanged();
    void waveformChanged();
    void coverChanged();
    void lyricsChanged();
    void currentLyricChanged();
    void errorOccurred(const QString &message);

private slots:
    void processBuffer(const QAudioBuffer &buffer);
    void refreshEmbeddedCover();
    void updateCurrentLyric();

private:
    void setCoverImage(const QImage &image);
    void setLyricsText(const QString &text);

    QMediaPlayer m_player;
    QAudioOutput m_audioOutput;
    QAudioBufferOutput m_bufferOutput;
    QVector<float> m_spectrum = QVector<float>(AudioSpectrumAnalyzer::BandCount, 0.0f);
    QVector<float> m_sampleWindow;
    QVector<float> m_waveformSamples;
    qint64 m_pendingSeek = 0;
    QString m_coverData;
    bool m_manualCover = false;
    QVariantList m_lyricLines;
    QVector<qint64> m_lyricTimestamps;
    int m_currentLyricIndex = -1;
    QElapsedTimer m_waveformUpdateClock;
    QElapsedTimer m_spectrumUpdateClock;
    bool m_hasPublishedWaveform = false;
    bool m_hasPublishedSpectrum = false;
};