#pragma once
#include <QObject>
#include <QProcess>

class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY changed)
    Q_PROPERTY(bool failed READ failed NOTIFY changed)
public:
    explicit Backend(QString program = "omasnap");
    bool busy() const { return pending; }
    bool failed() const { return error; }
    static QStringList arguments(int mode, bool edit);
    Q_INVOKABLE void capture(int mode, int seconds, bool edit);
signals:
    void changed();
    void done();
private:
    void finish(bool success);
    QString executable;
    QProcess process;
    bool pending = false;
    bool error = false;
};
