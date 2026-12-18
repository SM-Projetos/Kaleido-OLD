#include "audio/AudioEngine.h"

#include <QtTest/QtTest>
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
};

QTEST_GUILESS_MAIN(AudioEngineTest)
#include "AudioEngineTest.moc"
