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

static QString argValue(const QStringList &args, const QString &flag) {
    const int idx = args.indexOf(flag);
    if (idx >= 0 && idx + 1 < args.size())
        return args.at(idx + 1);
    return {};
}

static int findPageIndex(QQuickWindow *window, const QString &pageArg) {
    bool ok = false;
    const int asInt = pageArg.toInt(&ok);
    const QVariantList pages = window->property("pages").toList();
    if (ok && asInt >= 0 && asInt < pages.size())
        return asInt;
    for (int i = 0; i < pages.size(); ++i) {
        const QVariantMap m = pages.at(i).toMap();
        if (m.value(QStringLiteral("id")).toString().compare(pageArg, Qt::CaseInsensitive) == 0
            || m.value(QStringLiteral("title")).toString().compare(pageArg, Qt::CaseInsensitive) == 0) {
            return i;
        }
    }
    return -1;
}

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.load(QUrl(QStringLiteral("qrc:/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    auto *theme = engine.singletonInstance<QObject *>("Hasu.Motion", "Theme");
    if (!window || !theme)
        return 1;

    const QStringList args = app.arguments();

    // Optional CLI overrides (validated safely; invalid values keep defaults).
    const QString themeArg = argValue(args, QStringLiteral("--theme"));
    if (themeArg == QLatin1String("light"))
        theme->setProperty("dark", false);
    else if (themeArg == QLatin1String("dark"))
        theme->setProperty("dark", true);

    const QString profileArg = argValue(args, QStringLiteral("--profile"));
    if (!profileArg.isEmpty())
        theme->setProperty("profile", profileArg);

    const QString densityArg = argValue(args, QStringLiteral("--density"));
    if (!densityArg.isEmpty())
        theme->setProperty("density", densityArg);

    if (args.contains(QStringLiteral("--reduced-motion")))
        theme->setProperty("reducedMotion", true);

    const QString pageArg = argValue(args, QStringLiteral("--page"));
    if (!pageArg.isEmpty()) {
        const int idx = findPageIndex(window, pageArg);
        if (idx >= 0)
            window->setProperty("currentPage", idx);
    }

    const int customW = argValue(args, QStringLiteral("--width")).toInt();
    const int customH = argValue(args, QStringLiteral("--height")).toInt();
    if (customW >= 320 && customH >= 240) {
        window->setMinimumSize(QSize(qMin(customW, 760), qMin(customH, 540)));
        window->resize(customW, customH);
    }

    if (args.contains(QStringLiteral("--stress"))) {
        // Rapidly cycle pages during interactive smoke checking.
        auto pageIndex = std::make_shared<int>(0);
        const int pageCount = window->property("pages").toList().size();
        auto *timer = new QTimer(&app);
        QObject::connect(timer, &QTimer::timeout, &app, [window, pageIndex, pageCount]() {
            *pageIndex = (*pageIndex + 1) % qMax(1, pageCount);
            window->setProperty("currentPage", *pageIndex);
        });
        timer->start(250);
    }

    if (args.contains(QStringLiteral("--smoke"))) {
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
        QTimer::singleShot(20000, &app, [&] { app.exit(2); });
    } else if (args.contains(QStringLiteral("--capture-dir"))) {
        const QString outDir = argValue(args, QStringLiteral("--capture-dir"));
        if (outDir.isEmpty())
            return 2;
        QDir().mkpath(outDir);

        struct Shot {
            const char *name;
            const char *pageId;
            int w;
            int h;
            bool dark;
            const char *profile;
            const char *density;
            bool reduced;
        };
        const QList<Shot> shots = {
            {"overview_1440x900_dark.png", "overview", 1440, 900, true, "aurora", "comfortable", true},
            {"foundations_1920x1080_aurora_dark.png", "foundations", 1920, 1080, true, "aurora", "comfortable", false},
            {"foundations_1366x768_studio_light.png", "foundations", 1366, 768, false, "studio", "compact", true},
            {"foundations_1024x768_hc_dark.png", "foundations", 1024, 768, true, "highContrast", "spacious", true},
            {"controls_1920x1080_dark.png", "controls", 1920, 1080, true, "aurora", "comfortable", false},
            {"studio_1366x768_dark.png", "studio", 1366, 768, true, "studio", "compact", false},
            {"studio_1024x768_light.png", "studio", 1024, 768, false, "studio", "comfortable", true},
            {"studio_560x760_narrow.png", "studio", 560, 760, true, "aurora", "compact", true},
            {"insights_1920x1080_dark.png", "insights", 1920, 1080, true, "aurora", "comfortable", false},
            {"insights_1024x768_light.png", "insights", 1024, 768, false, "aurora", "comfortable", true},
            {"workflow_1024x768_dark.png", "workflow", 1024, 768, true, "aurora", "comfortable", false},
            {"operations_1440x900_dark.png", "operations", 1440, 900, true, "aurora", "comfortable", true},
            {"operations_1024x768_studio_light.png", "operations", 1024, 768, false, "studio", "comfortable", true},
            {"operations_560x760_narrow.png", "operations", 560, 760, true, "highContrast", "compact", true},
            {"workspace_1440x900_dark.png", "workspace", 1440, 900, true, "aurora", "comfortable", true},
            {"navigation_1440x900_dark.png", "navigation", 1440, 900, true, "aurora", "comfortable", true},
            {"springs_1440x900_dark.png", "springs", 1440, 900, true, "aurora", "comfortable", true},
            {"feedback_1440x900_dark.png", "feedback", 1440, 900, true, "aurora", "comfortable", true},
            {"morph_1440x900_dark.png", "morph", 1440, 900, true, "aurora", "comfortable", true},
            {"choreography_1920x1080_dark.png", "choreography", 1920, 1080, true, "aurora", "comfortable", false},
            {"typography_1440x900_dark.png", "typography", 1440, 900, true, "aurora", "comfortable", true},
            {"shaders_1920x1080_dark.png", "shaders", 1920, 1080, true, "aurora", "comfortable", false},
            {"gestures_1440x900_dark.png", "gestures", 1440, 900, true, "aurora", "comfortable", true},
            {"layouts_1440x900_dark.png", "layouts", 1440, 900, true, "aurora", "comfortable", true},
        };

        auto step = std::make_shared<int>(0);
        auto runShot = std::make_shared<std::function<void()>>();
        *runShot = [window, theme, outDir, shots, step, runShot, &app]() {
            if (*step >= shots.size()) {
                app.quit();
                return;
            }
            const Shot &s = shots.at(*step);
            theme->setProperty("profile", QString::fromLatin1(s.profile));
            theme->setProperty("density", QString::fromLatin1(s.density));
            theme->setProperty("reducedMotion", s.reduced);
            theme->setProperty("dark", s.dark);
            const int idx = findPageIndex(window, QString::fromLatin1(s.pageId));
            if (idx >= 0)
                window->setProperty("currentPage", idx);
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
        QTimer::singleShot(60000, &app, [&] { app.exit(3); });
    }
    return app.exec();
}
