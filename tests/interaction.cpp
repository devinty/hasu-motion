#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTest>
#include <QtQml/qqmlextensionplugin.h>
#include <cmath>

Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)

class Interaction : public QObject {
    Q_OBJECT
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
};

QTEST_MAIN(Interaction)
#include "interaction.moc"
