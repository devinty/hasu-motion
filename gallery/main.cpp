#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlextensionplugin.h>
#include <memory>

Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    if (app.arguments().contains(QStringLiteral("--smoke"))) {
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        if (!window)
            return 1;
        const int pageCount = window->property("pages").toList().size();
        auto pageIndex = std::make_shared<int>(0);
        QObject::connect(window, &QQuickWindow::frameSwapped, &app, [window, pageIndex, pageCount, &app]() {
            if (*pageIndex + 1 < pageCount) {
                ++(*pageIndex);
                window->setProperty("currentPage", *pageIndex);
            } else {
                app.quit();
            }
        }, Qt::QueuedConnection);
        QTimer::singleShot(15000, &app, [&] { app.exit(2); });
    }
    return app.exec();
}
