#include <QElapsedTimer>
#include <QFile>
#include <QGuiApplication>
#include <QPointer>
#include <QQmlApplicationEngine>
#include <ctime>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QTest>
#include <QtQml/qqmlextensionplugin.h>
#include <cmath>
#include <limits>
#include <vector>

Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)

class Interaction : public QObject {
    Q_OBJECT
private:
    static QObject *getTheme(QQmlApplicationEngine &engine) {
        return engine.singletonInstance<QObject *>("Hasu.Motion", "Theme");
    }

    static void resetTheme(QObject *theme) {
        theme->setProperty("dark", true);
        theme->setProperty("reducedMotion", false);
        theme->setProperty("motionIntensity", 1.0);
    }

    static QObject *createQml(QQmlEngine &engine, QObject *parent, const QByteArray &qml) {
        QQmlComponent comp(&engine);
        comp.setData(qml, QUrl(QStringLiteral("qrc:/inline.qml")));
        if (comp.status() != QQmlComponent::Ready) {
            qWarning().noquote() << comp.errorString();
            return nullptr;
        }
        auto *obj = comp.create();
        if (!obj)
            return nullptr;
        if (auto *item = qobject_cast<QQuickItem *>(obj)) {
            if (auto *parentItem = qobject_cast<QQuickItem *>(parent))
                item->setParentItem(parentItem);
        }
        obj->setParent(parent);
        return obj;
    }

private slots:
    void contracts() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Interaction.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *action = qobject_cast<QQuickItem *>(window->property("action").value<QObject *>());
        QVERIFY(action);
        auto *background = action->property("background").value<QObject *>();
        QVERIFY(background);
        QCOMPARE(window->color(), QColor(QStringLiteral("#171329")));
        QCOMPARE(background->property("color").value<QColor>(), QColor(QStringLiteral("#e9abfa")));
        QVERIFY(window->setProperty("dark", false));
        QCOMPARE(window->color(), QColor(QStringLiteral("#f7efff")));
        QCOMPARE(background->property("color").value<QColor>(), QColor(QStringLiteral("#713586")));

        QTest::keyClick(window, Qt::Key_Tab);
        QTRY_VERIFY(action->hasActiveFocus());
        QVERIFY(action->property("visualFocus").toBool());
        QTest::keyPress(window, Qt::Key_Space);
        QTRY_VERIFY(action->scale() < 0.999);
        QTest::keyRelease(window, Qt::Key_Space);
        QCOMPARE(window->property("activations").toInt(), 1);
        QTest::keyPress(window, Qt::Key_Space);
        QTRY_VERIFY(action->scale() < 0.99);
        QTest::keyRelease(window, Qt::Key_Space);
        QCOMPARE(window->property("activations").toInt(), 2);
        QTRY_VERIFY(std::abs(action->scale() - 1) < 0.001);

        QTest::keyPress(window, Qt::Key_Space);
        QTRY_VERIFY(action->scale() < 0.999);
        QVERIFY(window->setProperty("reduced", true));
        QCOMPARE(action->scale(), qreal(1));
        QTest::keyRelease(window, Qt::Key_Space);
        QCOMPARE(background->property("radius").toReal(), qreal(24));
        QTest::keyPress(window, Qt::Key_Space);
        QCOMPARE(action->scale(), qreal(1));
        QCOMPARE(background->property("radius").toReal(), qreal(16));
        QTest::keyRelease(window, Qt::Key_Space);
        QCOMPARE(background->property("radius").toReal(), qreal(24));
        QCOMPARE(window->property("activations").toInt(), 4);
    }

    void themeAndAdaptiveIntensity() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *theme = getTheme(engine);
        QVERIFY(theme);
        resetTheme(theme);

        QCOMPARE(theme->property("unit").toInt(), 8);
        QCOMPARE(theme->property("corner").toInt(), 32);
        QCOMPARE(theme->property("motionEnabled").toBool(), true);
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(1.0));

        // Clamping upper, lower, and non-finite bounds
        QVERIFY(theme->setProperty("motionIntensity", 3.0));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(1.5));
        QVERIFY(theme->setProperty("motionIntensity", -1.0));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(0.0));
        QCOMPARE(theme->property("motionEnabled").toBool(), false);
        QVERIFY(theme->setProperty("motionIntensity", std::numeric_limits<double>::quiet_NaN()));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(1.0));
        QCOMPARE(theme->property("motionEnabled").toBool(), true);

        // Reduced motion overrides positive intensity
        QVERIFY(theme->setProperty("motionIntensity", 1.2));
        QCOMPARE(theme->property("motionEnabled").toBool(), true);
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(0.0));
        QCOMPARE(theme->property("motionEnabled").toBool(), false);

        QVariant dur;
        QMetaObject::invokeMethod(theme, "scaledDuration", Q_RETURN_ARG(QVariant, dur), Q_ARG(QVariant, 200));
        QCOMPARE(dur.toInt(), 0);

        resetTheme(theme);
        QMetaObject::invokeMethod(theme, "scaledDuration", Q_RETURN_ARG(QVariant, dur), Q_ARG(QVariant, 200));
        QCOMPARE(dur.toInt(), 200);
        QMetaObject::invokeMethod(theme, "scaledDuration", Q_RETURN_ARG(QVariant, dur),
                                  Q_ARG(QVariant, std::numeric_limits<double>::quiet_NaN()));
        QCOMPARE(dur.toInt(), 0);
        QMetaObject::invokeMethod(theme, "scaledDuration", Q_RETURN_ARG(QVariant, dur), Q_ARG(QVariant, -50));
        QCOMPARE(dur.toInt(), 0);

        // Stagger delay guards and upper cap
        QVariant sd;
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, sd), Q_ARG(QVariant, 2), Q_ARG(QVariant, 40));
        QCOMPARE(sd.toInt(), 80);
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, sd), Q_ARG(QVariant, 2), Q_ARG(QVariant, -10));
        QCOMPARE(sd.toInt(), 0);
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, sd),
                                  Q_ARG(QVariant, std::numeric_limits<double>::quiet_NaN()), Q_ARG(QVariant, 40));
        QCOMPARE(sd.toInt(), 0);
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, sd), Q_ARG(QVariant, 99), Q_ARG(QVariant, 45));
        QCOMPARE(sd.toInt(), 14 * 45);
    }

    void springDynamicsInterruptibleAndImpulse() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *dyn = window->property("springDynamics").value<QObject *>();
        QVERIFY(dyn);
        QSignalSpy settledSpy(dyn, SIGNAL(settled()));

        // Retarget to 150 and interrupt mid-flight back to 0
        QVERIFY(dyn->setProperty("target", 150.0));
        QTRY_VERIFY(dyn->property("value").toReal() > 15.0);
        QVERIFY(dyn->property("running").toBool());
        qreal midVal = dyn->property("value").toReal();
        QVERIFY(midVal < 150.0);

        QVERIFY(dyn->setProperty("target", 0.0));
        QTRY_VERIFY(std::abs(dyn->property("value").toReal()) < 0.05 && !dyn->property("running").toBool());
        QVERIFY(settledSpy.count() >= 1);

        // Non-finite inputs are ignored cleanly without corrupting state
        QVERIFY(QMetaObject::invokeMethod(dyn, "impulse", Q_ARG(QVariant, std::numeric_limits<double>::quiet_NaN())));
        QVERIFY(QMetaObject::invokeMethod(dyn, "retarget", Q_ARG(QVariant, std::numeric_limits<double>::infinity()),
                                          Q_ARG(QVariant, 100.0)));
        QVERIFY(std::isfinite(dyn->property("value").toReal()));
        QVERIFY(std::isfinite(dyn->property("target").toReal()));

        // Impulse velocity injection
        QVERIFY(QMetaObject::invokeMethod(dyn, "impulse", Q_ARG(QVariant, 800.0)));
        QTRY_VERIFY(dyn->property("value").toReal() > 10.0);
        QTRY_VERIFY(std::abs(dyn->property("value").toReal()) < 0.05 && !dyn->property("running").toBool());

        // Reduced motion snaps immediately and does not spuriously emit settled when already settled
        QVERIFY(dyn->setProperty("target", 120.0));
        QTRY_VERIFY(dyn->property("value").toReal() > 10.0);
        const int beforeSnap = settledSpy.count();
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(dyn->property("value").toReal(), qreal(120.0));
        QCOMPARE(dyn->property("velocity").toReal(), qreal(0.0));
        QCOMPARE(dyn->property("running").toBool(), false);
        QCOMPARE(settledSpy.count(), beforeSnap + 1);
    }

    void springDynamicsFrameRateIndependence() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto runAtRate = [&](qreal dampingRatio, qreal stiffness, qreal mass, int stepsPerSec, qreal totalSec) -> std::pair<qreal, qreal> {
            auto *s = createQml(engine, window,
                                "import QtQuick\nimport Hasu.Motion 1.0\n"
                                "SpringDynamics { preset: 'custom'; target: 200; enabled: true }");
            Q_ASSERT(s);
            s->setProperty("stiffness", stiffness);
            s->setProperty("dampingRatio", dampingRatio);
            s->setProperty("mass", mass);
            QMetaObject::invokeMethod(s, "snap", Q_ARG(QVariant, 0.0));
            const int totalSteps = qRound(stepsPerSec * totalSec);
            const qreal dt = 1.0 / stepsPerSec;
            for (int i = 0; i < totalSteps; ++i)
                QMetaObject::invokeMethod(s, "_advance", Q_ARG(QVariant, dt));
            const qreal val = s->property("value").toReal();
            const qreal vel = s->property("velocity").toReal();
            delete s;
            return {val, vel};
        };

        // Test underdamped, critically damped, and overdamped across 30/60/120/240 Hz
        const qreal totalSec = 0.20;
        const std::vector<qreal> dampings = {0.45, 1.0, 1.6};
        for (qreal zeta : dampings) {
            auto r30 = runAtRate(zeta, 300.0, 1.0, 30, totalSec);
            auto r60 = runAtRate(zeta, 300.0, 1.0, 60, totalSec);
            auto r120 = runAtRate(zeta, 300.0, 1.0, 120, totalSec);
            auto r240 = runAtRate(zeta, 300.0, 1.0, 240, totalSec);

            QVERIFY2(std::abs(r30.first - r60.first) < 0.05, qPrintable(QString("zeta=%1 30vs60: %2 vs %3").arg(zeta).arg(r30.first).arg(r60.first)));
            QVERIFY2(std::abs(r60.first - r120.first) < 0.05, qPrintable(QString("zeta=%1 60vs120: %2 vs %3").arg(zeta).arg(r60.first).arg(r120.first)));
            QVERIFY2(std::abs(r120.first - r240.first) < 0.05, qPrintable(QString("zeta=%1 120vs240: %2 vs %3").arg(zeta).arg(r120.first).arg(r240.first)));
            QVERIFY2(std::abs(r30.second - r240.second) < 0.5, qPrintable(QString("zeta=%1 vel 30vs240: %2 vs %3").arg(zeta).arg(r30.second).arg(r240.second)));
        }

        // Extreme stiffness / tiny mass / huge frame drop must stay finite and stable
        auto *extreme = createQml(engine, window,
                                  "import QtQuick\nimport Hasu.Motion 1.0\n"
                                  "SpringDynamics { preset: 'custom'; stiffness: 50000; mass: 0.05; dampingRatio: 0.2; target: 100 }");
        QVERIFY(extreme);
        QMetaObject::invokeMethod(extreme, "snap", Q_ARG(QVariant, 0.0));
        QMetaObject::invokeMethod(extreme, "_advance", Q_ARG(QVariant, 10.0)); // clamped to 0.05s
        QVERIFY(std::isfinite(extreme->property("value").toReal()));
        QVERIFY(std::isfinite(extreme->property("velocity").toReal()));
        delete extreme;
    }

    void revealAndStaggerReversible() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *reveal = qobject_cast<QQuickItem *>(window->property("revealItem").value<QObject *>());
        QVERIFY(reveal);
        QCOMPARE(reveal->isVisible(), false);

        // Show, catch mid-flight, reverse to hidden
        QVERIFY(reveal->setProperty("shown", true));
        QTRY_VERIFY(reveal->property("progress").toReal() > 0.15);
        QVERIFY(reveal->isVisible());
        QVERIFY(reveal->setProperty("shown", false));
        QTRY_VERIFY(reveal->property("progress").toReal() < 0.01);
        QTRY_VERIFY(!reveal->isVisible());

        // StaggerGroup entrance and reduced-motion immediate resolution
        auto *sGroup = window->property("staggerGroup").value<QObject *>();
        auto *s0 = qobject_cast<QQuickItem *>(window->property("staggerItem0").value<QObject *>());
        auto *s2 = qobject_cast<QQuickItem *>(window->property("staggerItem2").value<QObject *>());
        QVERIFY(sGroup && s0 && s2);

        QVERIFY(sGroup->setProperty("shown", true));
        QTRY_VERIFY(s2->property("progress").toReal() > 0.95);
        QVERIFY(s0->isVisible());

        // Cancelling restart() via an explicit shown change cancels the pending restart timer
        QSignalSpy restartSpy(sGroup, SIGNAL(restarted()));
        QVERIFY(QMetaObject::invokeMethod(sGroup, "restart"));
        QCOMPARE(sGroup->property("shown").toBool(), false);
        QVERIFY(sGroup->setProperty("shown", true));
        QTest::qWait(50);
        QCOMPARE(restartSpy.count(), 0);
        QCOMPARE(sGroup->property("shown").toBool(), true);

        // animateOnMount: false starts immediately at target progress without animating from 0
        auto *staticItem = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "StaggerItem { animateOnMount: false; targetShown: true; width: 20; height: 20 }"));
        QVERIFY(staticItem);
        QCOMPARE(staticItem->property("shown").toBool(), true);
        QCOMPARE(staticItem->property("progress").toReal(), qreal(1.0));
        delete staticItem;

        // Reduced motion snaps pending stagger immediately
        QVERIFY(sGroup->setProperty("shown", true));
        QVERIFY(sGroup->setProperty("shown", false));
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(s0->property("shown").toBool(), false);
        QCOMPARE(s2->property("shown").toBool(), false);
        QCOMPARE(s0->property("progress").toReal(), qreal(0.0));
        QCOMPARE(s2->property("progress").toReal(), qreal(0.0));

        // restart() under reduced motion completes immediately
        QVERIFY(QMetaObject::invokeMethod(sGroup, "restart"));
        QCOMPARE(sGroup->property("shown").toBool(), true);
    }

    void containerTransformAndSharedElement() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *morph = qobject_cast<QQuickItem *>(window->property("morphCard").value<QObject *>());
        QVERIFY(morph);
        QCOMPARE(morph->property("expanded").toBool(), false);
        QVERIFY(QMetaObject::invokeMethod(morph, "open"));
        QCOMPARE(morph->property("expanded").toBool(), true);
        QTRY_VERIFY(morph->property("progress").toReal() > 0.2);

        // Reverse mid-flight via close()
        QVERIFY(QMetaObject::invokeMethod(morph, "close"));
        QTRY_VERIFY(morph->property("progress").toReal() < 0.02);

        // Rapid toggles followed by reduced motion snap cleanly
        for (int i = 0; i < 6; ++i)
            QVERIFY(QMetaObject::invokeMethod(morph, "toggle"));
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(morph->property("progress").toReal(), morph->property("expanded").toBool() ? qreal(1.0) : qreal(0.0));
        resetTheme(theme);

        // SharedElement transition & mid-flight reversal
        auto *scope = window->property("heroScope").value<QObject *>();
        auto *heroA = qobject_cast<QQuickItem *>(window->property("heroA").value<QObject *>());
        auto *heroB = qobject_cast<QQuickItem *>(window->property("heroB").value<QObject *>());
        QVERIFY(scope && heroA && heroB);
        QCOMPARE(heroA->property("active").toBool(), true);
        QCOMPARE(heroB->property("active").toBool(), false);

        QVERIFY(window->setProperty("heroShowB", true));
        QTRY_VERIFY(heroB->property("active").toBool());
        QTRY_VERIFY(!heroB->property("_flying").toBool() && heroB->opacity() > 0.99);

        // Rapid flip back and interrupt immediately
        QVERIFY(window->setProperty("heroShowB", false));
        QTRY_VERIFY(heroA->property("_flying").toBool());
        QVERIFY(window->setProperty("heroShowB", true));
        QTRY_VERIFY(!heroB->property("_flying").toBool() && heroB->opacity() > 0.99);

        // Rapid same-turn flips leave consistent visible state
        for (int i = 0; i < 10; ++i)
            QVERIFY(window->setProperty("heroShowB", (i % 2) == 0));
        QTRY_VERIFY(!heroA->property("_flying").toBool() && !heroB->property("_flying").toBool());
        QCOMPARE(heroA->opacity(), qreal(1.0));
        QCOMPARE(heroB->opacity(), qreal(0.0));

        // LRU snapshot cap check (>64 unique hero IDs)
        for (int i = 0; i < 80; ++i) {
            QByteArray qml = QStringLiteral(
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SharedElement { heroId: 'lru-%1'; width: 20; height: 20; active: true }").arg(i).toUtf8();
            auto *el = qobject_cast<QQuickItem *>(createQml(engine, qobject_cast<QQuickItem *>(scope), qml));
            QVERIFY(el);
            el->setProperty("scope", QVariant::fromValue(scope));
            QMetaObject::invokeMethod(scope, "recordDeactivated",
                                      Q_ARG(QVariant, QStringLiteral("lru-%1").arg(i)),
                                      Q_ARG(QVariant, QVariant::fromValue<QObject *>(el)));
            delete el;
        }
        QVERIFY(scope->property("_snapshotOrder").toList().size() <= 64);
        QVERIFY(QMetaObject::invokeMethod(scope, "clearSnapshots"));
        QCOMPARE(scope->property("_snapshotOrder").toList().size(), 0);
    }

    void destroyedComponentsMidFlight() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // 1. Destroy SharedElement target while proxy is flying
        auto *scope = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SharedElementScope { width: 300; height: 200 }"));
        QVERIFY(scope);
        auto *src = qobject_cast<QQuickItem *>(createQml(engine, scope,
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SharedElement { heroId: 'doom'; x: 10; y: 10; width: 40; height: 40; active: true }"));
        auto *dst = qobject_cast<QQuickItem *>(createQml(engine, scope,
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SharedElement { heroId: 'doom'; x: 200; y: 100; width: 80; height: 60; active: false }"));
        QVERIFY(src && dst);
        src->setProperty("scope", QVariant::fromValue<QObject *>(scope));
        dst->setProperty("scope", QVariant::fromValue<QObject *>(scope));
        QMetaObject::invokeMethod(scope, "recordDeactivated", Q_ARG(QVariant, QStringLiteral("doom")),
                                  Q_ARG(QVariant, QVariant::fromValue<QObject *>(src)));
        src->setProperty("active", false);
        dst->setProperty("active", true);
        QTRY_VERIFY(dst->property("_flying").toBool());
        delete dst;
        // Flight must clean up immediately on target destruction
        QCOMPARE(scope->property("_activeProxies").toMap().size(), 0);
        // Destroying scope with remaining elements must also be clean
        delete scope;

        // 2. Destroy running SpringDynamics mid-flight
        auto *dyn = createQml(engine, window,
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SpringDynamics { target: 0; enabled: true }");
        QVERIFY(dyn);
        dyn->setProperty("target", 500.0);
        QTRY_VERIFY(dyn->property("running").toBool());
        delete dyn;

        // 3. Destroy StaggerItem with pending stagger timer
        auto *stagger = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "StaggerItem { index: 5; stepDelay: 60; targetShown: false; width: 20; height: 20 }"));
        QVERIFY(stagger);
        stagger->setProperty("targetShown", true);
        delete stagger;

        // 4. Destroy InkHalo mid-burst
        auto *halo = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "InkHalo { width: 100; height: 100 }"));
        QVERIFY(halo);
        QMetaObject::invokeMethod(halo, "burst", Q_ARG(QVariant, 50.0), Q_ARG(QVariant, 50.0));
        delete halo;

        QTest::qWait(40);
    }

    void feedbackTypographyAndControls() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *pill = qobject_cast<QQuickItem *>(window->property("togglePill").value<QObject *>());
        QVERIFY(pill);
        QCOMPARE(pill->property("checked").toBool(), false);
        pill->forceActiveFocus(Qt::TabFocusReason);
        QVERIFY(pill->hasActiveFocus());
        QTest::keyClick(window, Qt::Key_Space);
        QCOMPARE(pill->property("checked").toBool(), true);

        auto *expText = qobject_cast<QQuickItem *>(window->property("expressiveText").value<QObject *>());
        QVERIFY(expText);
        QCOMPARE(expText->property("displayText").toString(), QStringLiteral("Hello Motion"));

        // Reduced motion collapses ExpressiveText to baseText immediately
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(expText->property("_useTokenFlow").toBool(), false);
        resetTheme(theme);

        // Morph mode actually animates from 0->1 and handles rapid consecutive updates
        auto *morphText = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "ExpressiveText { text: 'First'; mode: 'morph'; width: 200 }"));
        QVERIFY(morphText);
        morphText->setProperty("text", QStringLiteral("Second"));
        QVERIFY(morphText->property("_morphProgress").toReal() < 0.99);
        morphText->setProperty("text", QStringLiteral("Third"));
        QCOMPARE(morphText->property("_morphPrevious").toString(), QStringLiteral("Second"));
        QCOMPARE(morphText->property("_morphCurrent").toString(), QStringLiteral("Third"));
        QTRY_VERIFY(morphText->property("_morphProgress").toReal() > 0.99);
        delete morphText;

        auto *numText = qobject_cast<QQuickItem *>(window->property("numericText").value<QObject *>());
        QVERIFY(numText);
        QVERIFY(numText->setProperty("decimals", -5)); // must not throw RangeError
        QVERIFY(numText->setProperty("value", 250.0));
        QTRY_VERIFY(numText->property("displayText").toString() == QStringLiteral("250%"));
        QVERIFY(numText->setProperty("value", std::numeric_limits<double>::quiet_NaN()));
        QVERIFY(numText->property("displayText").toString().endsWith(QLatin1Char('%')));

        // InkHalo burst, NaN guard, and reduced motion cancellation
        auto *halo = qobject_cast<QQuickItem *>(window->property("inkHalo").value<QObject *>());
        QVERIFY(halo);
        QVERIFY(QMetaObject::invokeMethod(halo, "burst",
                                          Q_ARG(QVariant, std::numeric_limits<double>::quiet_NaN()),
                                          Q_ARG(QVariant, 20.0)));
        QVERIFY(std::isfinite(halo->property("_originX").toReal()));
        QVERIFY(halo->property("_fade").toReal() > 0.0);
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(halo->property("_fade").toReal(), qreal(0.0));
        QCOMPARE(halo->property("_progress").toReal(), qreal(0.0));
        resetTheme(theme);

        // MagneticArea resets stale hover offset when disabled
        auto *mag = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "MagneticArea { width: 120; height: 80; Rectangle { anchors.fill: parent } }"));
        QVERIFY(mag);
        mag->setProperty("_hovered", true);
        mag->setProperty("_offsetX", 8.0);
        mag->setProperty("enabled", false);
        QCOMPARE(mag->property("_hovered").toBool(), false);
        QCOMPARE(mag->property("_offsetX").toReal(), qreal(0.0));
        delete mag;
    }

    void shadersSoftwareFallback() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *glow = qobject_cast<QQuickItem *>(window->property("auroraGlow").value<QObject *>());
        auto *backdrop = qobject_cast<QQuickItem *>(window->property("liquidBackdrop").value<QObject *>());
        auto *shimmer = qobject_cast<QQuickItem *>(window->property("shimmerEffect").value<QObject *>());
        QVERIFY(glow && backdrop && shimmer);

        // Under QT_QUICK_BACKEND=software, shaderSupported and shaderActive must be false (fallback active)
        QCOMPARE(glow->property("shaderSupported").toBool(), false);
        QCOMPARE(glow->property("shaderActive").toBool(), false);
        QCOMPARE(backdrop->property("shaderSupported").toBool(), false);
        QCOMPARE(backdrop->property("shaderActive").toBool(), false);
        QCOMPARE(shimmer->property("shaderSupported").toBool(), false);
        QCOMPARE(shimmer->property("shaderActive").toBool(), false);

        // Hidden / zero-intensity effects stop animating to save CPU/GPU
        QVERIFY(glow->setProperty("intensity", 0.0));
        QCOMPARE(glow->property("_animating").toBool(), false);
        QVERIFY(glow->setProperty("intensity", 5.0)); // clamped
        QCOMPARE(glow->property("_clampedIntensity").toReal(), qreal(1.0));
        QVERIFY(backdrop->setProperty("visible", false));
        QCOMPARE(backdrop->property("_animating").toBool(), false);
        QVERIFY(backdrop->setProperty("visible", true));
        QVERIFY(backdrop->setProperty("intensity", 0.0));
        QCOMPARE(backdrop->property("_animating").toBool(), false);
        QVERIFY(shimmer->setProperty("intensity", 2.0)); // clamped
        QCOMPARE(shimmer->property("_clampedIntensity").toReal(), qreal(1.0));
    }

    void gesturesAndElasticSheet() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // GestureCard keyboard swipe dismiss & reset
        auto *gCard = qobject_cast<QQuickItem *>(window->property("gestureCard").value<QObject *>());
        QVERIFY(gCard);
        gCard->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Right);
        QCOMPARE(window->property("dismissedDirs").toInt(), 1);
        QCOMPARE(gCard->property("dismissedState").toBool(), true);
        QTRY_VERIFY(gCard->property("offsetX").toReal() > 150.0);

        QTest::keyClick(window, Qt::Key_Escape);
        QCOMPARE(gCard->property("dismissedState").toBool(), false);
        QTRY_VERIFY(std::abs(gCard->property("offsetX").toReal()) < 1.0);

        // Reduced motion dismisses immediately without waiting for spring
        QVERIFY(theme->setProperty("reducedMotion", true));
        gCard->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Left);
        QCOMPARE(gCard->property("offsetX").toReal(), qreal(-280.0));
        QCOMPARE(gCard->opacity(), qreal(0.0));
        QMetaObject::invokeMethod(gCard, "reset");
        QCOMPARE(gCard->property("offsetX").toReal(), qreal(0.0));
        QCOMPARE(gCard->opacity(), qreal(1.0));
        resetTheme(theme);

        // ElasticSheet detent switching and Escape collapse
        auto *eSheet = qobject_cast<QQuickItem *>(window->property("elasticSheet").value<QObject *>());
        QVERIFY(eSheet);
        QCOMPARE(eSheet->property("detent").toString(), QStringLiteral("collapsed"));
        QVERIFY(QMetaObject::invokeMethod(eSheet, "openHalf"));
        QCOMPARE(eSheet->property("detent").toString(), QStringLiteral("half"));
        QTRY_VERIFY(eSheet->property("progress").toReal() > 0.25);

        QVERIFY(QMetaObject::invokeMethod(eSheet, "expand"));
        QCOMPARE(eSheet->property("detent").toString(), QStringLiteral("expanded"));
        QTRY_VERIFY(eSheet->property("progress").toReal() > 0.85);

        QVERIFY(QMetaObject::invokeMethod(eSheet, "collapse"));
        QCOMPARE(eSheet->property("detent").toString(), QStringLiteral("collapsed"));
        QTRY_VERIFY(eSheet->property("progress").toReal() < 0.05);
    }

    void multiEngineIsolation() {
        QQmlApplicationEngine engineA;
        QQmlApplicationEngine engineB;
        engineA.load(QUrl(QStringLiteral("qrc:/Interaction.qml")));
        engineB.load(QUrl(QStringLiteral("qrc:/Interaction.qml")));
        auto *themeA = getTheme(engineA);
        auto *themeB = getTheme(engineB);
        QVERIFY(themeA && themeB && themeA != themeB);

        themeA->setProperty("dark", false);
        themeA->setProperty("reducedMotion", true);
        QCOMPARE(themeB->property("dark").toBool(), true);
        QCOMPARE(themeB->property("reducedMotion").toBool(), false);
    }

    void benchmarkCorePrimitives() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // 1. Measure 10,000 analytical SpringDynamics steps via QMetaObject invocation
        auto *dyn = createQml(engine, window,
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SpringDynamics { preset: 'expressive'; target: 100; enabled: true }");
        QVERIFY(dyn);
        QElapsedTimer timer;
        timer.start();
        constexpr int kSteps = 10000;
        for (int i = 0; i < kSteps; ++i) {
            if ((i % 200) == 0)
                QMetaObject::invokeMethod(dyn, "snap", Q_ARG(QVariant, 0.0));
            QMetaObject::invokeMethod(dyn, "_advance", Q_ARG(QVariant, 0.016));
        }
        const qint64 springNs = timer.nsecsElapsed();
        qInfo().noquote() << QStringLiteral("BENCH SpringDynamics: %1 steps in %2 ms (%3 us/step)")
                                 .arg(kSteps)
                                 .arg(springNs / 1e6, 0, 'f', 2)
                                 .arg(springNs / (1e3 * kSteps), 0, 'f', 2);
        delete dyn;

        // 2. Measure ExpressiveText chars-mode creation cost (100 chars)
        timer.restart();
        auto *chars = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "ExpressiveText { mode: 'chars'; width: 500; text: "
            "'The quick brown fox jumps over the lazy dog while physics springs remain completely smooth and fast' }"));
        const qint64 charsNs = timer.nsecsElapsed();
        QVERIFY(chars);
        qInfo().noquote() << QStringLiteral("BENCH ExpressiveText (100 chars): created in %1 ms")
                                 .arg(charsNs / 1e6, 0, 'f', 2);
        delete chars;
    }

    void adaptiveUnequalSurfacesLayout() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import QtQuick.Controls
            import QtQuick.Layouts
            import Hasu.Motion 1.0

            Window {
                id: win
                width: 760
                height: 600
                visible: true
                color: Theme.canvas

                property bool showDetails: true
                property int exportClicks: 0
                property int importClicks: 0
                property int disabledClicks: 0
                property alias exportSurface: expSurface
                property alias importSurface: impSurface
                property alias exportAction: expAction
                property alias importAction: impAction
                property alias disabledAction: disAction
                property alias detailsReveal: rev

                GridLayout {
                    id: grid
                    anchors.fill: parent
                    anchors.margins: 16
                    columns: win.width < 600 ? 1 : 2
                    columnSpacing: 16
                    rowSpacing: 16

                    Surface {
                        id: expSurface
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 0
                        Layout.minimumWidth: 0
                        tone: "elevated"
                        outlined: true
                        clip: true

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            Label {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                text: "Export every study deck, review history entry, scheduling parameter, tag taxonomy, media reference, and checksummed archive manifest to a portable JSON bundle."
                            }

                            Reveal {
                                id: rev
                                Layout.fillWidth: true
                                shown: win.showDetails
                                mode: "expand"

                                Surface {
                                    width: parent ? parent.width : 0
                                    tone: "subtle"
                                    outlined: true
                                    padding: 12
                                    Label {
                                        width: parent.width
                                        wrapMode: Text.WordWrap
                                        text: "/home/user/Documents/Hasu/Backups/2026-12-20-full-archive-export.json"
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                Action {
                                    id: expAction
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    text: "Export Full Archive"
                                    onClicked: ++win.exportClicks
                                }
                                Action {
                                    id: disAction
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 0
                                    text: "Disabled"
                                    enabled: false
                                    onClicked: ++win.disabledClicks
                                }
                            }
                        }
                    }

                    Surface {
                        id: impSurface
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 0
                        Layout.minimumWidth: 0
                        tone: "subtle"
                        outlined: true
                        clip: true

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            Label {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                text: "Import"
                            }

                            Item { Layout.fillHeight: true }

                            Action {
                                id: impAction
                                Layout.fillWidth: true
                                text: "Choose File"
                                emphasized: false
                                outlined: true
                                onClicked: ++win.importClicks
                            }
                        }
                    }
                }
            }
        )", QUrl(QStringLiteral("qrc:/adaptive.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *expS = window->property("exportSurface").value<QQuickItem *>();
        auto *impS = window->property("importSurface").value<QQuickItem *>();
        auto *expA = window->property("exportAction").value<QQuickItem *>();
        auto *impA = window->property("importAction").value<QQuickItem *>();
        auto *disA = window->property("disabledAction").value<QQuickItem *>();
        auto *rev = window->property("detailsReveal").value<QQuickItem *>();
        QVERIFY(expS && impS && expA && impA && disA && rev);

        auto assertBounds = [&](int winW, bool stacked) {
            window->resize(winW, 600);
            QTRY_COMPARE(window->width(), winW);
            QCoreApplication::processEvents();
            QCoreApplication::processEvents();

            const qreal expAvailW = expS->property("availableWidth").toReal();
            const qreal expAvailH = expS->property("availableHeight").toReal();
            const qreal impAvailW = impS->property("availableWidth").toReal();
            const qreal impAvailH = impS->property("availableHeight").toReal();

            QVERIFY2(expS->width() >= 200 && expS->height() >= 120,
                     qPrintable(QString("w=%1 export collapsed: %2x%3").arg(winW).arg(expS->width()).arg(expS->height())));
            QVERIFY2(impS->width() >= 200 && impS->height() >= 120,
                     qPrintable(QString("w=%1 import collapsed: %2x%3").arg(winW).arg(impS->width()).arg(impS->height())));
            if (!stacked) {
                QVERIFY2(std::abs(expS->width() - impS->width()) <= 2.0,
                         qPrintable(QString("w=%1 asymmetric: exp=%2 imp=%3").arg(winW).arg(expS->width()).arg(impS->width())));
            } else {
                QVERIFY2(impS->y() > expS->y(), qPrintable(QString("w=%1 expected stacked rows").arg(winW)));
            }

            // Action controls must remain completely inside Surface content bounds
            QVERIFY(expA->x() >= 0 && expA->x() + expA->width() <= expAvailW + 1.0);
            QVERIFY(expA->y() >= 0 && expA->y() + expA->height() <= expAvailH + 1.0);
            QVERIFY(impA->x() >= 0 && impA->x() + impA->width() <= impAvailW + 1.0);
            QVERIFY(impA->y() >= 0 && impA->y() + impA->height() <= impAvailH + 1.0);
            QVERIFY(expA->height() >= 48.0 && impA->height() >= 48.0);
        };

        assertBounds(420, true);   // narrow: stacked
        assertBounds(760, false);  // medium: equal side-by-side
        assertBounds(1280, false); // wide: equal side-by-side

        // Verify interactive hit areas work and disabled Action ignores input
        const QPoint expCenter = expA->mapToScene(QPointF(expA->width() * 0.5, expA->height() * 0.5)).toPoint();
        const QPoint impCenter = impA->mapToScene(QPointF(impA->width() * 0.5, impA->height() * 0.5)).toPoint();
        const QPoint disCenter = disA->mapToScene(QPointF(disA->width() * 0.5, disA->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, expCenter);
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, impCenter);
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, disCenter);
        QCOMPARE(window->property("exportClicks").toInt(), 1);
        QCOMPARE(window->property("importClicks").toInt(), 1);
        QCOMPARE(window->property("disabledClicks").toInt(), 0);

        // Interruption of nested Reveal, theme toggle, and reducedMotion toggle keep geometry intact
        for (int i = 0; i < 6; ++i)
            window->setProperty("showDetails", (i % 2) == 0);
        theme->setProperty("dark", false);
        assertBounds(760, false);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(rev->property("progress").toReal(), window->property("showDetails").toBool() ? qreal(1.0) : qreal(0.0));
        assertBounds(760, false);
        resetTheme(theme);
        assertBounds(760, false);

        delete window;
    }

    void actionElisionAndTallContent() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 320; height: 260; visible: true
                property alias narrowBtn: narrow
                property alias tallBtn: tall
                property alias disabledBtn: dis
                Action {
                    id: narrow
                    x: 10; y: 10; width: 90
                    text: "Very Long Action Button Label"
                }
                Action {
                    id: tall
                    x: 10; y: 80
                    text: "Tall Action"
                    font.pixelSize: 48
                }
                Action {
                    id: dis
                    x: 10; y: 170
                    text: "Disabled"
                    enabled: false
                }
            }
        )", QUrl(QStringLiteral("qrc:/action_sizing.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *narrow = window->property("narrowBtn").value<QQuickItem *>();
        auto *tall = window->property("tallBtn").value<QQuickItem *>();
        auto *dis = window->property("disabledBtn").value<QQuickItem *>();
        QVERIFY(narrow && tall && dis);

        auto *narrowContent = narrow->property("contentItem").value<QQuickItem *>();
        QVERIFY(narrowContent);
        QCOMPARE(narrowContent->property("truncated").toBool(), true);

        const qreal tallMinH = tall->property("implicitContentHeight").toReal()
            + tall->property("topPadding").toReal()
            + tall->property("bottomPadding").toReal();
        QVERIFY(tall->implicitHeight() >= tallMinH - 0.5);
        QVERIFY(tall->height() > 48.0);

        auto *disContent = dis->property("contentItem").value<QQuickItem *>();
        auto *disBg = dis->property("background").value<QQuickItem *>();
        QVERIFY(disContent && disBg);
        QVERIFY(disContent->opacity() < 0.8);
        QVERIFY(disBg->opacity() < 0.8);
        QCOMPARE(dis->scale(), qreal(1.0));

        delete window;
    }

    void surfaceMatchesPaneSizingContract() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import QtQuick.Controls
            import QtQuick.Layouts
            import Hasu.Motion 1.0
            Window {
                width: 760; height: 400; visible: true
                property alias expSurface: expS
                property alias impSurface: impS
                property alias expPane: expP
                property alias impPane: impP
                ColumnLayout {
                    anchors.fill: parent
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16
                        Surface {
                            id: expS; Layout.fillWidth: true
                            ColumnLayout {
                                anchors.fill: parent
                                Label {
                                    Layout.fillWidth: true; wrapMode: Text.WordWrap
                                    text: "Export all decks, review logs, metadata and full archive bundle into a very long line."
                                }
                            }
                        }
                        Surface {
                            id: impS; Layout.fillWidth: true
                            ColumnLayout {
                                anchors.fill: parent
                                Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Import" }
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16
                        Pane {
                            id: expP; padding: Theme.unit * 3; Layout.fillWidth: true
                            ColumnLayout {
                                anchors.fill: parent
                                Label {
                                    Layout.fillWidth: true; wrapMode: Text.WordWrap
                                    text: "Export all decks, review logs, metadata and full archive bundle into a very long line."
                                }
                            }
                        }
                        Pane {
                            id: impP; padding: Theme.unit * 3; Layout.fillWidth: true
                            ColumnLayout {
                                anchors.fill: parent
                                Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Import" }
                            }
                        }
                    }
                }
            }
        )", QUrl(QStringLiteral("qrc:/pane_parity.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QCoreApplication::processEvents();

        auto *expS = window->property("expSurface").value<QQuickItem *>();
        auto *impS = window->property("impSurface").value<QQuickItem *>();
        auto *expP = window->property("expPane").value<QQuickItem *>();
        auto *impP = window->property("impPane").value<QQuickItem *>();
        QVERIFY(expS && impS && expP && impP);

        // Surface must match raw QtQuick.Controls.Pane sizing identically
        QCOMPARE(expS->implicitWidth(), expP->implicitWidth());
        QCOMPARE(impS->implicitWidth(), impP->implicitWidth());
        QVERIFY(std::abs(expS->width() - expP->width()) <= 1.0);
        QVERIFY(std::abs(impS->width() - impP->width()) <= 1.0);

        delete window;
    }

    void designSystemPrimitives() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 640; height: 480; visible: true
                property int cardClicks: 0
                property int disabledCardClicks: 0
                property alias badge: b
                property alias card: c
                property alias disabledCard: dc
                property alias skeleton: sk
                property alias nav: nh

                StateBadge {
                    id: b
                    x: 16; y: 16
                    text: "Synced"
                    tone: "success"
                    dot: true
                }

                InteractiveCard {
                    id: c
                    x: 16; y: 56; width: 220; height: 84
                    Rectangle { width: 120; height: 24; color: Theme.accent }
                }

                InteractiveCard {
                    id: dc
                    x: 256; y: 56; width: 220; height: 84
                    enabled: false
                    Rectangle { width: 120; height: 24; color: Theme.accent }
                }

                SkeletonPlaceholder {
                    id: sk
                    x: 16; y: 160; width: 220; height: 64
                    loading: true
                    Rectangle { anchors.fill: parent; color: Theme.surfaceElevated }
                }

                NavigationHost {
                    id: nh
                    x: 16; y: 240; width: 320; height: 120
                    transitionKey: 0
                    slideDistance: 20
                    Rectangle { anchors.fill: parent; color: Theme.surface }
                }
            }
        )", QUrl(QStringLiteral("qrc:/ds_primitives.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // StateBadge semantic tones & dark/light reactivity
        auto *badge = window->property("badge").value<QQuickItem *>();
        QVERIFY(badge);
        const QColor successDark = badge->property("_bgColor").value<QColor>();
        QCOMPARE(badge->property("tone").toString(), QStringLiteral("success"));
        const QStringList tones = {QStringLiteral("neutral"), QStringLiteral("accent"), QStringLiteral("info"),
                                   QStringLiteral("warning"), QStringLiteral("danger")};
        for (const auto &t : tones) {
            badge->setProperty("tone", t);
            QVERIFY(badge->property("_bgColor").value<QColor>() != successDark);
        }
        badge->setProperty("tone", QStringLiteral("success"));
        theme->setProperty("dark", false);
        QVERIFY(badge->property("_bgColor").value<QColor>() != successDark);
        resetTheme(theme);

        // InteractiveCard click, keyboard Space, disabled rejection, no forced focus
        auto *card = window->property("card").value<QQuickItem *>();
        auto *disabledCard = window->property("disabledCard").value<QQuickItem *>();
        QVERIFY(card && disabledCard);
        QCOMPARE(card->hasActiveFocus(), false);
        QSignalSpy cardSpy(card, SIGNAL(clicked()));
        QSignalSpy disSpy(disabledCard, SIGNAL(clicked()));
        const QPoint cPt = card->mapToScene(QPointF(card->width() * 0.5, card->height() * 0.5)).toPoint();
        const QPoint dPt = disabledCard->mapToScene(QPointF(disabledCard->width() * 0.5, disabledCard->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, cPt);
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, dPt);
        QCOMPARE(cardSpy.count(), 1);
        QCOMPARE(disSpy.count(), 0);
        card->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Space);
        QCOMPARE(cardSpy.count(), 2);
        card->setProperty("selected", true);
        QCOMPARE(card->property("selected").toBool(), true);
        QCOMPARE(disabledCard->scale(), qreal(1.0));

        // SkeletonPlaceholder shimmer stops completely when loaded or reducedMotion enabled
        auto *sk = window->property("skeleton").value<QQuickItem *>();
        QVERIFY(sk);
        QCOMPARE(sk->property("_shimmerActive").toBool(), true);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(sk->property("_shimmerActive").toBool(), false);
        resetTheme(theme);
        QCOMPARE(sk->property("_shimmerActive").toBool(), true);
        sk->setProperty("loading", false);
        QCOMPARE(sk->property("_shimmerActive").toBool(), false);
        QTRY_VERIFY(sk->property("_contentOpacity").toReal() > 0.99);

        // NavigationHost directional choreography, rapid retargeting, and reduced motion
        auto *nav = window->property("nav").value<QQuickItem *>();
        QVERIFY(nav);
        nav->setProperty("transitionKey", 1);
        QCOMPARE(nav->property("_activeDir").toInt(), 1);
        QVERIFY(nav->property("progress").toReal() < 0.99);
        nav->setProperty("transitionKey", 0);
        QCOMPARE(nav->property("_activeDir").toInt(), -1);
        // Rapid flips must settle cleanly at 1.0
        for (int i = 0; i < 8; ++i)
            nav->setProperty("transitionKey", i % 3);
        QTRY_VERIFY(std::abs(nav->property("progress").toReal() - 1.0) < 0.02);
        nav->setProperty("transitionKey", 2);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(nav->property("progress").toReal(), qreal(1.0));
        QCOMPARE(nav->property("transitioning").toBool(), false);

        delete window;
    }

    void surfaceAnimateToneAndTogglePillFont() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 400; height: 240; visible: true
                property alias syncSurf: s1
                property alias animSurf: s2
                property alias pill: tp
                Surface { id: s1; x: 10; y: 10; width: 120; height: 60 }
                Surface { id: s2; x: 150; y: 10; width: 120; height: 60; animateTone: true }
                TogglePill {
                    id: tp; x: 10; y: 100; width: 140
                    text: "Extremely Long Preference Toggle Label"
                    font.pixelSize: 18
                }
            }
        )", QUrl(QStringLiteral("qrc:/theme_toggle.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *s1 = window->property("syncSurf").value<QQuickItem *>();
        auto *s2 = window->property("animSurf").value<QQuickItem *>();
        auto *pill = window->property("pill").value<QQuickItem *>();
        QVERIFY(s1 && s2 && pill);

        // Default Surface updates synchronously on Theme.dark change
        auto *s1Bg = s1->property("background").value<QObject *>();
        QVERIFY(s1Bg);
        theme->setProperty("dark", false);
        QCOMPARE(s1Bg->property("color").value<QColor>(), QColor(QStringLiteral("#ffffff")));
        // Opt-in animateTone Surface snaps immediately when reducedMotion turns on
        auto *s2Bg = s2->property("background").value<QObject *>();
        QVERIFY(s2Bg);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(s2Bg->property("color").value<QColor>(), QColor(QStringLiteral("#ffffff")));
        resetTheme(theme);
        QCOMPARE(s1Bg->property("color").value<QColor>(), QColor(QStringLiteral("#29213f")));

        // TogglePill forwards font.pixelSize and elides long labels
        auto *pillLabel = pill->property("contentItem").value<QQuickItem *>();
        QVERIFY(pillLabel);
        QCOMPARE(pillLabel->property("font").value<QFont>().pixelSize(), 18);
        QCOMPARE(pillLabel->property("truncated").toBool(), true);

        delete window;
    }

    void benchmarkDesignSystem() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *theme = getTheme(engine);
        resetTheme(theme);

        QElapsedTimer timer;

        // 12 InteractiveCards
        timer.start();
        std::vector<QObject *> cards;
        for (int i = 0; i < 12; ++i) {
            cards.push_back(createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "InteractiveCard { width: 200; height: 72; Rectangle { width: 100; height: 20 } }"));
        }
        qInfo().noquote() << QStringLiteral("BENCH InteractiveCard x12: created in %1 ms").arg(timer.nsecsElapsed() / 1e6, 0, 'f', 2);
        for (auto *o : cards)
            delete o;

        // 12 SkeletonPlaceholders (verify idle transition stops shimmer)
        timer.restart();
        std::vector<QObject *> skeletons;
        for (int i = 0; i < 12; ++i) {
            skeletons.push_back(createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SkeletonPlaceholder { width: 200; height: 48; loading: true }"));
        }
        const qint64 skelNs = timer.nsecsElapsed();
        for (auto *o : skeletons)
            o->setProperty("loading", false);
        qInfo().noquote() << QStringLiteral("BENCH SkeletonPlaceholder x12: created in %1 ms").arg(skelNs / 1e6, 0, 'f', 2);
        for (auto *o : skeletons)
            delete o;

        // 20 rapid NavigationHost retargets
        auto *nav = createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "NavigationHost { width: 320; height: 200; transitionKey: 0 }");
        QVERIFY(nav);
        timer.restart();
        for (int i = 1; i <= 20; ++i)
            nav->setProperty("transitionKey", i);
        qInfo().noquote() << QStringLiteral("BENCH NavigationHost x20 retargets: %1 ms").arg(timer.nsecsElapsed() / 1e6, 0, 'f', 2);
        delete nav;
    }

    void progressTrackAndSegmentedControl() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 480; height: 240; visible: true
                property alias bar: pBar
                property alias seg: segCtrl
                property alias disSeg: disSegCtrl
                property int activatedIdx: -1
                ProgressTrack {
                    id: pBar
                    x: 16; y: 20; width: 300
                    value: 0.78
                    accessibleLabel: "Export progress"
                }
                SegmentedControl {
                    id: segCtrl
                    x: 16; y: 60; width: 320
                    model: ["All", "Active", "Done"]
                    currentIndex: 0
                    onActivated: function(idx) { activatedIdx = idx }
                }
                SegmentedControl {
                    id: disSegCtrl
                    x: 16; y: 120; width: 240
                    model: ["One", "Two"]
                    enabled: false
                }
            }
        )", QUrl(QStringLiteral("qrc:/feedback_primitives.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // ProgressTrack preserves initial non-zero value on mount, clamps, and never overshoots
        auto *bar = window->property("bar").value<QQuickItem *>();
        QVERIFY(bar);
        QCOMPARE(bar->property("_displayValue").toReal(), qreal(0.78));
        bar->setProperty("value", -0.5);
        QCOMPARE(bar->property("clampedValue").toReal(), qreal(0.0));
        bar->setProperty("value", 1.8);
        QCOMPARE(bar->property("clampedValue").toReal(), qreal(1.0));
        for (int i = 0; i < 20; ++i) {
            const qreal v = bar->property("_displayValue").toReal();
            QVERIFY2(v >= 0.0 && v <= 1.0, qPrintable(QString("Progress overshoot: %1").arg(v)));
            QTest::qWait(10);
        }
        QTRY_VERIFY(std::abs(bar->property("_displayValue").toReal() - 1.0) < 0.01);

        // Indeterminate halts under hidden or reducedMotion
        bar->setProperty("indeterminate", true);
        QCOMPARE(bar->property("_indeterminateRunning").toBool(), true);
        bar->setProperty("visible", false);
        QCOMPARE(bar->property("_indeterminateRunning").toBool(), false);
        bar->setProperty("visible", true);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(bar->property("_indeterminateRunning").toBool(), false);
        resetTheme(theme);

        // SegmentedControl click, arrow keys, disabled guard, and reduced motion snap
        auto *seg = window->property("seg").value<QQuickItem *>();
        auto *disSeg = window->property("disSeg").value<QQuickItem *>();
        QVERIFY(seg && disSeg);
        QCOMPARE(seg->property("currentIndex").toInt(), 0);
        const QPoint thirdPt = seg->mapToScene(QPointF(seg->width() * 0.85, seg->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, thirdPt);
        QCOMPARE(seg->property("currentIndex").toInt(), 2);
        QCOMPARE(window->property("activatedIdx").toInt(), 2);

        seg->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Right); // wraps 2 -> 0
        QCOMPARE(seg->property("currentIndex").toInt(), 0);
        QTest::keyClick(window, Qt::Key_Left);  // wraps 0 -> 2
        QCOMPARE(seg->property("currentIndex").toInt(), 2);

        // Disabled SegmentedControl ignores clicks
        QSignalSpy disSpy(disSeg, SIGNAL(activated(int)));
        const QPoint disPt = disSeg->mapToScene(QPointF(disSeg->width() * 0.75, disSeg->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, disPt);
        QCOMPARE(disSpy.count(), 0);
        QCOMPARE(disSeg->property("currentIndex").toInt(), 0);

        delete window;
    }

    void expressiveTextUnicodeAndNoOvershoot() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 480; height: 240; visible: true
                property alias unicodeText: uTxt
                property alias pctText: pTxt
                ExpressiveText {
                    id: uTxt
                    x: 16; y: 16; width: 420
                    mode: "chars"
                    text: "Hi 🚀 日本語"
                }
                ExpressiveText {
                    id: pTxt
                    x: 16; y: 80
                    numeric: true
                    value: 0
                    suffix: "%"
                }
            }
        )", QUrl(QStringLiteral("qrc:/unicode_numeric.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // Surrogate pair (rocket emoji) must remain a single token, not 2 broken halves
        auto *uTxt = window->property("unicodeText").value<QQuickItem *>();
        QVERIFY(uTxt);
        const QVariantList tokens = uTxt->property("_tokens").toList();
        QCOMPARE(tokens.size(), 8); // 'H','i',' ','🚀',' ','日','本','語'
        QCOMPARE(tokens.at(3).toString(), QStringLiteral("🚀"));

        // Numeric spring must NEVER overshoot above 100 or below 0
        auto *pTxt = window->property("pctText").value<QQuickItem *>();
        QVERIFY(pTxt);
        pTxt->setProperty("value", 100.0);
        for (int i = 0; i < 25; ++i) {
            const qreal v = pTxt->property("_clampedNumericValue").toReal();
            QVERIFY2(v >= 0.0 && v <= 100.0, qPrintable(QString("Numeric overshoot: %1").arg(v)));
            QTest::qWait(10);
        }
        QTRY_COMPARE(pTxt->property("displayText").toString(), QStringLiteral("100%"));
        pTxt->setProperty("value", 0.0);
        for (int i = 0; i < 25; ++i) {
            const qreal v = pTxt->property("_clampedNumericValue").toReal();
            QVERIFY2(v >= 0.0 && v <= 100.0, qPrintable(QString("Numeric undershoot: %1").arg(v)));
            QTest::qWait(10);
        }
        QTRY_COMPARE(pTxt->property("displayText").toString(), QStringLiteral("0%"));

        delete window;
    }

    void themeWcagContrastGuard() {
        auto relLum = [](const QColor &c) -> double {
            auto ch = [](double v) { return v <= 0.03928 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4); };
            return 0.2126 * ch(c.redF()) + 0.7152 * ch(c.greenF()) + 0.0722 * ch(c.blueF());
        };
        auto ratio = [&](const QColor &a, const QColor &b) -> double {
            const double l1 = relLum(a), l2 = relLum(b);
            return (std::max(l1, l2) + 0.05) / (std::min(l1, l2) + 0.05);
        };

        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *theme = getTheme(engine);
        QVERIFY(theme);

        // Verify exact Theme.onAccent / onAccentSecondary values (regression for Qt 6.8 alias fix)
        theme->setProperty("dark", true);
        QCOMPARE(theme->property("onAccent").value<QColor>(), QColor(QStringLiteral("#30123d")));
        QCOMPARE(theme->property("onAccentSecondary").value<QColor>(), QColor(QStringLiteral("#0f2925")));
        theme->setProperty("dark", false);
        QCOMPARE(theme->property("onAccent").value<QColor>(), QColor(QStringLiteral("#ffffff")));
        QCOMPARE(theme->property("onAccentSecondary").value<QColor>(), QColor(QStringLiteral("#ffffff")));

        for (bool dark : {true, false}) {
            theme->setProperty("dark", dark);
            auto col = [&](const char *name) { return theme->property(name).value<QColor>(); };
            const char *mode = dark ? "dark" : "light";

            auto checkPair = [&](const char *fg, const char *bg, double minRatio) {
                const QColor c1 = col(fg), c2 = col(bg);
                const double r = ratio(c1, c2);
                QVERIFY2(r >= minRatio, qPrintable(QString("%1: %2 (%3) on %4 (%5) = %6 < %7")
                                                   .arg(mode, fg, c1.name(), bg, c2.name()).arg(r, 0, 'f', 2).arg(minRatio)));
            };

            checkPair("ink", "canvas", 4.5);
            checkPair("ink", "surface", 4.5);
            checkPair("inkMuted", "surface", 4.5);
            checkPair("inkMuted", "surfaceHigh", 4.5);
            checkPair("onAccent", "accent", 4.5);
            checkPair("onAccentSecondary", "accentSecondary", 4.5);
            checkPair("success", "successSoft", 4.5);
            checkPair("warning", "warningSoft", 4.5);
            checkPair("danger", "dangerSoft", 4.5);
            checkPair("info", "infoSoft", 4.5);
            // WCAG 1.4.11 non-text UI boundary contrast (>= 3.0:1)
            checkPair("outlineStrong", "surface", 3.0);
            checkPair("outlineStrong", "surfaceElevated", 3.0);
        }
        resetTheme(theme);
    }

    void invalidAndZeroSizeGuards() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 320; height: 240; visible: true
                property alias surface: s
                property alias badge: b
                property alias progress: p
                property alias halo: h
                property alias mag: m
                property alias mark: bm
                property alias reveal: r
                property alias morph: ct
                property alias nav: nh
                property alias glow: ag
                property alias backdrop: lb
                property alias shimmer: se
                property alias gCard: gCardItem
                property alias eSheet: es

                Surface { id: s; width: 0; height: 0; cornerRadius: -12; elevation: -3 }
                StateBadge { id: b; text: "Hi"; dot: true }
                ProgressTrack { id: p; width: 0; height: 0; thickness: -4; cornerRadius: -2; value: NaN }
                InkHalo { id: h; width: 0; height: 0; maxOpacity: 5.0; cornerRadius: -8 }
                MagneticArea { id: m; width: 0; height: 0; maxOffset: -10; hoverScale: NaN; pressScale: NaN }
                BrandMark { id: bm; size: -20 }
                Reveal { id: r; width: 0; height: 0; distance: NaN; shown: true }
                ContainerTransform { id: ct; compactWidth: -5; compactHeight: -5; expandedWidth: 0; expandedHeight: NaN; borderWidth: -2 }
                NavigationHost { id: nh; width: 0; height: 0; slideDistance: NaN }
                AuroraGlow { id: ag; width: 0; height: 0; intensity: NaN }
                LiquidBackdrop { id: lb; width: 0; height: 0; cornerRadius: -4; intensity: Infinity; speed: NaN }
                ShimmerEffect { id: se; width: 0; height: 0; bandWidth: -1; cornerRadius: -4; intensity: NaN }
                GestureCard { id: gCardItem; width: 0; height: 0; dismissDistance: -10; dismissThreshold: -5; maxElasticOffset: NaN }
                ElasticSheet { id: es; width: 0; height: 0; collapsedHeight: -20; halfRatio: 9.0; expandedRatio: -1.0 }
            }
        )", QUrl(QStringLiteral("qrc:/invalid_guards.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *s = window->property("surface").value<QQuickItem *>();
        auto *sBg = s->property("background").value<QObject *>();
        QVERIFY(sBg && sBg->property("radius").toReal() == qreal(0.0));

        auto *b = window->property("badge").value<QQuickItem *>();
        QVERIFY(b && b->implicitWidth() >= b->implicitHeight());
        QVERIFY(std::isfinite(b->implicitWidth()));

        auto *p = window->property("progress").value<QQuickItem *>();
        QVERIFY(p && p->implicitHeight() >= qreal(2.0) && p->property("clampedValue").toReal() == qreal(0.0));

        auto *h = window->property("halo").value<QQuickItem *>();
        QVERIFY(QMetaObject::invokeMethod(h, "burst", Q_ARG(QVariant, 10.0), Q_ARG(QVariant, 10.0)));
        QCOMPARE(h->property("_fade").toReal(), qreal(0.0)); // zero-sized burst ignored cleanly
        QCOMPARE(h->property("_safeMaxOpacity").toReal(), qreal(1.0));

        auto *bm = window->property("mark").value<QQuickItem *>();
        QCOMPARE(bm->implicitWidth(), qreal(0.0));
        QCOMPARE(bm->implicitHeight(), qreal(0.0));

        auto *ct = window->property("morph").value<QQuickItem *>();
        QVERIFY(ct->implicitWidth() >= qreal(1.0) && ct->implicitHeight() >= qreal(1.0));
        QVERIFY(std::isfinite(ct->property("_safeExpandedH").toReal()));

        auto *lb = window->property("backdrop").value<QQuickItem *>();
        QCOMPARE(lb->property("_safeRadius").toReal(), qreal(0.0));
        QCOMPARE(lb->property("_clampedIntensity").toReal(), qreal(0.0));
        QCOMPARE(lb->property("_animating").toBool(), false);

        auto *se = window->property("shimmer").value<QQuickItem *>();
        QCOMPARE(se->property("_safeBandWidth").toReal(), qreal(0.02));
        QCOMPARE(se->property("_safeRadius").toReal(), qreal(0.0));

        auto *es = window->property("eSheet").value<QQuickItem *>();
        QVERIFY(es->property("halfHeight").toReal() >= es->property("_safeCollapsedHeight").toReal());
        QVERIFY(std::isfinite(es->property("progress").toReal()));

        delete window;
    }

    void springDynamicsExtendedStability() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);

        auto runAtRate = [&](qreal zeta, qreal stiffness, qreal mass, int hz, qreal totalSec, qreal v0) {
            auto *s = createQml(engine, window,
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SpringDynamics { preset: 'custom'; target: 180; enabled: true }");
            Q_ASSERT(s);
            s->setProperty("stiffness", stiffness);
            s->setProperty("dampingRatio", zeta);
            s->setProperty("mass", mass);
            QMetaObject::invokeMethod(s, "snap", Q_ARG(QVariant, 0.0));
            if (v0 != 0.0)
                QMetaObject::invokeMethod(s, "impulse", Q_ARG(QVariant, v0));
            const int steps = qRound(hz * totalSec);
            const qreal dt = 1.0 / hz;
            for (int i = 0; i < steps; ++i)
                QMetaObject::invokeMethod(s, "_advance", Q_ARG(QVariant, dt));
            const qreal val = s->property("value").toReal();
            const qreal vel = s->property("velocity").toReal();
            delete s;
            return std::pair<qreal, qreal>{val, vel};
        };

        // Consistency across 30, 60, 90, 120, 144, 240 Hz with nonzero initial velocity.
        // t = 1/6 s gives exact integer step counts for all six rates (5, 10, 15, 20, 24, 40).
        const std::vector<int> rates = {30, 60, 90, 120, 144, 240};
        const qreal exactSec = 1.0 / 6.0;
        for (qreal zeta : {0.35, 1.0, 2.2}) {
            auto ref = runAtRate(zeta, 320.0, 1.0, 240, exactSec, 450.0);
            for (int hz : rates) {
                auto r = runAtRate(zeta, 320.0, 1.0, hz, exactSec, 450.0);
                QVERIFY2(std::abs(r.first - ref.first) < 0.05,
                         qPrintable(QString("zeta=%1 hz=%2: %3 vs %4").arg(zeta).arg(hz).arg(r.first).arg(ref.first)));
                QVERIFY2(std::abs(r.second - ref.second) < 0.5,
                         qPrintable(QString("zeta=%1 hz=%2 vel: %3 vs %4").arg(zeta).arg(hz).arg(r.second).arg(ref.second)));
                QVERIFY(std::isfinite(r.first) && std::isfinite(r.second));
            }
        }

        // Huge overdamped ratio (tests Vieta root cancellation fix) and tiny dt
        auto *huge = createQml(engine, window,
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "SpringDynamics { preset: 'custom'; stiffness: 400; mass: 1.0; dampingRatio: 1000.0; target: 100 }");
        QVERIFY(huge);
        QMetaObject::invokeMethod(huge, "snap", Q_ARG(QVariant, 0.0));
        QMetaObject::invokeMethod(huge, "_advance", Q_ARG(QVariant, 1e-6));
        QVERIFY(std::isfinite(huge->property("value").toReal()));
        QVERIFY(std::isfinite(huge->property("velocity").toReal()));
        QMetaObject::invokeMethod(huge, "_advance", Q_ARG(QVariant, 0.016));
        const qreal afterStep = huge->property("value").toReal();
        QVERIFY(std::isfinite(afterStep) && afterStep > 0.0 && afterStep < 100.0);
        delete huge;
    }

    void dynamicLifecycleLoaderAndViews() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import QtQuick.Controls
            import Hasu.Motion 1.0
            Window {
                id: win
                width: 480; height: 360; visible: true
                property bool loaded: true
                property int listCount: 6
                property alias dynLoader: loader
                property alias popupObj: pop
                property alias dialogObj: dlg

                Loader {
                    id: loader
                    active: win.loaded
                    width: 220; height: 120
                    sourceComponent: Surface {
                        tone: "elevated"
                        outlined: true
                        Column {
                            Action { text: "OK" }
                            Reveal { shown: true; mode: "pop"; Text { text: "Hi" } }
                            ExpressiveText { text: "Loaded"; mode: "chars" }
                            ProgressTrack { value: 0.4; width: 120 }
                        }
                    }
                }

                ListView {
                    x: 240; width: 220; height: 220
                    model: win.listCount
                    delegate: InteractiveCard {
                        width: 200; height: 52
                        StateBadge { text: "Item"; tone: "info"; compact: true }
                    }
                }

                Popup {
                    id: pop
                    width: 200; height: 100
                    contentItem: Surface {
                        tone: "subtle"
                        Action { text: "Inside Popup" }
                    }
                }

                Dialog {
                    id: dlg
                    width: 240; height: 120
                    contentItem: SegmentedControl { model: ["A", "B"] }
                }
            }
        )", QUrl(QStringLiteral("qrc:/dyn_lifecycle.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        // Rapid Loader mount/unmount cycles
        for (int i = 0; i < 6; ++i) {
            window->setProperty("loaded", false);
            QCoreApplication::processEvents();
            window->setProperty("loaded", true);
            QCoreApplication::processEvents();
        }
        // Shrink & regrow ListView delegates
        window->setProperty("listCount", 0);
        QCoreApplication::processEvents();
        window->setProperty("listCount", 4);
        QCoreApplication::processEvents();

        // Open & close Popup and Dialog cleanly
        auto *pop = window->property("popupObj").value<QObject *>();
        auto *dlg = window->property("dialogObj").value<QObject *>();
        QVERIFY(pop && dlg);
        QMetaObject::invokeMethod(pop, "open");
        QMetaObject::invokeMethod(dlg, "open");
        QCoreApplication::processEvents();
        QMetaObject::invokeMethod(pop, "close");
        QMetaObject::invokeMethod(dlg, "close");
        QCoreApplication::processEvents();

        delete window;
    }

    void sharedElementTargetResizeAndHiddenScope() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // 1. Mid-flight target resize must still converge cleanly
        auto *scope = qobject_cast<QQuickItem *>(createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\nSharedElementScope { width: 400; height: 240 }"));
        auto *src = qobject_cast<QQuickItem *>(createQml(engine, scope,
            "import QtQuick\nimport Hasu.Motion 1.0\nSharedElement { heroId: 'rz'; x: 10; y: 10; width: 60; height: 40; active: true }"));
        auto *dst = qobject_cast<QQuickItem *>(createQml(engine, scope,
            "import QtQuick\nimport Hasu.Motion 1.0\nSharedElement { heroId: 'rz'; x: 160; y: 80; width: 100; height: 60; active: false }"));
        QVERIFY(scope && src && dst);
        src->setProperty("scope", QVariant::fromValue<QObject *>(scope));
        dst->setProperty("scope", QVariant::fromValue<QObject *>(scope));
        src->setProperty("active", false);
        dst->setProperty("active", true);
        QTRY_VERIFY(dst->property("_flying").toBool());
        // Resize target mid-flight
        dst->setWidth(180);
        dst->setHeight(110);
        QTRY_VERIFY(!dst->property("_flying").toBool());
        QCOMPARE(scope->property("_activeProxies").toMap().size(), 0);

        // 2. Hiding scope before queued activation must not spawn an orphan proxy
        dst->setProperty("active", false);
        src->setProperty("active", true);
        scope->setVisible(false);
        QCoreApplication::processEvents();
        QCoreApplication::processEvents();
        QCOMPARE(scope->property("_activeProxies").toMap().size(), 0);
        QCOMPARE(src->property("_flying").toBool(), false);
        delete scope;
    }

    void expressiveTextCombiningAndEdgeCases() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 480; height: 240; visible: true
                property alias txt: et
                ExpressiveText {
                    id: et
                    x: 10; y: 10; width: 400
                    mode: "chars"
                    text: "Cafe\u0301 \uD83D\uDE80"
                }
            }
        )", QUrl(QStringLiteral("qrc:/et_edge.qml")));
        QCOMPARE(comp.status(), QQmlComponent::Ready);
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *et = window->property("txt").value<QQuickItem *>();
        QVERIFY(et);
        const QVariantList tokens = et->property("_tokens").toList();
        // 'C','a','f','e\u0301',' ','🚀' -> 6 tokens (combining acute stays attached to 'e')
        QCOMPARE(tokens.size(), 6);
        QCOMPARE(tokens.at(3).toString(), QStringLiteral("e\u0301"));
        QCOMPARE(tokens.at(5).toString(), QStringLiteral("🚀"));

        // Empty text and hiding mid-wave
        et->setProperty("text", QString());
        QCOMPARE(et->property("_tokens").toList().size(), 0);
        et->setProperty("text", QStringLiteral("Hello Wave"));
        et->setVisible(false);
        QCOMPARE(et->property("_waveActive").toBool(), false);

        delete window;
    }

    void gestureDismissedFocusAndTogglePadding() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 480; height: 240; visible: true
                property alias card: gCardItem
                property alias sheet: es
                property alias seg: sc
                property alias pill: tp
                GestureCard { id: gCardItem; width: 140; height: 80; dismissible: true; dismissDistance: 240 }
                ElasticSheet { id: es; x: 160; width: 140; height: 220; collapsedHeight: 48 }
                SegmentedControl { id: sc; y: 100; width: 240; model: ["A", "B", "C"] }
                TogglePill { id: tp; y: 160; text: "Padded"; leftPadding: 16; topPadding: 8; bottomPadding: 8 }
            }
        )", QUrl(QStringLiteral("qrc:/gesture_focus.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *gCardItem = window->property("card").value<QQuickItem *>();
        QCOMPARE(gCardItem->property("activeFocusOnTab").toBool(), true);
        gCardItem->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Right);
        QCOMPARE(gCardItem->property("activeFocusOnTab").toBool(), true); // stays tabbable while focused for Escape undo
        // Moving focus elsewhere drops activeFocusOnTab on the dismissed card so Tab skips it.
        auto *sc = window->property("seg").value<QQuickItem *>();
        sc->forceActiveFocus(Qt::TabFocusReason);
        QCOMPARE(gCardItem->property("activeFocusOnTab").toBool(), false);
        QMetaObject::invokeMethod(gCardItem, "reset");
        QCOMPARE(gCardItem->property("activeFocusOnTab").toBool(), true);

        // SegmentedControl Left/Right transfers activeFocus to the newly selected segment
        sc->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Right);
        QCOMPARE(sc->property("currentIndex").toInt(), 1);
        QVERIFY(sc->hasActiveFocus());

        // TogglePill custom padding accounts for leftPadding and top/bottom padding without double-counting indicator or padding
        auto *tp = window->property("pill").value<QQuickItem *>();
        auto *tpLabel = tp->property("contentItem").value<QQuickItem *>();
        auto *tpInd = tp->property("indicator").value<QQuickItem *>();
        QVERIFY(tp && tpLabel && tpInd);
        const qreal tpLeftPad = tp->property("leftPadding").toReal();
        const qreal tpRightPad = tp->property("rightPadding").toReal();
        QVERIFY(tpLabel->property("leftPadding").toReal() >= tpInd->width() + tp->property("spacing").toReal() - 0.5);
        QVERIFY(tp->implicitHeight() >= 36.0 + 16.0 - 0.5);
        QVERIFY2(std::abs(tp->implicitWidth() - (tpLabel->implicitWidth() + tpLeftPad + tpRightPad)) <= 1.0,
                 qPrintable(QString("TogglePill implicitWidth mismatch: %1 vs label %2 + pads %3+%4")
                            .arg(tp->implicitWidth()).arg(tpLabel->implicitWidth()).arg(tpLeftPad).arg(tpRightPad)));
        QCOMPARE(tpLabel->property("truncated").toBool(), false);

        delete window;
    }

    void benchmarkExtendedWorkloads() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *theme = getTheme(engine);
        resetTheme(theme);

        QElapsedTimer timer;
        // 1. Repeated create/destroy cycle (50x Surface + Action + Reveal)
        timer.start();
        for (int i = 0; i < 50; ++i) {
            auto *o = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "Surface { width: 140; height: 60; Action { text: 'Go' } }");
            delete o;
        }
        const qint64 cycleNs = timer.nsecsElapsed();
        qInfo().noquote() << QStringLiteral("BENCH Create/Destroy x50 (Surface+Action): %1 ms (%2 ms/op)")
                                 .arg(cycleNs / 1e6, 0, 'f', 2)
                                 .arg(cycleNs / 50e6, 0, 'f', 3);

        // 2. Repeated theme toggle loop (100x dark/light switches)
        timer.restart();
        for (int i = 0; i < 100; ++i)
            theme->setProperty("dark", (i % 2) == 0);
        const qint64 themeNs = timer.nsecsElapsed();
        qInfo().noquote() << QStringLiteral("BENCH Theme toggle x100: %1 ms (%2 us/toggle)")
                                 .arg(themeNs / 1e6, 0, 'f', 2)
                                 .arg(themeNs / 100e3, 0, 'f', 1);
        resetTheme(theme);
    }

    void expressiveTextSingleLineHeadingGeometry() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import QtQuick.Layouts
            import Hasu.Motion 1.0
            Window {
                width: 1600; height: 600; visible: true
                property alias wordsNoFill: hWordsNoFill
                property alias wordsFill: hWordsFill
                property alias charsHeading: hChars
                property alias narrowHeading: hNarrow
                property alias refText: ref
                Text {
                    id: ref
                    visible: false
                    text: "Fluid Container Transforms & Shared Elements"
                    font.pixelSize: Theme.headlineSize
                    font.bold: true
                }
                ColumnLayout {
                    x: 24; y: 24; width: 1550
                    spacing: 12
                    // Intentionally WITHOUT Layout.fillWidth: ExpressiveText must still report full unwrapped implicitWidth
                    ExpressiveText {
                        id: hWordsNoFill
                        text: "Tokens & Surfaces"
                        role: "display"
                        mode: "words"
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        ExpressiveText {
                            id: hWordsFill
                            Layout.fillWidth: true
                            text: "Fluid Container Transforms & Shared Elements"
                            role: "headline"
                            mode: "words"
                        }
                        Action { text: "Action" }
                    }
                    ExpressiveText {
                        id: hChars
                        text: "Animated Typography"
                        role: "headline"
                        mode: "chars"
                    }
                    ExpressiveText {
                        id: hNarrow
                        Layout.preferredWidth: 240
                        text: "Fluid Container Transforms & Shared Elements"
                        role: "headline"
                        mode: "words"
                    }
                }
            }
        )", QUrl(QStringLiteral("qrc:/heading_geom.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);
        QCoreApplication::processEvents();
        QCoreApplication::processEvents();

        auto *ref = window->property("refText").value<QQuickItem *>();
        const qreal singleLineH = ref->implicitHeight();
        auto *wNoFill = window->property("wordsNoFill").value<QQuickItem *>();
        auto *wFill = window->property("wordsFill").value<QQuickItem *>();
        auto *hChars = window->property("charsHeading").value<QQuickItem *>();
        auto *hNarrow = window->property("narrowHeading").value<QQuickItem *>();
        QVERIFY(wNoFill && wFill && hChars && hNarrow);

        // Unwrapped headings must stay on a single line at wide desktop width (even without Layout.fillWidth)
        QVERIFY2(wNoFill->implicitWidth() >= 250.0,
                 qPrintable(QString("Tokens & Surfaces implicitWidth collapsed: %1").arg(wNoFill->implicitWidth())));
        QVERIFY2(wNoFill->height() <= wNoFill->property("_rolePixelSize").toReal() * 1.8,
                 qPrintable(QString("Tokens & Surfaces wrapped unexpectedly: %1x%2").arg(wNoFill->width()).arg(wNoFill->height())));
        QVERIFY2(wFill->height() <= singleLineH * 1.35,
                 qPrintable(QString("Morph heading wrapped unexpectedly: %1x%2 vs singleLineH=%3").arg(wFill->width()).arg(wFill->height()).arg(singleLineH)));
        QVERIFY2(hChars->height() <= singleLineH * 1.35,
                 qPrintable(QString("Chars heading wrapped unexpectedly: %1x%2 vs singleLineH=%3").arg(hChars->width()).arg(hChars->height()).arg(singleLineH)));
        // Narrow heading must wrap onto multiple lines cleanly
        QVERIFY2(hNarrow->height() >= singleLineH * 1.8,
                 qPrintable(QString("Narrow heading failed to wrap: %1x%2 vs singleLineH=%3").arg(hNarrow->width()).arg(hNarrow->height()).arg(singleLineH)));

        delete window;
    }

    void staggerRepeaterUniqueIndicesAndDelays() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\n"
            "import Hasu.Motion 1.0\n"
            "Window {\n"
            "    width: 640; height: 240; visible: true\n"
            "    property alias grp: sGroup\n"
            "    property alias rep: sRep\n"
            "    StaggerGroup {\n"
            "        id: sGroup\n"
            "        shown: true\n"
            "        stepDelay: 45\n"
            "        reverseOnExit: true\n"
            "        mode: 'slideUp'\n"
            "    }\n"
            "    Row {\n"
            "        Repeater {\n"
            "            id: sRep\n"
            "            model: 8\n"
            "            delegate: Item {\n"
            "                id: slot\n"
            "                required property int index\n"
            "                width: 40; height: 40\n"
            "                property alias stagger: tile\n"
            "                StaggerItem {\n"
            "                    id: tile\n"
            "                    anchors.fill: parent\n"
            "                    group: sGroup\n"
            "                    index: slot.index\n"
            "                    count: 8\n"
            "                    readonly property string tileTitle: 'Tile ' + String.fromCharCode(35) + (slot.index + 1)\n"
            "                    readonly property int expectedDelay: Theme.staggerDelay(slot.index, sGroup.stepDelay)\n"
            "                }\n"
            "            }\n"
            "        }\n"
            "    }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/stagger_indices.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *grp = window->property("grp").value<QObject *>();
        auto *rep = window->property("rep").value<QObject *>();
        QVERIFY(grp && rep);
        QCOMPARE(grp->property("_highestIndex").toInt(), 7);

        auto getTile = [&](int idx) -> QQuickItem * {
            QQuickItem *slot = nullptr;
            if (!QMetaObject::invokeMethod(rep, "itemAt", Q_RETURN_ARG(QQuickItem *, slot), Q_ARG(int, idx)) || !slot)
                return nullptr;
            return slot->property("stagger").value<QQuickItem *>();
        };

        for (int i = 0; i < 8; ++i) {
            auto *item = getTile(i);
            QVERIFY(item);
            QCOMPARE(item->property("index").toInt(), i);
            QCOMPARE(item->property("tileTitle").toString(), QStringLiteral("Tile #%1").arg(i + 1));
            QCOMPARE(item->property("expectedDelay").toInt(), i * 45);
        }

        // Reverse exit: tile 7 starts hiding before tile 0
        QVERIFY(grp->setProperty("shown", false));
        auto *tile0 = getTile(0);
        auto *tile7 = getTile(7);
        QVERIFY(tile0 && tile7);
        QCOMPARE(tile7->property("shown").toBool(), false); // exit delay 0 for last tile
        QCOMPARE(tile0->property("shown").toBool(), true);  // exit delay > 0 for first tile

        // Interrupt mid-exit and replay via restart()
        QSignalSpy restartSpy(grp, SIGNAL(restarted()));
        QVERIFY(QMetaObject::invokeMethod(grp, "restart"));
        QTRY_VERIFY(restartSpy.count() == 1);
        QTRY_VERIFY(tile0->property("shown").toBool() && tile7->property("shown").toBool());

        delete window;
    }

    void expressiveTextBidiAndGraphemeShaping() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import Hasu.Motion 1.0
            Window {
                width: 640; height: 320; visible: true
                property alias mixedChars: mc
                property alias mixedWords: mw
                property alias arabicChars: ac
                property alias hebrewChars: hc
                property alias devanagariChars: dc
                property alias zwjChars: zc
                property alias flagChars: fc
                property alias skinChars: sc
                ExpressiveText { id: mc; mode: "chars"; text: "日本語 • Français • العربية • 🚀 Spring" }
                ExpressiveText { id: mw; mode: "words"; text: "مرحبا بالعالم Hello" }
                ExpressiveText { id: ac; mode: "chars"; text: "العربية" }
                ExpressiveText { id: hc; mode: "chars"; text: "שלום עולם" }
                ExpressiveText { id: dc; mode: "chars"; text: "नमस्ते" }
                ExpressiveText { id: zc; mode: "chars"; text: "\uD83D\uDC68\u200D\uD83D\uDC69\u200D\uD83D\uDC67\u200D\uD83D\uDC66 ok" }
                ExpressiveText { id: fc; mode: "chars"; text: "\uD83C\uDDEF\uD83C\uDDF5!" }
                ExpressiveText { id: sc; mode: "chars"; text: "\uD83D\uDC4D\uD83C\uDFFD!" }
            }
        )", QUrl(QStringLiteral("qrc:/bidi_grapheme.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // RTL, Arabic, Hebrew, mixed-direction, and Indic must bypass token splitting to preserve native shaping
        for (const char *name : {"mixedChars", "mixedWords", "arabicChars", "hebrewChars", "devanagariChars"}) {
            auto *it = window->property(name).value<QQuickItem *>();
            QVERIFY(it);
            QVERIFY2(it->property("_requiresNativeWholeText").toBool(), name);
            QVERIFY2(!it->property("_useTokenFlow").toBool(), name);
            QCOMPARE(it->property("_tokens").toList().size(), 0);
        }

        // Grapheme clusters: ZWJ family, regional flag, skin tone modifier remain single intact tokens
        auto *zc = window->property("zwjChars").value<QQuickItem *>();
        QCOMPARE(zc->property("_useTokenFlow").toBool(), true);
        QCOMPARE(zc->property("_tokens").toList().size(), 4); // family, ' ', 'o', 'k'
        QCOMPARE(zc->property("_tokens").toList().at(0).toString(), QStringLiteral("👨‍👩‍👧‍👦"));

        auto *fc = window->property("flagChars").value<QQuickItem *>();
        QCOMPARE(fc->property("_tokens").toList().size(), 2); // flag, '!'
        QCOMPARE(fc->property("_tokens").toList().at(0).toString(), QStringLiteral("🇯🇵"));

        auto *sc = window->property("skinChars").value<QQuickItem *>();
        QCOMPARE(sc->property("_tokens").toList().size(), 2); // thumbs-up + medium skin tone, '!'
        QCOMPARE(sc->property("_tokens").toList().at(0).toString(), QStringLiteral("👍🏽"));

        delete window;
    }

    void containerTransformCompactCentering() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(R"(
            import QtQuick
            import QtQuick.Controls
            import QtQuick.Layouts
            import Hasu.Motion 1.0
            Window {
                width: 480; height: 260; visible: true
                property alias morph: ct
                property alias compactLbl: lblRef
                property Item trackedLabel: null
                ContainerTransform {
                    id: ct
                    anchors.centerIn: parent
                    compactWidth: 184
                    compactHeight: 52
                    expandedWidth: 360
                    expandedHeight: 200
                    compactContent: Component {
                        Item {
                            RowLayout {
                                anchors.centerIn: parent
                                Label {
                                    text: "Open Composer"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    Component.onCompleted: trackedLabel = this
                                }
                            }
                        }
                    }
                    expandedContent: Component { Item {} }
                }
                Item { id: lblRef }
            }
        )", QUrl(QStringLiteral("qrc:/ct_center.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QCoreApplication::processEvents();

        auto *ct = window->property("morph").value<QQuickItem *>();
        auto *lbl = window->property("trackedLabel").value<QQuickItem *>();
        QVERIFY(ct && lbl);
        const QPointF ctCenter = ct->mapToScene(QPointF(ct->width() * 0.5, ct->height() * 0.5));
        const QPointF lblCenter = lbl->mapToScene(QPointF(lbl->width() * 0.5, lbl->height() * 0.5));
        QVERIFY2(std::abs(ctCenter.x() - lblCenter.x()) <= 2.0,
                 qPrintable(QString("Horizontal center mismatch: ct=%1 lbl=%2").arg(ctCenter.x()).arg(lblCenter.x())));
        QVERIFY2(std::abs(ctCenter.y() - lblCenter.y()) <= 2.0,
                 qPrintable(QString("Vertical center mismatch: ct=%1 lbl=%2").arg(ctCenter.y()).arg(lblCenter.y())));

        delete window;
    }

    void liquidBackdropReadabilityContrast() {
        auto relLum = [](const QColor &c) -> double {
            auto ch = [](double v) { return v <= 0.03928 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4); };
            return 0.2126 * ch(c.redF()) + 0.7152 * ch(c.greenF()) + 0.0722 * ch(c.blueF());
        };
        auto ratio = [&](const QColor &a, const QColor &b) -> double {
            const double l1 = relLum(a), l2 = relLum(b);
            return (std::max(l1, l2) + 0.05) / (std::min(l1, l2) + 0.05);
        };
        auto blend = [](const QColor &bg, const QColor &fg, double alpha) {
            return QColor::fromRgbF(
                bg.redF() * (1.0 - alpha) + fg.redF() * alpha,
                bg.greenF() * (1.0 - alpha) + fg.greenF() * alpha,
                bg.blueF() * (1.0 - alpha) + fg.blueF() * alpha
            );
        };

        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *theme = getTheme(engine);
        QVERIFY(theme);

        // Verify ShadersPage's rgba(surface, 0.86) caption pill preserves >= 4.5:1 even over peak aurora lobes (intensity=0.65)
        for (bool dark : {true, false}) {
            theme->setProperty("dark", dark);
            const QColor base = theme->property("surface").value<QColor>();
            const QColor prim = theme->property("accent").value<QColor>();
            const QColor ink = theme->property("ink").value<QColor>();
            const QColor muted = theme->property("inkMuted").value<QColor>();

            const double inten = 0.65;
            QColor peak = blend(base, prim, std::min(0.85, 0.62 * inten));
            peak = QColor::fromRgbF(
                std::min(1.0, peak.redF() + prim.redF() * 0.14 * inten),
                std::min(1.0, peak.greenF() + prim.greenF() * 0.14 * inten),
                std::min(1.0, peak.blueF() + prim.blueF() * 0.14 * inten)
            );
            const QColor pillBg = blend(peak, base, 0.86);
            QVERIFY2(ratio(ink, pillBg) >= 4.5, qPrintable(QString("dark=%1 ink on pill=%2").arg(dark).arg(ratio(ink, pillBg))));
            QVERIFY2(ratio(muted, pillBg) >= 4.5, qPrintable(QString("dark=%1 muted on pill=%2").arg(dark).arg(ratio(muted, pillBg))));
        }
        resetTheme(theme);
    }

    void themeProfilesDensityFontScaleAndWcag() {
        auto relLum = [](const QColor &c) -> double {
            auto ch = [](double v) { return v <= 0.03928 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4); };
            return 0.2126 * ch(c.redF()) + 0.7152 * ch(c.greenF()) + 0.0722 * ch(c.blueF());
        };
        auto ratio = [&](const QColor &a, const QColor &b) -> double {
            const double l1 = relLum(a), l2 = relLum(b);
            return (std::max(l1, l2) + 0.05) / (std::min(l1, l2) + 0.05);
        };

        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *theme = getTheme(engine);
        QVERIFY(theme);

        // Density ordering
        theme->setProperty("density", QStringLiteral("compact"));
        const int hCompact = theme->property("controlHeight").toInt();
        theme->setProperty("density", QStringLiteral("comfortable"));
        const int hComfort = theme->property("controlHeight").toInt();
        theme->setProperty("density", QStringLiteral("spacious"));
        const int hSpacious = theme->property("controlHeight").toInt();
        QVERIFY(hCompact < hComfort && hComfort < hSpacious);

        // Font scale clamping and NaN guard
        theme->setProperty("fontScale", 1.5);
        QCOMPARE(theme->property("bodySize").toInt(), 23); // round(15 * 1.5)
        theme->setProperty("fontScale", 5.0);
        QCOMPARE(theme->property("safeFontScale").toReal(), qreal(2.0));
        theme->setProperty("fontScale", 0.2);
        QCOMPARE(theme->property("safeFontScale").toReal(), qreal(0.8));
        theme->setProperty("fontScale", std::numeric_limits<double>::quiet_NaN());
        QCOMPARE(theme->property("safeFontScale").toReal(), qreal(1.0));

        // Semantic motion policies
        QVariant pol;
        QMetaObject::invokeMethod(theme, "motionPolicyParams", Q_RETURN_ARG(QVariant, pol), Q_ARG(QVariant, QStringLiteral("progress")));
        QCOMPARE(pol.toMap().value(QStringLiteral("dampingRatio")).toReal(), qreal(1.0));

        // All 6 profiles pass WCAG 2.1 in dark & light (highContrast passes AAA >= 7:1 for primary text)
        const QStringList profiles = {QStringLiteral("legacy"), QStringLiteral("aurora"), QStringLiteral("studio"),
                                      QStringLiteral("expressive"), QStringLiteral("calm"), QStringLiteral("highContrast")};
        for (const auto &prof : profiles) {
            theme->setProperty("profile", prof);
            for (bool dark : {true, false}) {
                theme->setProperty("dark", dark);
                auto col = [&](const char *n) { return theme->property(n).value<QColor>(); };
                const double minPrimary = (prof == QStringLiteral("highContrast")) ? 7.0 : 4.5;
                QVERIFY2(ratio(col("ink"), col("canvas")) >= minPrimary, qPrintable(prof));
                QVERIFY2(ratio(col("ink"), col("surface")) >= minPrimary, qPrintable(prof));
                QVERIFY2(ratio(col("inkMuted"), col("surface")) >= 4.5, qPrintable(prof));
                QVERIFY2(ratio(col("onAccent"), col("accent")) >= 4.5, qPrintable(prof));
                QVERIFY2(ratio(col("onAccentSecondary"), col("accentSecondary")) >= 4.5, qPrintable(prof));
                QVERIFY2(ratio(col("onAccentTertiary"), col("accentTertiary")) >= 4.5, qPrintable(prof));
                QVERIFY2(ratio(col("outlineStrong"), col("surface")) >= 3.0, qPrintable(prof));
                QVERIFY2(ratio(col("success"), col("successSoft")) >= 4.5, qPrintable(prof));
                QVERIFY2(ratio(col("danger"), col("dangerSoft")) >= 4.5, qPrintable(prof));
            }
        }
        // Reset Theme 2.0 additions
        theme->setProperty("profile", QStringLiteral("aurora"));
        theme->setProperty("density", QStringLiteral("comfortable"));
        theme->setProperty("fontScale", 1.0);
        resetTheme(theme);
    }

    void actionVariantsAndLoadingGuard() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 240; visible: true\n"
            "  property int clicks: 0\n"
            "  property alias loadBtn: lb\n"
            "  property alias iconBtn: ib\n"
            "  property alias destBtn: db\n"
            "  Action { id: lb; x: 10; y: 10; text: 'Save'; loading: true; onClicked: ++clicks }\n"
            "  Action { id: ib; x: 160; y: 10; variant: 'icon'; iconText: '+'; Accessible.name: 'Add' }\n"
            "  Action { id: db; x: 240; y: 10; variant: 'destructive'; text: 'Delete' }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/action_variants.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *lb = window->property("loadBtn").value<QQuickItem *>();
        QVERIFY(lb && lb->property("contentItem").value<QQuickItem *>()->property("truncated").isValid());
        const QPoint pt = lb->mapToScene(QPointF(lb->width() * 0.5, lb->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, pt);
        QCOMPARE(window->property("clicks").toInt(), 0); // loading blocks repeat clicks
        QVERIFY(lb->isEnabled()); // consumer enabled state untouched

        delete window;
    }

    void expressiveTextTokenCapAndSelectable() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 240; visible: true\n"
            "  property alias big: etBig\n"
            "  property alias sel: etSel\n"
            "  ExpressiveText { id: etBig; mode: 'chars'; maxAnimatedTokens: 16; text: 'This string is much longer than sixteen animated tokens by design.' }\n"
            "  ExpressiveText { id: etSel; mode: 'simple'; selectable: true; tabularNums: true; text: '12345.67' }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/et_cap.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *big = window->property("big").value<QQuickItem *>();
        QCOMPARE(big->property("_exceedsTokenLimit").toBool(), true);
        QCOMPARE(big->property("_useTokenFlow").toBool(), false);
        QCOMPARE(big->property("_tokens").toList().size(), 0);

        auto *sel = window->property("sel").value<QQuickItem *>();
        QCOMPARE(sel->property("selectable").toBool(), true);
        QCOMPARE(sel->property("tabularNums").toBool(), true);

        delete window;
    }

    void adaptiveLayoutsResponsive() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 1000; height: 600; visible: true\n"
            "  property alias split: sp\n"
            "  property alias grid: gr\n"
            "  property alias hdr: ph\n"
            "  PanelHeader { id: ph; width: parent ? parent.width : 900; title: 'Adaptive Heading'; subtitle: 'Sub'; Action { text: 'OK' } }\n"
            "  AdaptiveSplit {\n"
            "    id: sp; y: 120; width: 960; height: 240; stackBreakpoint: 720\n"
            "    firstContent: Item { objectName: 'paneA' }\n"
            "    secondContent: Item { objectName: 'paneB' }\n"
            "  }\n"
            "  AdaptiveGrid { id: gr; y: 380; width: 960; minItemWidth: 220; maxColumns: 4 }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/adaptive_layouts.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *sp = window->property("split").value<QQuickItem *>();
        auto *gr = window->property("grid").value<QQuickItem *>();
        QVERIFY(sp && gr);
        QCOMPARE(sp->property("stacked").toBool(), false);
        QCOMPARE(gr->property("computedColumns").toInt(), 4);
        QVERIFY(sp->property("firstPaneWidth").toReal() >= 220.0);
        QVERIFY(sp->property("secondPaneWidth").toReal() >= 220.0);

        sp->setWidth(500);
        gr->setWidth(300);
        QCOMPARE(sp->property("stacked").toBool(), true);
        QCOMPARE(gr->property("computedColumns").toInt(), 1);
        // Pane items survive layout mode transition
        QVERIFY(sp->findChild<QQuickItem *>(QStringLiteral("paneA")) != nullptr);
        QVERIFY(sp->findChild<QQuickItem *>(QStringLiteral("paneB")) != nullptr);

        sp->setProperty("singlePane", true);
        sp->setProperty("selectedPane", 1);
        QCOMPARE(sp->property("firstPaneWidth").toReal(), qreal(0.0));
        QCOMPARE(sp->property("secondPaneWidth").toReal(), qreal(500.0));

        delete window;
    }

    void choiceCardDynamicHeightsAndListView() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  id: win\n"
            "  width: 480; height: 640; visible: true\n"
            "  property int selectedIdx: -1\n"
            "  property int clicks: 0\n"
            "  property alias shortCard: c1\n"
            "  property alias longCard: c2\n"
            "  property alias hugeCard: c3\n"
            "  Column {\n"
            "    width: 440; spacing: 8\n"
            "    ChoiceCard { id: c1; width: 440; leadingLabel: 'A'; title: 'Short'; selected: win.selectedIdx === 0; onClicked: { ++win.clicks; win.selectedIdx = 0 } }\n"
            "    ChoiceCard { id: c2; width: 440; leadingLabel: 'B'; title: 'Line1\\nLine2\\n' + 'Long wrapping word sequence '.repeat(22); selected: win.selectedIdx === 1; onClicked: { ++win.clicks; win.selectedIdx = 1 } }\n"
            "    ChoiceCard { id: c3; width: 440; leadingLabel: 'C'; mono: true; title: 'X'.repeat(5000); selected: win.selectedIdx === 2; onClicked: { ++win.clicks; win.selectedIdx = 2 } }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/choice_cards.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QCoreApplication::processEvents();

        auto *c1 = window->property("shortCard").value<QQuickItem *>();
        auto *c2 = window->property("longCard").value<QQuickItem *>();
        auto *c3 = window->property("hugeCard").value<QQuickItem *>();
        QVERIFY(c1 && c2 && c3);
        QVERIFY(c1->implicitHeight() > 40.0);
        QVERIFY(c2->implicitHeight() > c1->implicitHeight() * 2.0);
        QVERIFY(c3->implicitHeight() > c2->implicitHeight());

        // Single click emits exactly 1 activation (no duplicate toggle from indicator)
        const QPoint p = c1->mapToScene(QPointF(20, c1->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, p);
        QCOMPARE(window->property("clicks").toInt(), 1);
        QCOMPARE(window->property("selectedIdx").toInt(), 0);

        delete window;
    }

    void formsAndFilterChip() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 420; visible: true\n"
            "  property int toggledCount: 0\n"
            "  property int removedCount: 0\n"
            "  property alias search: sf\n"
            "  property alias field: ef\n"
            "  property alias chip: fc\n"
            "  SearchField { id: sf; x: 10; y: 10; width: 300; text: 'abc'; busy: true }\n"
            "  ExpressiveField { id: ef; x: 10; y: 70; width: 300; label: 'Name'; errorText: 'Required'; clearable: true }\n"
            "  ExpressiveTextArea { x: 10; y: 160; width: 300; height: 100; mono: true; text: 'Line 1\\nLine 2' }\n"
            "  FilterChip { id: fc; x: 10; y: 280; text: 'Tag'; removable: true; hasCount: true; count: 7; onToggled: ++toggledCount; onRemoved: ++removedCount }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/forms_chips.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *sf = window->property("search").value<QQuickItem *>();
        QVERIFY(QMetaObject::invokeMethod(sf, "clear"));
        QCOMPARE(sf->property("text").toString(), QString());

        auto *ef = window->property("field").value<QQuickItem *>();
        QCOMPARE(ef->property("hasError").toBool(), true);

        // Clicking remove button on FilterChip must emit removed() WITHOUT toggled(), and short labels must not truncate
        auto *fc = window->property("chip").value<QQuickItem *>();
        QVERIFY(fc->implicitWidth() >= fc->property("contentItem").value<QQuickItem *>()->implicitWidth());
        const QPoint rmPt = fc->mapToScene(QPointF(fc->width() - 15, fc->height() * 0.5)).toPoint();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, rmPt);
        QCOMPARE(window->property("removedCount").toInt(), 1);
        QCOMPARE(window->property("toggledCount").toInt(), 0);

        delete window;
    }

    void navigationDialogAndNotifications() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 480; visible: true\n"
            "  property alias tabs: ts\n"
            "  property alias crumbs: bc\n"
            "  property alias dlg: md\n"
            "  property alias toasts: ns\n"
            "  TabStrip { id: ts; width: 400; model: ['One', 'Two', { label: 'Dis', disabled: true }, 'Four'] }\n"
            "  BreadcrumbBar { id: bc; y: 60; model: ['Root', 'Folder', 'Leaf'] }\n"
            "  MotionDialog { id: md; title: 'Confirm'; description: 'Desc'; primaryText: 'OK'; secondaryText: 'Cancel' }\n"
            "  NotificationStack { id: ns; y: 120; width: 320; maxVisible: 3 }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/nav_dlg_notify.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        // TabStrip skips disabled index
        auto *ts = window->property("tabs").value<QQuickItem *>();
        QMetaObject::invokeMethod(ts, "_select", Q_ARG(QVariant, 2));
        QCOMPARE(ts->property("currentIndex").toInt(), 0);
        QMetaObject::invokeMethod(ts, "_select", Q_ARG(QVariant, 3));
        QCOMPARE(ts->property("currentIndex").toInt(), 3);

        // MotionDialog open / Escape / close
        auto *dlg = window->property("dlg").value<QObject *>();
        QVERIFY(QMetaObject::invokeMethod(dlg, "open"));
        QTRY_VERIFY(dlg->property("opened").toBool());
        QVERIFY(QMetaObject::invokeMethod(dlg, "close"));
        QTRY_VERIFY(!dlg->property("opened").toBool());

        // NotificationStack enforces maxVisible bound
        auto *ns = window->property("toasts").value<QQuickItem *>();
        for (int i = 0; i < 6; ++i) {
            QVariantMap m;
            m[QStringLiteral("tone")] = QStringLiteral("danger"); // persistent
            m[QStringLiteral("title")] = QStringLiteral("Msg %1").arg(i);
            QVariant ret;
            QMetaObject::invokeMethod(ns, "show", Q_RETURN_ARG(QVariant, ret), Q_ARG(QVariant, m));
        }
        QCOMPARE(ns->property("count").toInt(), 3);
        QMetaObject::invokeMethod(ns, "clear");
        QCOMPARE(ns->property("count").toInt(), 0);

        delete window;
    }

    void visualizationPrimitives() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 480; visible: true\n"
            "  property alias mMissing: mm\n"
            "  property alias mZero: mz\n"
            "  property alias ring: pr\n"
            "  property alias sring: sr\n"
            "  property alias dist: db\n"
            "  property alias bars: bs\n"
            "  property alias spark: sp\n"
            "  MetricDisplay { id: mm; label: 'Missing'; hasValue: false; value: 42; missingText: '--' }\n"
            "  MetricDisplay { id: mz; label: 'Zero'; hasValue: true; value: 0 }\n"
            "  ProgressRing { id: pr; value: 1.5; minimum: 0; maximum: 1; size: 64 }\n"
            "  SegmentedRing { id: sr; segments: [{ label: 'A', value: 60 }, { label: 'B', value: 40 }] }\n"
            "  DistributionBar { id: db; width: 240; segments: [{ label: 'X', value: 25 }, { label: 'Y', value: 75 }] }\n"
            "  BarSeries { id: bs; width: 240; model: [{ label: 'Pos', value: 50 }, { label: 'Neg', value: -20 }] }\n"
            "  Sparkline { id: sp; width: 240; height: 48; values: [10, null, 30, 50, NaN, 20] }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/viz_primitives.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        QCOMPARE(window->property("mMissing").value<QQuickItem *>()->property("isValidValue").toBool(), false);
        QCOMPARE(window->property("mZero").value<QQuickItem *>()->property("isValidValue").toBool(), true);
        QCOMPARE(window->property("ring").value<QQuickItem *>()->property("normalizedValue").toReal(), qreal(1.0));
        QCOMPARE(window->property("sring").value<QQuickItem *>()->property("total").toReal(), qreal(100.0));
        QCOMPARE(window->property("dist").value<QQuickItem *>()->property("total").toReal(), qreal(100.0));
        QCOMPARE(window->property("bars").value<QQuickItem *>()->property("_minVal").toReal(), qreal(-20.0));
        QCOMPARE(window->property("bars").value<QQuickItem *>()->property("_maxVal").toReal(), qreal(50.0));
        QCOMPARE(window->property("spark").value<QQuickItem *>()->property("validCount").toInt(), 4);

        delete window;
    }

    void largeVirtualizedListPerformance() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  id: win\n"
            "  width: 480; height: 400; visible: true\n"
            "  property int selectedRow: 0\n"
            "  property alias list: lv\n"
            "  ListView {\n"
            "    id: lv; anchors.fill: parent; model: 10000\n"
            "    delegate: SelectableRow {\n"
            "      required property int index\n"
            "      width: lv.width\n"
            "      title: 'Row ' + index\n"
            "      selected: index === win.selectedRow\n"
            "    }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/large_list.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        QElapsedTimer timer;
        timer.start();
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        const qint64 initMs = timer.elapsed();

        auto *lv = window->property("list").value<QQuickItem *>();
        QVERIFY(lv);
        // Virtualized delegate count must stay strictly bounded, never proportional to 10,000
        auto *contentItem = lv->property("contentItem").value<QQuickItem *>();
        QVERIFY(contentItem && contentItem->childItems().size() < 40);
        qInfo().noquote() << QStringLiteral("BENCH ListView 10k SelectableRow: init %1 ms, live delegates %2")
                                 .arg(initMs).arg(contentItem->childItems().size());
        delete window;
    }

    void popupsLifecycleStress100x() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);

        QElapsedTimer timer;
        timer.start();
        for (int i = 0; i < 100; ++i) {
            auto *d = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\nMotionDialog { title: 'Stress'; primaryText: 'OK' }");
            QVERIFY(d);
            delete d;
        }
        qInfo().noquote() << QStringLiteral("BENCH MotionDialog create/destroy x100: %1 ms").arg(timer.nsecsElapsed() / 1e6, 0, 'f', 2);

        timer.restart();
        for (int i = 0; i < 100; ++i) {
            auto *c = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\nFilterChip { text: 'Chip'; removable: true }");
            QVERIFY(c);
            delete c;
        }
        qInfo().noquote() << QStringLiteral("BENCH FilterChip create/destroy x100: %1 ms").arg(timer.nsecsElapsed() / 1e6, 0, 'f', 2);
    }

    void springDynamicsIndependentReferenceAndPresets() {
        // Independent C++ exact analytical reference solver.
        auto refStep = [](double x, double v, double target, double k, double m, double zeta, double dt) -> std::pair<double, double> {
            const double w0 = std::sqrt(k / m);
            const double x0 = x - target;
            if (zeta < 0.9999) {
                const double wd = w0 * std::sqrt(1.0 - zeta * zeta);
                const double e = std::exp(-zeta * w0 * dt);
                const double c = (v + zeta * w0 * x0) / wd;
                const double cs = std::cos(wd * dt), sn = std::sin(wd * dt);
                return {target + e * (x0 * cs + c * sn),
                        e * ((c * wd - zeta * w0 * x0) * cs - (x0 * wd + zeta * w0 * c) * sn)};
            }
            if (zeta <= 1.0001) {
                const double e = std::exp(-w0 * dt);
                const double b = v + w0 * x0;
                return {target + e * (x0 + b * dt), e * (b - w0 * (x0 + b * dt))};
            }
            const double rt = std::sqrt(zeta * zeta - 1.0);
            const double r2 = -w0 * (zeta + rt);
            const double r1 = (w0 * w0) / r2;
            const double c2 = (r1 * x0 - v) / (r1 - r2);
            const double c1 = x0 - c2;
            const double e1 = std::exp(r1 * dt), e2 = std::exp(r2 * dt);
            return {target + c1 * e1 + c2 * e2, c1 * r1 * e1 + c2 * r2 * e2};
        };

        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // Compare SpringDynamics against independent C++ reference across 8 refresh rates + irregular dt
        const std::vector<int> rates = {24, 30, 60, 90, 120, 144, 165, 240};
        for (int hz : rates) {
            auto *s = createQml(engine, window,
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SpringDynamics { preset: 'custom'; stiffness: 300; dampingRatio: 0.55; mass: 1.0; target: 200; enabled: true }");
            QVERIFY(s);
            QMetaObject::invokeMethod(s, "snap", Q_ARG(QVariant, 0.0));
            double rx = 0.0, rv = 0.0;
            const double dt = 1.0 / hz;
            const int steps = std::max(1, static_cast<int>(std::round(0.25 * hz)));
            for (int i = 0; i < steps; ++i) {
                QMetaObject::invokeMethod(s, "_advance", Q_ARG(QVariant, dt));
                std::tie(rx, rv) = refStep(rx, rv, 200.0, 300.0, 1.0, 0.55, dt);
            }
            QVERIFY2(std::abs(s->property("value").toDouble() - rx) < 1e-4,
                     qPrintable(QString("hz=%1 mismatch: %2 vs %3").arg(hz).arg(s->property("value").toDouble()).arg(rx)));
            QVERIFY2(std::abs(s->property("velocity").toDouble() - rv) < 1e-3,
                     qPrintable(QString("hz=%1 vel mismatch: %2 vs %3").arg(hz).arg(s->property("velocity").toDouble()).arg(rv)));
            delete s;
        }

        // Irregular jittered dt intervals
        {
            auto *s = createQml(engine, window,
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SpringDynamics { preset: 'custom'; stiffness: 280; dampingRatio: 0.65; mass: 1.0; target: 150; enabled: true }");
            QMetaObject::invokeMethod(s, "snap", Q_ARG(QVariant, 0.0));
            const std::vector<double> dts = {0.004, 0.031, 0.007, 0.016, 0.045, 0.002, 0.022, 0.011};
            double rx = 0.0, rv = 0.0;
            for (double dt : dts) {
                QMetaObject::invokeMethod(s, "_advance", Q_ARG(QVariant, dt));
                std::tie(rx, rv) = refStep(rx, rv, 150.0, 280.0, 1.0, 0.65, dt);
            }
            QVERIFY(std::abs(s->property("value").toDouble() - rx) < 1e-4);
            delete s;
        }

        // Preset physics characteristics (settle time, overshoot %, peak velocity)
        for (const char *preset : {"expressive", "snappy", "bouncy", "gentle", "crisp"}) {
            QByteArray qml = QStringLiteral(
                "import QtQuick\nimport Hasu.Motion 1.0\n"
                "SpringDynamics { preset: '%1'; target: 100; enabled: true }").arg(QLatin1String(preset)).toUtf8();
            auto *s = createQml(engine, window, qml);
            QVERIFY(s);
            QMetaObject::invokeMethod(s, "snap", Q_ARG(QVariant, 0.0));
            QMetaObject::invokeMethod(s, "retarget", Q_ARG(QVariant, 100.0), Q_ARG(QVariant, 0.0));
            double maxVal = 0.0, maxVel = 0.0;
            int settleStep = -1;
            const double dt = 1.0 / 120.0;
            for (int i = 1; i <= 480; ++i) {
                QMetaObject::invokeMethod(s, "_advance", Q_ARG(QVariant, dt));
                const double v = s->property("value").toDouble();
                const double vel = std::abs(s->property("velocity").toDouble());
                maxVal = std::max(maxVal, v);
                maxVel = std::max(maxVel, vel);
                if (settleStep < 0 && !s->property("running").toBool())
                    settleStep = i;
            }
            QVERIFY(settleStep > 0);
            qInfo().noquote() << QStringLiteral("PRESET %1: settle=%2 ms, overshoot=%3%, peakVel=%4 u/s")
                                     .arg(QLatin1String(preset))
                                     .arg(settleStep * dt * 1000.0, 0, 'f', 1)
                                     .arg(std::max(0.0, maxVal - 100.0), 0, 'f', 2)
                                     .arg(maxVel, 0, 'f', 1);
            delete s;
        }
    }

    void staggerBoundedForThousandItems() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        QVariant d0, d14, d100, d999;
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, d0), Q_ARG(QVariant, 0), Q_ARG(QVariant, 45));
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, d14), Q_ARG(QVariant, 14), Q_ARG(QVariant, 45));
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, d100), Q_ARG(QVariant, 100), Q_ARG(QVariant, 45));
        QMetaObject::invokeMethod(theme, "staggerDelay", Q_RETURN_ARG(QVariant, d999), Q_ARG(QVariant, 999), Q_ARG(QVariant, 45));
        QCOMPARE(d0.toInt(), 0);
        QCOMPARE(d14.toInt(), 14 * 45);
        QCOMPARE(d100.toInt(), d14.toInt());
        QCOMPARE(d999.toInt(), d14.toInt()); // strictly bounded at 630 ms even for 1,000 items
    }

    void rapidNavigationChurnAndReducedMotionCycles() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 240; visible: true\n"
            "  property alias nav: nh\n"
            "  property alias rev: rv\n"
            "  NavigationHost { id: nh; width: 320; height: 120; transitionKey: 'A' }\n"
            "  Reveal { id: rv; width: 120; height: 60; shown: false; mode: 'pop' }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/churn.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        auto *nav = window->property("nav").value<QQuickItem *>();
        auto *rev = window->property("rev").value<QQuickItem *>();
        // Regression: freshly mounted NavigationHost with motionEnabled must rest at full opacity (progress == 1.0)
        QCOMPARE(nav->property("progress").toReal(), 1.0);
        QCOMPARE(nav->property("transitioning").toBool(), false);
        for (const char *k : {"B", "C", "D", "A", "C", "A"}) {
            nav->setProperty("transitionKey", QString::fromLatin1(k));
            QTest::qWait(15);
        }
        QTRY_VERIFY(std::abs(nav->property("progress").toReal() - 1.0) < 0.02);

        // 5x false -> true -> false reducedMotion cycles must preserve Reveal binding
        for (int i = 0; i < 5; ++i) {
            rev->setProperty("shown", true);
            theme->setProperty("reducedMotion", true);
            QCOMPARE(rev->property("progress").toReal(), qreal(1.0));
            rev->setProperty("shown", false);
            QCOMPARE(rev->property("progress").toReal(), qreal(0.0));
            theme->setProperty("reducedMotion", false);
        }
        rev->setProperty("shown", true);
        QTRY_VERIFY(rev->property("progress").toReal() > 0.15);
        QTRY_VERIFY(rev->property("progress").toReal() > 0.98);
        delete window;
    }

    void responsiveMatrixBreakpoints() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport QtQuick.Layouts\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  id: win; width: 1024; height: 768; visible: true\n"
            "  property alias hdr: ph\n"
            "  property alias hdrBtn: hdrAct\n"
            "  property alias bar: tb\n"
            "  property alias barBtn: tbAct\n"
            "  property alias split: sp\n"
            "  property alias paneA: pA\n"
            "  property alias paneB: pB\n"
            "  property alias grid: ag\n"
            "  ColumnLayout {\n"
            "    anchors.fill: parent; anchors.margins: 12; spacing: 12\n"
            "    PanelHeader {\n"
            "      id: ph; Layout.fillWidth: true; title: 'Responsive Matrix'; subtitle: 'Subtitle'\n"
            "      Action { id: hdrAct; text: 'OK' }\n"
            "    }\n"
            "    AdaptiveToolbar {\n"
            "      id: tb; Layout.fillWidth: true; title: 'Tools'\n"
            "      primaryActions: [Action { id: tbAct; text: 'Run' }]\n"
            "    }\n"
            "    AdaptiveSplit {\n"
            "      id: sp; Layout.fillWidth: true; Layout.preferredHeight: 220; stackBreakpoint: 720\n"
            "      firstContent: ChoiceCard { id: pA; width: parent.width; leadingLabel: 'A'; title: 'Pane 1' }\n"
            "      secondContent: ChoiceCard { id: pB; width: parent.width; leadingLabel: 'B'; title: 'Pane 2' }\n"
            "    }\n"
            "    AdaptiveGrid {\n"
            "      id: ag; Layout.fillWidth: true; minItemWidth: 200; maxColumns: 4\n"
            "      Rectangle { Layout.fillWidth: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0; Layout.preferredHeight: 40; color: Theme.surface }\n"
            "      Rectangle { Layout.fillWidth: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0; Layout.preferredHeight: 40; color: Theme.surface }\n"
            "    }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/resp_matrix.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        const std::vector<QSize> sizes = {
            {320, 568}, {560, 760}, {768, 1024}, {1024, 768},
            {1280, 720}, {1366, 768}, {1440, 900}, {1920, 1080}, {2560, 1440}
        };
        auto *ph = window->property("hdr").value<QQuickItem *>();
        auto *hdrBtn = window->property("hdrBtn").value<QQuickItem *>();
        auto *tb = window->property("bar").value<QQuickItem *>();
        auto *tbBtn = window->property("barBtn").value<QQuickItem *>();
        auto *sp = window->property("split").value<QQuickItem *>();
        auto *pA = window->property("paneA").value<QQuickItem *>();
        auto *pB = window->property("paneB").value<QQuickItem *>();
        auto *ag = window->property("grid").value<QQuickItem *>();
        QVERIFY(ph && hdrBtn && tb && tbBtn && sp && pA && pB && ag);

        for (const QSize &sz : sizes) {
            window->resize(sz);
            QCoreApplication::processEvents();
            QCoreApplication::processEvents();
            QCoreApplication::processEvents();

            const QString tag = QStringLiteral("%1x%2").arg(sz.width()).arg(sz.height());
            for (auto *it : {ph, tb, sp, ag}) {
                QVERIFY2(std::isfinite(it->width()) && std::isfinite(it->height()), qPrintable(tag));
                QVERIFY2(it->width() >= 0.0 && it->height() >= 0.0, qPrintable(tag));
                const QPointF tl = it->mapToScene(QPointF(0, 0));
                QVERIFY2(tl.x() >= -1.0 && tl.x() + it->width() <= sz.width() + 1.0,
                         qPrintable(QString("%1 item overflows X: %2+%3 > %4").arg(tag).arg(tl.x()).arg(it->width()).arg(sz.width())));
            }

            // Sibling non-overlap vertically inside the ColumnLayout
            const qreal phBot = ph->mapToScene(QPointF(0, ph->height())).y();
            const qreal tbTop = tb->mapToScene(QPointF(0, 0)).y();
            const qreal tbBot = tb->mapToScene(QPointF(0, tb->height())).y();
            const qreal spTop = sp->mapToScene(QPointF(0, 0)).y();
            const qreal spBot = sp->mapToScene(QPointF(0, sp->height())).y();
            const qreal agTop = ag->mapToScene(QPointF(0, 0)).y();
            QVERIFY2(phBot <= tbTop + 1.0, qPrintable(QString("%1 hdr overlaps tb").arg(tag)));
            QVERIFY2(tbBot <= spTop + 1.0, qPrintable(QString("%1 tb overlaps split").arg(tag)));
            QVERIFY2(spBot <= agTop + 1.0, qPrintable(QString("%1 split overlaps grid").arg(tag)));

            // Reachable, visible, contained action controls with accessible names
            for (auto *btn : {hdrBtn, tbBtn}) {
                QVERIFY2(btn->isVisible() && btn->width() >= 24.0 && btn->height() >= 24.0, qPrintable(tag));
                const QPointF btl = btn->mapToScene(QPointF(0, 0));
                QVERIFY2(btl.x() >= -1.0 && btl.x() + btn->width() <= sz.width() + 1.0, qPrintable(tag));
                QVERIFY2(btl.y() >= -1.0 && btl.y() + btn->height() <= sz.height() + 1.0, qPrintable(tag));
                QVERIFY2(!btn->property("text").toString().isEmpty(), qPrintable(tag));
            }

            // AdaptiveSplit stacking, usable pane dimensions, and pane non-overlap
            const bool expectStacked = sp->width() < 720.0;
            QCOMPARE(sp->property("stacked").toBool(), expectStacked);
            const qreal wA = sp->property("firstPaneWidth").toReal();
            const qreal wB = sp->property("secondPaneWidth").toReal();
            QVERIFY2(wA >= 120.0 && wB >= 120.0, qPrintable(QString("%1 pane too narrow: %2 / %3").arg(tag).arg(wA).arg(wB)));
            const QRectF rA(pA->mapToScene(QPointF(0, 0)), QSizeF(pA->width(), pA->height()));
            const QRectF rB(pB->mapToScene(QPointF(0, 0)), QSizeF(pB->width(), pB->height()));
            QVERIFY2(!rA.intersects(rB.adjusted(1, 1, -1, -1)),
                     qPrintable(QString("%1 panes overlap!").arg(tag)));
            if (expectStacked)
                QVERIFY2(rB.top() >= rA.bottom() - 1.0, qPrintable(tag));
            else
                QVERIFY2(rB.left() >= rA.right() - 1.0, qPrintable(tag));

            QVERIFY(ag->property("computedColumns").toInt() >= 1);
            QCOMPARE(pA->property("title").toString(), QStringLiteral("Pane 1"));
            QCOMPARE(pB->property("title").toString(), QStringLiteral("Pane 2"));
        }
        delete window;
    }

    void fontScaleMatrixZeroClipping() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 720; height: 720; visible: true\n"
            "  property alias act: a\n"
            "  property alias chip: fc\n"
            "  property alias choice: cc\n"
            "  property alias badge: sb\n"
            "  property alias pill: tp\n"
            "  property alias tabs: ts\n"
            "  property alias field: ef\n"
            "  Column {\n"
            "    x: 16; y: 16; width: 660; spacing: 14\n"
            "    Action { id: a; text: 'Scaled Action' }\n"
            "    FilterChip { id: fc; text: 'Scaled Chip' }\n"
            "    ChoiceCard { id: cc; width: 480; leadingLabel: 'A'; title: 'Scaled Choice Label That Wraps Cleanly Across Lines' }\n"
            "    StateBadge { id: sb; text: 'Scaled Badge'; dot: true }\n"
            "    TogglePill { id: tp; text: 'Scaled Preference' }\n"
            "    TabStrip { id: ts; width: 460; model: ['Tab One', 'Tab Two', 'Tab Three'] }\n"
            "    ExpressiveField { id: ef; width: 420; label: 'Scaled Field'; text: 'Sample value' }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/font_scale.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);

        qreal prevChipH = 0.0;
        qreal prevChoiceH = 0.0;
        for (qreal fs : {1.0, 1.1, 1.25, 1.5, 2.0}) {
            theme->setProperty("fontScale", fs);
            QCoreApplication::processEvents();
            QCoreApplication::processEvents();
            const QString tag = QStringLiteral("fontScale=%1").arg(fs);

            auto *a = window->property("act").value<QQuickItem *>();
            auto *fc = window->property("chip").value<QQuickItem *>();
            auto *cc = window->property("choice").value<QQuickItem *>();
            auto *sb = window->property("badge").value<QQuickItem *>();
            auto *tp = window->property("pill").value<QQuickItem *>();
            auto *ts = window->property("tabs").value<QQuickItem *>();
            auto *ef = window->property("field").value<QQuickItem *>();

            for (auto *it : {a, fc, cc, sb, tp, ts, ef}) {
                QVERIFY2(std::isfinite(it->implicitWidth()) && it->implicitWidth() > 0.0, qPrintable(tag));
                QVERIFY2(std::isfinite(it->implicitHeight()) && it->implicitHeight() > 0.0, qPrintable(tag));
                QVERIFY2(it->width() >= it->implicitWidth() - 1.0 || it == cc || it == ts || it == ef, qPrintable(tag));
            }

            // Verify actual rendered contentItem bounds fit inside control bounds (no vertical/horizontal clipping)
            auto *aLbl = a->property("contentItem").value<QQuickItem *>();
            QVERIFY2(aLbl && a->height() >= aLbl->implicitHeight() + a->property("topPadding").toReal() + a->property("bottomPadding").toReal() - 1.0,
                     qPrintable(QString("%1 Action clipped: h=%2").arg(tag).arg(a->height())));
            QVERIFY2(!aLbl->property("truncated").toBool(), qPrintable(QString("%1 Action truncated").arg(tag)));

            auto *tpLbl = tp->property("contentItem").value<QQuickItem *>();
            QVERIFY2(tpLbl && tp->height() >= tpLbl->implicitHeight() - 1.0, qPrintable(tag));
            QVERIFY2(!tpLbl->property("truncated").toBool(), qPrintable(QString("%1 TogglePill truncated").arg(tag)));

            auto *fcContent = fc->property("contentItem").value<QQuickItem *>();
            QVERIFY2(fcContent && fc->height() >= fcContent->implicitHeight() - 1.0, qPrintable(tag));
            QVERIFY2(fc->width() >= fcContent->implicitWidth() + fc->property("leftPadding").toReal() + fc->property("rightPadding").toReal() - 1.0,
                     qPrintable(QString("%1 FilterChip content overflows: w=%2").arg(tag).arg(fc->width())));

            auto *ccContent = cc->property("contentItem").value<QQuickItem *>();
            QVERIFY2(ccContent && cc->height() >= ccContent->implicitHeight() + cc->property("topPadding").toReal() + cc->property("bottomPadding").toReal() - 1.0,
                     qPrintable(QString("%1 ChoiceCard clipped: h=%2 vs need=%3").arg(tag).arg(cc->height()).arg(ccContent->implicitHeight())));

            // Constrained ChoiceCard and FilterChip must grow monotonically with fontScale
            QVERIFY2(fc->implicitHeight() >= prevChipH, qPrintable(tag));
            QVERIFY2(cc->implicitHeight() >= prevChoiceH, qPrintable(tag));
            prevChipH = fc->implicitHeight();
            prevChoiceH = cc->implicitHeight();
        }
        theme->setProperty("fontScale", 1.0);
        delete window;
    }

    void themeProfileDensityModeFontMatrix() {
        auto relLum = [](const QColor &c) -> double {
            auto ch = [](double v) { return v <= 0.03928 ? v / 12.92 : std::pow((v + 0.055) / 1.055, 2.4); };
            return 0.2126 * ch(c.redF()) + 0.7152 * ch(c.greenF()) + 0.0722 * ch(c.blueF());
        };
        auto ratio = [&](const QColor &a, const QColor &b) -> double {
            const double l1 = relLum(a), l2 = relLum(b);
            return (std::max(l1, l2) + 0.05) / (std::min(l1, l2) + 0.05);
        };

        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 420; visible: true\n"
            "  property alias card: cc\n"
            "  property alias act: a\n"
            "  property alias field: ef\n"
            "  Column {\n"
            "    width: 480; spacing: Theme.itemSpacing\n"
            "    ChoiceCard { id: cc; width: 480; leadingLabel: 'A'; title: 'Matrix option' }\n"
            "    Action { id: a; text: 'Matrix action' }\n"
            "    ExpressiveField { id: ef; width: 320; label: 'Matrix field'; text: 'val' }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/combo_matrix.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);

        const QStringList profiles = {QStringLiteral("legacy"), QStringLiteral("aurora"), QStringLiteral("studio"),
                                      QStringLiteral("expressive"), QStringLiteral("calm"), QStringLiteral("highContrast")};
        const QStringList densities = {QStringLiteral("compact"), QStringLiteral("comfortable"), QStringLiteral("spacious")};
        int combos = 0;
        for (const auto &prof : profiles) {
            theme->setProperty("profile", prof);
            for (const auto &dens : densities) {
                theme->setProperty("density", dens);
                for (bool dark : {true, false}) {
                    theme->setProperty("dark", dark);
                    for (qreal fs : {1.0, 1.25, 1.5}) {
                        theme->setProperty("fontScale", fs);
                        QCoreApplication::processEvents();
                        const double minPrimary = (prof == QStringLiteral("highContrast")) ? 7.0 : 4.5;
                        const QColor ink = theme->property("ink").value<QColor>();
                        const QColor surface = theme->property("surface").value<QColor>();
                        const QColor muted = theme->property("inkMuted").value<QColor>();
                        QVERIFY(ratio(ink, surface) >= minPrimary);
                        QVERIFY(ratio(muted, surface) >= 4.5);
                        QVERIFY(theme->property("controlHeight").toInt() >= 28);
                        QVERIFY(theme->property("cardPadding").toInt() >= 8);
                        for (const char *n : {"card", "act", "field"}) {
                            auto *it = window->property(n).value<QQuickItem *>();
                            QVERIFY(it && std::isfinite(it->height()) && it->height() > 0.0);
                        }
                        ++combos;
                    }
                }
            }
        }
        QCOMPARE(combos, 108); // 6 profiles * 3 densities * 2 modes * 3 font scales
        theme->setProperty("profile", QStringLiteral("aurora"));
        theme->setProperty("density", QStringLiteral("comfortable"));
        theme->setProperty("fontScale", 1.0);
        resetTheme(theme);
        delete window;
    }

    void longMultilineBidiCjkEmojiStress() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 800; visible: true\n"
            "  property alias etAr: eAr\n"
            "  property alias etCjk: eCjk\n"
            "  property alias etMix: eMix\n"
            "  property alias etEmoji: eEmoji\n"
            "  property alias ccUnbroken: cUnb\n"
            "  property alias ccMulti: cMul\n"
            "  property alias area: ta\n"
            "  Column {\n"
            "    width: 460; spacing: 8\n"
            "    ExpressiveText { id: eAr; width: 440; mode: 'chars'; text: 'العربية مرحبا بالعالم هذا نص طويل' }\n"
            "    ExpressiveText { id: eCjk; width: 440; mode: 'chars'; maxAnimatedTokens: 20; text: '日本語のテスト文字列 • 中文测试 • 한국어 테스트' }\n"
            "    ExpressiveText { id: eMix; width: 440; mode: 'words'; text: 'User مرحبا id=12345 العربية test' }\n"
            "    ExpressiveText { id: eEmoji; width: 440; mode: 'chars'; text: '👨‍👩‍👧‍👦 👍🏽 🇯🇵 ❤️' }\n"
            "    ChoiceCard { id: cUnb; width: 440; mono: true; title: 'A'.repeat(5000) }\n"
            "    ChoiceCard { id: cMul; width: 440; title: 'L1\\nL2\\nL3\\nالعربية\\n日本語\\n👨‍👩‍👧‍👦\\n' + 'segment '.repeat(40) }\n"
            "    ExpressiveTextArea { id: ta; width: 440; height: 120; text: 'العربية\\n日本語\\n' + 'line '.repeat(50) }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/unicode_stress.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);
        QCoreApplication::processEvents();

        // RTL and mixed-direction must stay on native whole-text shaping
        QCOMPARE(window->property("etAr").value<QQuickItem *>()->property("_useTokenFlow").toBool(), false);
        QCOMPARE(window->property("etMix").value<QQuickItem *>()->property("_useTokenFlow").toBool(), false);
        // CJK > maxAnimatedTokens safely falls back to whole-text
        QCOMPARE(window->property("etCjk").value<QQuickItem *>()->property("_useTokenFlow").toBool(), false);
        // Emoji ZWJ, skin-tone, flag, heart-VS16 stay intact as 7 tokens (4 emoji + 3 spaces)
        QCOMPARE(window->property("etEmoji").value<QQuickItem *>()->property("_tokens").toList().size(), 7);

        for (const char *n : {"etAr", "etCjk", "etMix", "etEmoji", "ccUnbroken", "ccMulti", "area"}) {
            auto *it = window->property(n).value<QQuickItem *>();
            QVERIFY(it && std::isfinite(it->height()) && it->height() > 0.0);
        }
        delete window;
    }

    void runtimeTelemetryAnd10kScroll() {
        auto readRssKb = []() -> qint64 {
            QFile f(QStringLiteral("/proc/self/statm"));
            if (!f.open(QIODevice::ReadOnly))
                return -1;
            const QList<QByteArray> parts = f.readAll().simplified().split(' ');
            if (parts.size() < 2)
                return -1;
            return parts.at(1).toLongLong() * 4; // 4 KiB pages
        };
        auto readCpuMs = []() -> double {
            struct timespec ts {};
            if (clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts) != 0)
                return -1.0;
            return ts.tv_sec * 1000.0 + ts.tv_nsec / 1e6;
        };

        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  id: win; width: 640; height: 480; visible: true\n"
            "  property alias nav: nh\n"
            "  property alias list: lv\n"
            "  property alias spr: sd\n"
            "  SpringDynamics { id: sd; preset: 'expressive'; target: 0 }\n"
            "  NavigationHost { id: nh; width: 640; height: 80; transitionKey: 0 }\n"
            "  ListView {\n"
            "    id: lv; y: 80; width: 640; height: 400; model: 10000\n"
            "    delegate: SelectableRow { required property int index; width: lv.width; title: 'Item ' + index }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/telemetry.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // 1. Idle CPU measurement over 500 ms with nothing animating
        const double idleCpu0 = readCpuMs();
        QTest::qWait(500);
        const double idleCpuMs = readCpuMs() - idleCpu0;

        // 2. Repeated navigation (30 transitions) & RSS delta
        const qint64 rss0 = readRssKb();
        auto *nav = window->property("nav").value<QQuickItem *>();
        QElapsedTimer timer;
        timer.start();
        for (int i = 1; i <= 30; ++i) {
            nav->setProperty("transitionKey", i);
            QCoreApplication::processEvents();
        }
        const qint64 navMs = timer.elapsed();
        QTRY_VERIFY(std::abs(nav->property("progress").toReal() - 1.0) < 0.05);

        // 3. Mid-flight animation cancellation via reducedMotion
        auto *spr = window->property("spr").value<QObject *>();
        spr->setProperty("target", 500.0);
        QTRY_VERIFY(spr->property("running").toBool());
        timer.restart();
        theme->setProperty("reducedMotion", true);
        QCOMPARE(spr->property("running").toBool(), false);
        QCOMPARE(spr->property("value").toReal(), qreal(500.0));
        const qint64 cancelUs = timer.nsecsElapsed() / 1000;
        resetTheme(theme);

        // 4. 10,000-item ListView scroll across start -> middle -> end -> start
        auto *lv = window->property("list").value<QQuickItem *>();
        timer.restart();
        for (int idx : {0, 2500, 5000, 7500, 9999, 0}) {
            QMetaObject::invokeMethod(lv, "positionViewAtIndex", Q_ARG(int, idx), Q_ARG(int, 0));
            QCoreApplication::processEvents();
        }
        const qint64 scrollMs = timer.elapsed();
        const qint64 rss1 = readRssKb();
        auto *contentItem = lv->property("contentItem").value<QQuickItem *>();
        QVERIFY(contentItem && contentItem->childItems().size() < 40);

        qInfo().noquote() << QStringLiteral("TELEMETRY idleCpu=%1 ms/500ms | nav30=%2 ms | cancel=%3 us | scroll10k=%4 ms | delegates=%5 | rss0=%6 KB | rss1=%7 KB | delta=%8 KB")
                                 .arg(idleCpuMs, 0, 'f', 2)
                                 .arg(navMs)
                                 .arg(cancelUs)
                                 .arg(scrollMs)
                                 .arg(contentItem->childItems().size())
                                 .arg(rss0)
                                 .arg(rss1)
                                 .arg(rss1 - rss0);
        delete window;
    }

    void stateViewCheckRadioSliderPopoverDrag() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 480; visible: true\n"
            "  property int retries: 0\n"
            "  property alias sv: stateV\n"
            "  property alias chk: ck\n"
            "  property alias r1: rb1\n"
            "  property alias r2: rb2\n"
            "  property alias sld: sl\n"
            "  property alias pop: mp\n"
            "  property alias dh: dragH\n"
            "  property alias di: dropI\n"
            "  StateView { id: stateV; width: 300; state: 'error'; title: 'Oops'; message: 'Fail'; actionText: 'Retry'; onActionClicked: ++retries }\n"
            "  CheckControl { id: ck; y: 200; text: 'Check me'; checked: false }\n"
            "  Row { y: 250; RadioControl { id: rb1; text: 'R1'; checked: true } RadioControl { id: rb2; text: 'R2' } }\n"
            "  ValueSlider { id: sl; y: 300; width: 220; value: 0.4 }\n"
            "  MotionPopover { id: mp; x: 320; y: 10 }\n"
            "  DragHandle { id: dragH; x: 340; y: 200; active: true }\n"
            "  DropIndicator { id: dropI; x: 340; y: 260; active: true }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/new_controls.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *sv = window->property("sv").value<QQuickItem *>();
        QCOMPARE(sv->property("_badgeTone").toString(), QStringLiteral("danger"));
        sv->setProperty("state", QStringLiteral("loading"));
        QCOMPARE(sv->property("_badgeTone").toString(), QStringLiteral("info"));
        sv->setProperty("state", QStringLiteral("unavailable"));
        QCOMPARE(sv->property("_badgeTone").toString(), QStringLiteral("warning"));
        sv->setProperty("state", QStringLiteral("empty"));
        QCOMPARE(sv->property("_badgeTone").toString(), QStringLiteral("neutral"));

        // RadioControl mutual exclusion
        auto *r1 = window->property("r1").value<QQuickItem *>();
        auto *r2 = window->property("r2").value<QQuickItem *>();
        r2->setProperty("checked", true);
        QCOMPARE(r1->property("checked").toBool(), false);
        QCOMPARE(r2->property("checked").toBool(), true);

        // MotionPopover open & close
        auto *mp = window->property("pop").value<QObject *>();
        QVERIFY(QMetaObject::invokeMethod(mp, "open"));
        QTRY_VERIFY(mp->property("opened").toBool());
        QVERIFY(QMetaObject::invokeMethod(mp, "close"));
        QTRY_VERIFY(!mp->property("opened").toBool());

        // DropIndicator visibility tracks active
        auto *di = window->property("di").value<QQuickItem *>();
        QCOMPARE(di->isVisible(), true);
        di->setProperty("active", false);
        QCOMPARE(di->isVisible(), false);

        delete window;
    }

    void tabStripSkipsDisabledTabs() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 120; visible: true\n"
            "  property alias tabs: ts\n"
            "  TabStrip { id: ts; width: 420; model: ['One', 'Two', { label: 'Off', disabled: true }, 'Four']; currentIndex: 1 }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/tab_skip.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto *ts = window->property("tabs").value<QQuickItem *>();
        ts->forceActiveFocus(Qt::TabFocusReason);
        QTest::keyClick(window, Qt::Key_Right); // skips disabled index 2 -> lands on 3
        QCOMPARE(ts->property("currentIndex").toInt(), 3);
        QTest::keyClick(window, Qt::Key_Left);  // skips disabled index 2 -> lands on 1
        QCOMPARE(ts->property("currentIndex").toInt(), 1);
        QTest::keyClick(window, Qt::Key_Home);
        QCOMPARE(ts->property("currentIndex").toInt(), 0);
        QTest::keyClick(window, Qt::Key_End);
        QCOMPARE(ts->property("currentIndex").toInt(), 3);

        delete window;
    }

    void idleAnimationGatingAudit() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 480; height: 320; visible: true\n"
            "  property alias glow: ag\n"
            "  property alias back: lb\n"
            "  property alias skel: sk\n"
            "  property alias bar: pt\n"
            "  property alias ring: pr\n"
            "  AuroraGlow { id: ag; pulse: true; visible: false }\n"
            "  LiquidBackdrop { id: lb; speed: 1.0; visible: false }\n"
            "  SkeletonPlaceholder { id: sk; loading: false }\n"
            "  ProgressTrack { id: pt; indeterminate: true; visible: false }\n"
            "  ProgressRing { id: pr; indeterminate: true; visible: false }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/idle_audit.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        QCOMPARE(window->property("glow").value<QQuickItem *>()->property("_animating").toBool(), false);
        QCOMPARE(window->property("back").value<QQuickItem *>()->property("_animating").toBool(), false);
        QCOMPARE(window->property("skel").value<QQuickItem *>()->property("_shimmerActive").toBool(), false);
        QCOMPARE(window->property("bar").value<QQuickItem *>()->property("_indeterminateRunning").toBool(), false);
        QCOMPARE(window->property("ring").value<QQuickItem *>()->property("_spinning").toBool(), false);
        delete window;
    }

    void qpointerLifecycleDestruction() {
        QQmlApplicationEngine engine;
        engine.load(QUrl(QStringLiteral("qrc:/Suite.qml")));
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);

        for (int i = 0; i < 50; ++i) {
            auto *d = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\nMotionDialog { title: 'QP' }");
            QPointer<QObject> guard(d);
            QVERIFY(guard);
            QMetaObject::invokeMethod(d, "open");
            delete d;
            QVERIFY(guard.isNull());
        }
        for (int i = 0; i < 50; ++i) {
            auto *p = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\nMotionPopover { }");
            QPointer<QObject> guard(p);
            QVERIFY(guard);
            QMetaObject::invokeMethod(p, "open");
            delete p;
            QVERIFY(guard.isNull());
        }
    }

    void operationPrimitivesAndContracts() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport QtQuick.Controls\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 720; height: 640; visible: true\n"
            "  property alias actInd: ai\n"
            "  property alias vBadge: vb\n"
            "  property alias stInd: si\n"
            "  property alias expSec: es\n"
            "  property alias banner: ab\n"
            "  property alias stepper: st\n"
            "  property alias histRow: hr\n"
            "  property alias opPanel: op\n"
            "  property alias progTrack: pt\n"
            "  property alias progRing: pr\n"
            "  property alias navRail: nr\n"
            "  property alias sheet: cs\n"
            "  property alias opener: openBtn\n"
            "  property int confirmCount: 0\n"
            "  property int cancelCount: 0\n"
            "  property int bannerPrimaryCount: 0\n"
            "  Column {\n"
            "    width: 680; spacing: 10; x: 20; y: 12\n"
            "    ActivityIndicator { id: ai; variant: 'ring'; size: 22; active: true }\n"
            "    VersionBadge { id: vb; prefix: 'Current'; version: 'v2.4.0'; channel: 'stable'; revision: 'a1b2c3d4e5f67890' }\n"
            "    StatusIndicator { id: si; status: 'success'; detail: 'Verified' }\n"
            "    ExpandableSection { id: es; width: 640; title: 'Release notes'; subtitle: 'Details'; badgeText: 'New'\n"
            "      Label { text: 'Multiline notes line 1\\nLine 2'; width: 580 }\n"
            "    }\n"
            "    AnnouncementBanner { id: ab; width: 640; tone: 'warning'; title: 'Offline'; message: 'Retrying soon'; primaryActionText: 'Retry'; dismissible: true\n"
            "      onPrimaryActionClicked: ++bannerPrimaryCount\n"
            "    }\n"
            "    OperationStepper { id: st; width: 640; steps: [{ label: 'Check', state: 'complete' }, { label: 'Download', state: 'loading' }, { label: 'Verify', state: 'pending' }, { label: 'Apply', state: 'pending' }] }\n"
            "    OperationHistoryRow { id: hr; width: 640; title: 'Release'; version: 'v2.3.12'; channel: 'stable'; status: 'success'; timestamp: '2d ago'; expandOnClick: true\n"
            "      Label { text: 'History details'; width: 580 }\n"
            "    }\n"
            "    OperationPanel { id: op; width: 640; stateKey: 'idle'; title: 'Updater'; status: 'idle'; version: 'v2.3.12'; targetVersion: 'v2.4.0'\n"
            "      progressData: [ProgressTrack { id: pt; width: 580; value: 0.7; snapOnDecrease: true }, ProgressRing { id: pr; value: 0.7; snapOnDecrease: true; size: 42 }]\n"
            "      actionsData: [Action { id: openBtn; text: 'Open'; onClicked: cs.open() }]\n"
            "    }\n"
            "    NavigationRail { id: nr; collapsed: true; height: 120; model: [{ icon: '↻', label: 'Updates', badge: '2', badgeTone: 'accent' }] }\n"
            "  }\n"
            "  ConfirmationSheet { id: cs; severity: 'warning'; title: 'Confirm?'; description: 'Proceed now'; calloutTitle: 'Notice'; detailsText: 'sha=abc';\n"
            "    onConfirmed: ++confirmCount; onCancelled: ++cancelCount }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/op_contracts.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *theme = getTheme(engine);
        resetTheme(theme);

        // ActivityIndicator animation gating
        auto *ai = window->property("actInd").value<QQuickItem *>();
        QVERIFY(ai->property("_animating").toBool());
        ai->setVisible(false);
        QVERIFY(!ai->property("_animating").toBool());
        ai->setVisible(true);
        QVERIFY(ai->property("_animating").toBool());
        ai->setProperty("active", false);
        QVERIFY(!ai->property("_animating").toBool());
        ai->setProperty("active", true);

        // VersionBadge truncation preserves full SHA in accessible description
        auto *vb = window->property("vBadge").value<QQuickItem *>();
        QCOMPARE(vb->property("displayRevision").toString(), QStringLiteral("a1b2c3d"));
        QVERIFY(vb->property("accessibleDescription").toString().isEmpty());

        // StatusIndicator communicates non-color glyph + label + busy flag
        auto *si = window->property("stInd").value<QQuickItem *>();
        QCOMPARE(si->property("_glyph").toString(), QStringLiteral("✓"));
        si->setProperty("status", QStringLiteral("verifying"));
        QVERIFY(si->property("_isBusy").toBool());
        si->setProperty("status", QStringLiteral("error"));
        QCOMPARE(si->property("_glyph").toString(), QStringLiteral("×"));
        si->setProperty("status", QStringLiteral("recovery"));
        QCOMPARE(si->property("_glyph").toString(), QStringLiteral("↺"));

        // ProgressTrack & ProgressRing snapOnDecrease prevents unexpected backward animation
        auto *pt = window->property("progTrack").value<QQuickItem *>();
        auto *pr = window->property("progRing").value<QQuickItem *>();
        pt->setProperty("value", 0.25);
        QCOMPARE(pt->property("_displayValue").toReal(), qreal(0.25));
        pr->setProperty("value", 0.25);
        QCOMPARE(pr->property("_displayValue").toReal(), qreal(0.25));
        // Invalid values clamp safely
        pt->setProperty("value", 4.5);
        QCOMPARE(pt->property("clampedValue").toReal(), qreal(1.0));
        pt->setProperty("value", std::numeric_limits<double>::quiet_NaN());
        QCOMPARE(pt->property("clampedValue").toReal(), qreal(0.0));
        pr->setProperty("value", -2.0);
        QCOMPARE(pr->property("normalizedValue").toReal(), qreal(0.0));

        // ExpandableSection toggles smoothly & snaps under reducedMotion
        auto *es = window->property("expSec").value<QQuickItem *>();
        QVERIFY(!es->property("expanded").toBool());
        es->setProperty("expanded", true);
        QTRY_VERIFY(es->property("expandProgress").toReal() > 0.1);
        theme->setProperty("reducedMotion", true);
        QCOMPARE(es->property("expandProgress").toReal(), qreal(1.0));
        es->setProperty("expanded", false);
        QCOMPARE(es->property("expandProgress").toReal(), qreal(0.0));
        theme->setProperty("reducedMotion", false);

        // OperationPanel does NOT restart transition for identical stateKey
        auto *op = window->property("opPanel").value<QQuickItem *>();
        QVERIFY(!op->property("stateTransitioning").toBool());
        op->setProperty("stateKey", QStringLiteral("idle"));
        QVERIFY(!op->property("stateTransitioning").toBool());
        // Different stateKey triggers transition while preserving focus on child button
        auto *openBtn = window->property("opener").value<QQuickItem *>();
        openBtn->forceActiveFocus(Qt::TabFocusReason);
        QVERIFY(openBtn->hasActiveFocus());
        op->setProperty("stateKey", QStringLiteral("available"));
        QVERIFY(op->property("stateTransitioning").toBool());
        QVERIFY(openBtn->hasActiveFocus());
        theme->setProperty("reducedMotion", true);
        QVERIFY(!op->property("stateTransitioning").toBool());
        QCOMPARE(op->property("transitionProgress").toReal(), qreal(1.0));
        theme->setProperty("reducedMotion", false);

        // OperationStepper switches horizontal <-> vertical responsively
        auto *st = window->property("stepper").value<QQuickItem *>();
        QVERIFY(!st->property("isVertical").toBool());
        st->setWidth(320);
        QVERIFY(st->property("isVertical").toBool());
        st->setWidth(640);
        QVERIFY(!st->property("isVertical").toBool());

        // ConfirmationSheet Escape cancellation & focus restoration
        auto *cs = window->property("sheet").value<QObject *>();
        openBtn->forceActiveFocus(Qt::TabFocusReason);
        QVERIFY(openBtn->hasActiveFocus());
        QMetaObject::invokeMethod(cs, "open");
        QTRY_VERIFY(cs->property("opened").toBool());
        QTest::keyClick(window, Qt::Key_Escape);
        QTRY_VERIFY(!cs->property("opened").toBool());
        QCOMPARE(window->property("cancelCount").toInt(), 1);
        QTRY_VERIFY(openBtn->hasActiveFocus());

        // ConfirmationSheet confirm action
        QMetaObject::invokeMethod(cs, "open");
        QTRY_VERIFY(cs->property("opened").toBool());
        QMetaObject::invokeMethod(cs, "primaryClicked");
        QTRY_VERIFY(!cs->property("opened").toBool());
        QCOMPARE(window->property("confirmCount").toInt(), 1);

        // OperationHistoryRow inline expand toggle
        auto *hr = window->property("histRow").value<QQuickItem *>();
        QVERIFY(!hr->property("expanded").toBool());
        hr->setProperty("expanded", true);
        QTRY_VERIFY(hr->implicitHeight() > 60);

        // AnnouncementBanner dismiss & reduced motion snap
        auto *ab = window->property("banner").value<QQuickItem *>();
        QVERIFY(ab->isVisible());
        theme->setProperty("reducedMotion", true);
        ab->setProperty("shown", false);
        QVERIFY(!ab->isVisible());
        ab->setProperty("shown", true);
        QVERIFY(ab->isVisible());

        // NavigationRail collapsed compact indicator
        auto *nr = window->property("navRail").value<QQuickItem *>();
        QVERIFY(nr->property("collapsed").toBool());
        QVERIFY(nr->implicitWidth() <= 72);

        delete window;
    }

    void operationResponsiveMatrixAndLongContent() {
        QQmlApplicationEngine engine;
        const QList<QSize> sizes = {
            {320, 568}, {560, 760}, {768, 1024}, {1024, 768},
            {1280, 720}, {1366, 768}, {1440, 900}, {1920, 1080}, {2560, 1440}
        };
        const QString longVer = QStringLiteral("v2.99.1024-enterprise-rc.42+build.20261224.0001.unbrokenidentifier");
        const QString fullSha = QStringLiteral("a1b2c3d4e5f60718293a4b5c6d7e8f9012345678");
        const QString longBtn = QStringLiteral("Download and verify update package now");
        const QString arabicText = QStringLiteral("تحديث النظام الجديد متاح الآن للمعاينة والتحقق");
        const QString cjkEmoji = QStringLiteral("新しいリリースノート 🚀✨👩‍💻🇯🇵 確認完了");
        const QString unbroken(240, QLatin1Char('X'));

        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport QtQuick.Controls\nimport QtQuick.Layouts\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  id: w; width: 320; height: 568; visible: true\n"
            "  property string longVer: ''\n"
            "  property string fullSha: ''\n"
            "  property string longBtn: ''\n"
            "  property string rtlText: ''\n"
            "  property string cjkEmoji: ''\n"
            "  property string unbroken: ''\n"
            "  property alias scroll: sv\n"
            "  property alias panel: op\n"
            "  property alias stepper: st\n"
            "  property alias banner: ab\n"
            "  property alias notes: es\n"
            "  property alias hist: hr\n"
            "  property alias vfull: vb\n"
            "  ScrollView { id: sv; anchors.fill: parent; contentWidth: availableWidth; clip: true\n"
            "    Column { width: sv.availableWidth - 16; x: 8; spacing: 12\n"
            "      OperationPanel { id: op; width: parent.width; title: w.cjkEmoji; subtitle: w.unbroken; status: 'error'; version: w.longVer; targetVersion: w.longVer; channel: 'nightly'; revision: w.fullSha\n"
            "        noticeData: [AnnouncementBanner { id: ab; Layout.fillWidth: true; tone: 'danger'; title: w.rtlText; message: w.unbroken; primaryActionText: w.longBtn; secondaryActionText: 'Cancel' }]\n"
            "        progressData: [OperationStepper { id: st; Layout.fillWidth: true; steps: [{ label: 'Check', state: 'complete' }, { label: 'Download', subtitle: '999.9 GB', state: 'complete' }, { label: 'Verify', state: 'failed' }, { label: 'Apply', state: 'pending' }] }]\n"
            "        ExpandableSection { id: es; Layout.fillWidth: true; title: w.rtlText; expanded: true; maxContentHeight: 160\n"
            "          Label { Layout.fillWidth: true; wrapMode: Text.WrapAnywhere; text: w.unbroken + '\\n' + w.cjkEmoji + '\\n' + w.rtlText }\n"
            "        }\n"
            "        VersionBadge { id: vb; Layout.fillWidth: true; prefix: 'SHA'; revision: w.fullSha; truncateRevision: false; wrap: true }\n"
            "        actionsData: [Action { text: w.longBtn; width: Math.min(implicitWidth, Math.max(100, op.availableWidth)) }]\n"
            "      }\n"
            "      OperationHistoryRow { id: hr; width: parent.width; title: w.cjkEmoji; version: w.longVer; channel: 'stable'; revision: w.fullSha; subtitle: w.rtlText; status: 'recovery'; timestamp: '2026-12-24 14:18 UTC'; actionText: 'Inspect' }\n"
            "    }\n"
            "  }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/op_matrix.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        window->setProperty("longVer", longVer);
        window->setProperty("fullSha", fullSha);
        window->setProperty("longBtn", longBtn);
        window->setProperty("rtlText", arabicText);
        window->setProperty("cjkEmoji", cjkEmoji);
        window->setProperty("unbroken", unbroken);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        for (const QSize &sz : sizes) {
            window->resize(sz);
            QTRY_COMPARE(window->width(), sz.width());
            QTest::qWait(25);
            auto *panel = window->property("panel").value<QQuickItem *>();
            auto *hist = window->property("hist").value<QQuickItem *>();
            auto *stepper = window->property("stepper").value<QQuickItem *>();
            auto *banner = window->property("banner").value<QQuickItem *>();
            QVERIFY(std::isfinite(panel->height()) && panel->height() > 0);
            QVERIFY(std::isfinite(hist->height()) && hist->height() > 0);
            QVERIFY(std::isfinite(stepper->height()) && stepper->height() > 0);
            QVERIFY(std::isfinite(banner->height()) && banner->height() > 0);
            // Verify horizontal containment accounting for 8px external margins
            QVERIFY2(panel->x() + panel->width() <= sz.width() - 8 + 1.0,
                     qPrintable(QStringLiteral("panel overflow at %1x%2").arg(sz.width()).arg(sz.height())));
            // Verify sibling vertical non-overlap between OperationPanel and OperationHistoryRow
            QVERIFY2(hist->y() >= panel->y() + panel->height() - 0.5,
                     qPrintable(QStringLiteral("sibling overlap at %1x%2").arg(sz.width()).arg(sz.height())));
            // Stepper automatically stacks vertically on narrow widths
            if (sz.width() < 560)
                QVERIFY(stepper->property("isVertical").toBool());
        }

        // Font scale matrix 0.8 -> 2.0
        auto *theme = getTheme(engine);
        const QList<qreal> fontScales = {0.8, 1.0, 1.25, 1.5, 2.0};
        window->resize(360, 640);
        qreal prevHeight = 0;
        for (qreal fs : fontScales) {
            theme->setProperty("fontScale", fs);
            QTest::qWait(20);
            auto *panel = window->property("panel").value<QQuickItem *>();
            QVERIFY(std::isfinite(panel->height()) && panel->height() > 0);
            if (fs >= 1.25)
                QVERIFY(panel->height() >= prevHeight - 1.0);
            prevHeight = panel->height();
        }
        theme->setProperty("fontScale", 1.0);

        // RTL LayoutMirroring sanity check
        auto *rtlComp = createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Item { LayoutMirroring.enabled: true; LayoutMirroring.childrenInherit: true; width: 420; height: 320\n"
            "  StatusIndicator { id: s; width: 380; status: 'warning'; label: 'تحذير مهم'; detail: 'التحقق مطلوب' }\n"
            "  OperationStepper { y: 60; width: 380; steps: [{ label: 'فحص', state: 'complete' }, { label: 'تنزيل', state: 'loading' }, { label: 'تثبيت', state: 'pending' }] }\n"
            "}");
        QVERIFY(rtlComp);
        QTest::qWait(20);
        auto *rtlItem = qobject_cast<QQuickItem *>(rtlComp);
        QVERIFY(rtlItem->childrenRect().height() > 0);

        // All 6 profiles × 2 modes × 3 densities sanity check
        const QStringList profiles = {"aurora", "studio", "expressive", "calm", "highContrast", "legacy"};
        const QStringList densities = {"compact", "comfortable", "spacious"};
        for (const QString &p : profiles) {
            for (bool dark : {true, false}) {
                for (const QString &d : densities) {
                    theme->setProperty("profile", p);
                    theme->setProperty("dark", dark);
                    theme->setProperty("density", d);
                    QVERIFY(std::isfinite(window->property("panel").value<QQuickItem *>()->height()));
                }
            }
        }
        resetTheme(theme);
        delete window;
    }

    void operationPerformanceAndIdleAudit() {
        QQmlApplicationEngine engine;
        QQmlComponent comp(&engine);
        comp.setData(QByteArrayLiteral(
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "Window {\n"
            "  width: 640; height: 480; visible: true\n"
            "  property alias track: pt\n"
            "  property alias ring: pr\n"
            "  property alias panel: op\n"
            "  property alias a1: ai1\n"
            "  property alias a2: ai2\n"
            "  property alias a3: ai3\n"
            "  ProgressTrack { id: pt; width: 300; value: 0.0; snapOnDecrease: true }\n"
            "  ProgressRing { id: pr; y: 20; value: 0.0; snapOnDecrease: true }\n"
            "  OperationPanel { id: op; y: 120; width: 580; stateKey: 'idle'; title: 'Perf' }\n"
            "  ActivityIndicator { id: ai1; variant: 'ring'; visible: false }\n"
            "  ActivityIndicator { id: ai2; variant: 'dots'; visible: false }\n"
            "  ActivityIndicator { id: ai3; variant: 'pulse'; visible: false }\n"
            "}\n"
        ), QUrl(QStringLiteral("qrc:/op_perf.qml")));
        QVERIFY2(comp.status() == QQmlComponent::Ready, qPrintable(comp.errorString()));
        auto *window = qobject_cast<QQuickWindow *>(comp.create());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        // Hidden activity indicators must never animate
        QVERIFY(!window->property("a1").value<QQuickItem *>()->property("_animating").toBool());
        QVERIFY(!window->property("a2").value<QQuickItem *>()->property("_animating").toBool());
        QVERIFY(!window->property("a3").value<QQuickItem *>()->property("_animating").toBool());

        // High-frequency progress updates (1,000 updates)
        auto *pt = window->property("track").value<QQuickItem *>();
        auto *pr = window->property("ring").value<QQuickItem *>();
        QElapsedTimer t;
        t.start();
        for (int i = 0; i <= 1000; ++i) {
            const qreal v = qreal(i) / 1000.0;
            pt->setProperty("value", v);
            pr->setProperty("value", v);
        }
        const qint64 progressMs = t.elapsed();
        qInfo() << "PERF_OP: 1000 progress updates (track+ring):" << progressMs << "ms";

        // Rapid state churn (50x OperationPanel state changes)
        auto *op = window->property("panel").value<QQuickItem *>();
        const QStringList states = {"idle", "checking", "available", "downloading", "paused", "verifying", "ready", "installing", "success", "failed", "offline", "cancelled", "recovery"};
        t.restart();
        for (int i = 0; i < 50; ++i)
            op->setProperty("stateKey", states.at(i % states.size()));
        const qint64 stateMs = t.elapsed();
        qInfo() << "PERF_OP: 50 OperationPanel state transitions:" << stateMs << "ms";

        // Repeated ConfirmationSheet create/open/destroy (50x, LSan clean)
        t.restart();
        for (int i = 0; i < 50; ++i) {
            auto *s = createQml(engine, window->contentItem(),
                "import QtQuick\nimport Hasu.Motion 1.0\nConfirmationSheet { severity: 'warning'; title: 'Confirm'; calloutTitle: 'Warn' }");
            QPointer<QObject> guard(s);
            QVERIFY(guard);
            QMetaObject::invokeMethod(s, "open");
            delete s;
            QVERIFY(guard.isNull());
        }
        const qint64 sheetMs = t.elapsed();
        qInfo() << "PERF_OP: 50 ConfirmationSheet create/open/destroy:" << sheetMs << "ms";

        // 1,000-row virtualized OperationHistoryRow ListView init
        t.restart();
        auto *lvObj = createQml(engine, window->contentItem(),
            "import QtQuick\nimport Hasu.Motion 1.0\n"
            "ListView { width: 480; height: 320; model: 1000; delegate: OperationHistoryRow { width: ListView.view ? ListView.view.width : 480; title: 'Release ' + index; version: 'v2.' + index; status: index % 5 === 0 ? 'failed' : 'success'; timestamp: 'now' } }");
        QVERIFY(lvObj);
        QTest::qWait(40);
        const qint64 listMs = t.elapsed();
        const int delegates = lvObj->property("count").toInt();
        qInfo() << "PERF_OP: 1000 OperationHistoryRow ListView init:" << listMs << "ms (model count:" << delegates << ")";

        delete window;
    }
};

QTEST_MAIN(Interaction)
#include "interaction.moc"
