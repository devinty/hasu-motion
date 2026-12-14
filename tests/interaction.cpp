#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QTest>
#include <QtQml/qqmlextensionplugin.h>
#include <cmath>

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

        // Clamping upper and lower bounds
        QVERIFY(theme->setProperty("motionIntensity", 3.0));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(1.5));
        QVERIFY(theme->setProperty("motionIntensity", -1.0));
        QCOMPARE(theme->property("effectiveIntensity").toReal(), qreal(0.0));
        QCOMPARE(theme->property("motionEnabled").toBool(), false);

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

        // Impulse velocity injection
        QVERIFY(QMetaObject::invokeMethod(dyn, "impulse", Q_ARG(QVariant, 800.0)));
        QTRY_VERIFY(dyn->property("value").toReal() > 10.0);
        QTRY_VERIFY(std::abs(dyn->property("value").toReal()) < 0.05 && !dyn->property("running").toBool());

        // Reduced motion snaps immediately
        QVERIFY(dyn->setProperty("target", 120.0));
        QTRY_VERIFY(dyn->property("value").toReal() > 10.0);
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(dyn->property("value").toReal(), qreal(120.0));
        QCOMPARE(dyn->property("velocity").toReal(), qreal(0.0));
        QCOMPARE(dyn->property("running").toBool(), false);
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

        QVERIFY(sGroup->setProperty("shown", false));
        QVERIFY(theme->setProperty("reducedMotion", true));
        QCOMPARE(s0->property("shown").toBool(), false);
        QCOMPARE(s2->property("shown").toBool(), false);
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

        // SharedElement transition & mid-flight reversal
        auto *heroA = qobject_cast<QQuickItem *>(window->property("heroA").value<QObject *>());
        auto *heroB = qobject_cast<QQuickItem *>(window->property("heroB").value<QObject *>());
        QVERIFY(heroA && heroB);
        QCOMPARE(heroA->property("active").toBool(), true);
        QCOMPARE(heroB->property("active").toBool(), false);

        QVERIFY(window->setProperty("heroShowB", true));
        QTRY_VERIFY(heroB->property("active").toBool());
        // Wait for settle
        QTRY_VERIFY(!heroB->property("_flying").toBool() && heroB->opacity() > 0.99);

        // Flip back and interrupt immediately
        QVERIFY(window->setProperty("heroShowB", false));
        QTRY_VERIFY(heroA->property("_flying").toBool());
        QVERIFY(window->setProperty("heroShowB", true));
        QTRY_VERIFY(!heroB->property("_flying").toBool() && heroB->opacity() > 0.99);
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

        auto *numText = qobject_cast<QQuickItem *>(window->property("numericText").value<QObject *>());
        QVERIFY(numText);
        QVERIFY(numText->setProperty("value", 250.0));
        QTRY_VERIFY(numText->property("displayText").toString() == QStringLiteral("250%"));

        auto *halo = qobject_cast<QQuickItem *>(window->property("inkHalo").value<QObject *>());
        QVERIFY(halo);
        QVERIFY(QMetaObject::invokeMethod(halo, "burst", Q_ARG(QVariant, 20.0), Q_ARG(QVariant, 20.0)));
        QVERIFY(halo->property("_fade").toReal() > 0.0);
        QVERIFY(QMetaObject::invokeMethod(halo, "release"));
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
};

QTEST_MAIN(Interaction)
#include "interaction.moc"
