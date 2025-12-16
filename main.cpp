#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "appmodel.h"
#include "appiconprovider.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    AppModel appModel;

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.rootContext()->setContextProperty("AppModel", &appModel);
    engine.addImageProvider("appicon", new AppIconProvider(&appModel));
    engine.loadFromModule("FoxlinShell", "Main");

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
