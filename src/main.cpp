#include "audio/AudioEngine.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QGuiApplication::setApplicationName(QStringLiteral("Kaleido Player"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.1.0"));
    QGuiApplication::setOrganizationName(QStringLiteral("SM-Projetos"));

    AudioEngine audioEngine;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("AudioEngine"), &audioEngine);
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return 1;

    return app.exec();
}
