#include <QDir>
#include <QGuiApplication>
#include <QImage>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlextensionplugin.h>
#include <functional>
#include <memory>

Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;

    const QStringList args = app.arguments();
    if (args.contains(QStringLiteral("--smoke"))) {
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
    } else if (args.contains(QStringLiteral("--capture-dir"))) {
        const int idx = args.indexOf(QStringLiteral("--capture-dir"));
        if (idx + 1 >= args.size())
            return 2;
        const QString outDir = args.at(idx + 1);
        QDir().mkpath(outDir);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        auto *theme = engine.singletonInstance<QObject *>("Hasu.Motion", "Theme");
        if (!window || !theme)
            return 1;

        struct Shot {
            const char *name;
            int page;
            int w;
            int h;
            bool dark;
            bool reduced;
        };
        const QList<Shot> shots = {
            {"overview_1920x1080_dark.png", 0, 1920, 1080, true, false},
            {"workspace_1024x768_dark.png", 1, 1024, 768, true, false},
            {"workspace_1366x768_light.png", 1, 1366, 768, false, true},
            {"navigation_1366x768_dark.png", 2, 1366, 768, true, false},
            {"springs_1920x1080_dark.png", 3, 1920, 1080, true, false},
            {"feedback_1920x1080_dark.png", 4, 1920, 1080, true, false},
            {"morph_1920x1080_dark.png", 5, 1920, 1080, true, false},
            {"choreography_1920x1080_dark.png", 6, 1920, 1080, true, false},
            {"typography_1920x1080_dark.png", 7, 1920, 1080, true, false},
            {"shaders_1920x1080_dark.png", 8, 1920, 1080, true, false},
            {"shaders_1024x768_light.png", 8, 1024, 768, false, true},
            {"layouts_560x760_narrow.png", 10, 560, 760, true, false},
        };

        auto step = std::make_shared<int>(0);
        auto runShot = std::make_shared<std::function<void()>>();
        *runShot = [window, theme, outDir, shots, step, runShot, &app]() {
            if (*step >= shots.size()) {
                app.quit();
                return;
            }
            const Shot &s = shots.at(*step);
            theme->setProperty("reducedMotion", s.reduced);
            theme->setProperty("dark", s.dark);
            window->setProperty("currentPage", s.page);
            window->setMinimumSize(QSize(qMin(s.w, 760), qMin(s.h, 540)));
            window->resize(s.w, s.h);
            const int settleMs = s.reduced ? 180 : 650;
            QTimer::singleShot(settleMs, window, [window, outDir, s, step, runShot]() {
                const QImage img = window->grabWindow();
                if (!img.isNull())
                    img.save(outDir + QLatin1Char('/') + QString::fromLatin1(s.name));
                ++(*step);
                (*runShot)();
            });
        };
        QTimer::singleShot(200, window, [runShot]() { (*runShot)(); });
        QTimer::singleShot(30000, &app, [&] { app.exit(3); });
    }
    return app.exec();
}
