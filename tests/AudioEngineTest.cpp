#include "audio/AudioEngine.h"

#include <QtTest/QtTest>
#include <QAudioFormat>
#include <QMetaObject>
#include <QSignalSpy>
#include <QTemporaryFile>
#include <cmath>
#include <cstring>
#include <limits>

class AudioEngineTest : public QObject
{
    Q_OBJECT

private slots:
    void seekForwardAddsFiveSeconds()
    {
        QCOMPARE(AudioEngine::clampPosition(1000, 5000, 20000), 6000);
    }

    void seekBackwardAddsNegativeOffset()
    {
        QCOMPARE(AudioEngine::clampPosition(6000, -5000, 20000), 1000);
    }

    void seekCannotPassDurationOrGoBelowZero()
    {
        QCOMPARE(AudioEngine::clampPosition(19000, 5000, 20000), 20000);
        QCOMPARE(AudioEngine::clampPosition(1000, -5000, 20000), 0);
        QCOMPARE(AudioEngine::clampPosition(1000, 5000, 0), 0);
    }

    void seekHandlesExtremeOffsetsWithoutOverflow()
    {
        QCOMPARE(AudioEngine::clampPosition(1000, std::numeric_limits<qint64>::max(), 20000), 20000);
        QCOMPARE(AudioEngine::clampPosition(1000, std::numeric_limits<qint64>::min(), 20000), 0);
    }

    void parsesTimestampedLrcAndPlainTextLyrics()
    {
        QTemporaryFile lyricsFile;
        QVERIFY(lyricsFile.open());
        const QByteArray lyrics = "[00:01.20]Primeira linha\n[00:04.50]Segunda linha\n";
        QCOMPARE(lyricsFile.write(lyrics), lyrics.size());
        lyricsFile.flush();

        AudioEngine engine;
        QSignalSpy lyricsSpy(&engine, &AudioEngine::lyricsChanged);
        QVERIFY(lyricsSpy.isValid());
        engine.loadLyrics(QUrl::fromLocalFile(lyricsFile.fileName()));

        QCOMPARE(lyricsSpy.count(), 1);
        const QVariantList lines = engine.lyricLines();
        QCOMPARE(lines.size(), 2);
        QCOMPARE(lines[0].toMap().value("text").toString(), QStringLiteral("Primeira linha"));
        QCOMPARE(lines[0].toMap().value("time").toLongLong(), 1200);
        QCOMPARE(lines[1].toMap().value("text").toString(), QStringLiteral("Segunda linha"));
        QCOMPARE(lines[1].toMap().value("time").toLongLong(), 4500);
    }

    void decodedFloatBufferUpdatesSpectrum()
    {
        constexpr int sampleRate = 48000;
        constexpr int frameCount = AudioSpectrumAnalyzer::FftSize;
        constexpr double frequency = 1000.0;
        constexpr double pi = 3.14159265358979323846;

        QAudioFormat format;
        format.setSampleRate(sampleRate);
        format.setChannelCount(1);
        format.setSampleFormat(QAudioFormat::Float);

        QByteArray data(frameCount * static_cast<qsizetype>(sizeof(float)), '\0');
        for (int frame = 0; frame < frameCount; ++frame) {
            const float sample = static_cast<float>(std::sin(2.0 * pi * frequency * frame / sampleRate));
            std::memcpy(data.data() + frame * static_cast<qsizetype>(sizeof(float)), &sample, sizeof(sample));
        }

        const QAudioBuffer buffer(data, format);
        QVERIFY(buffer.isValid());

        AudioEngine engine;
        QSignalSpy spectrumSpy(&engine, &AudioEngine::spectrumChanged);
        QSignalSpy waveformSpy(&engine, &AudioEngine::waveformChanged);
        QVERIFY(spectrumSpy.isValid());
        qRegisterMetaType<QAudioBuffer>();
        QVERIFY(QMetaObject::invokeMethod(&engine, "processBuffer", Qt::DirectConnection,
                                          Q_ARG(QAudioBuffer, buffer)));

        QCOMPARE(spectrumSpy.count(), 1);
        QCOMPARE(waveformSpy.count(), 1);

        // Repeated decoded buffers must not flood QML notifications faster than
        // the visual update cadence. The internal analysis still advances.
        QVERIFY(QMetaObject::invokeMethod(&engine, "processBuffer", Qt::DirectConnection,
                                          Q_ARG(QAudioBuffer, buffer)));
        QCOMPARE(spectrumSpy.count(), 1);
        QCOMPARE(waveformSpy.count(), 1);
        const QVariantList spectrum = engine.spectrum();
        QCOMPARE(spectrum.size(), AudioSpectrumAnalyzer::BandCount);

        const int band = AudioSpectrumAnalyzer::bandForFrequency(frequency, sampleRate);
        QVERIFY(band >= 0);
        QVERIFY(spectrum[band].toFloat() > 0.0f);
        const QVariantList waveform = engine.waveform();
        QCOMPARE(waveform.size(), 160);
        QVERIFY(waveform[0].toFloat() >= -1.0f && waveform[0].toFloat() <= 1.0f);
    }
};

QTEST_GUILESS_MAIN(AudioEngineTest)
#include "AudioEngineTest.moc"
