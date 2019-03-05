#include <QGuiApplication>
#include <QQmlEngine>
#include <QQuickView>

int main(int argc, char *argv[])
{

    QGuiApplication app(argc, argv);

    QQuickView *view = new QQuickView;
    view->setSource(QUrl(QStringLiteral("qrc:/main.qml")));
    QQmlEngine *engine = view->engine();
    QObject::connect(engine, &QQmlEngine::quit, &app, &QCoreApplication::quit);

    view->show();

    return app.exec();
}
