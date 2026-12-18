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

class AudioEngine : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(QVariantList spectrum READ spectrum NOTIFY spectrumChanged)

public:
    explicit AudioEngine(QObject *parent = nullptr);

    bool playing() const;
    qint64 duration() const;
    qint64 position() const;
    QVariantList spectrum() const;

    static qint64 clampPosition(qint64 current, qint64 delta, qint64 duration);

public slots:
    void load(const QUrl &url);
    void togglePlayback();
    void seekBy(qint64 milliseconds);

signals:
    void playingChanged();
    void durationChanged();
    void positionChanged();
    void spectrumChanged();
    void errorOccurred(const QString &message);

private slots:
    void processBuffer(const QAudioBuffer &buffer);

private:
    QMediaPlayer m_player;
    QAudioOutput m_audioOutput;
    QAudioBufferOutput m_bufferOutput;
    QVector<float> m_spectrum = QVector<float>(AudioSpectrumAnalyzer::BandCount, 0.0f);
    QVector<float> m_sampleWindow;
    qint64 m_pendingSeek = 0;
};
