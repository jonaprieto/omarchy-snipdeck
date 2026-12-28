#pragma once
#include <QObject>
#include <QFileSystemWatcher>
#include <QProcess>

class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool editFirst READ editFirst NOTIFY changed)
    Q_PROPERTY(bool saveFailed READ saveFailed NOTIFY changed)
    Q_PROPERTY(bool busy READ busy NOTIFY changed)
    Q_PROPERTY(bool failed READ failed NOTIFY changed)
public:
    explicit Backend(QString program = "omasnap", QString preference = {});
    static QString preferencePath();
    static bool readPreference(const QString &path);
    bool editFirst() const { return edit; }
    bool saveFailed() const { return writeError; }
    Q_INVOKABLE void setEditFirst(bool enabled);
    bool busy() const { return pending; }
    bool failed() const { return error; }
    static QStringList arguments(int mode, bool edit);
    Q_INVOKABLE void capture(int mode, int seconds, bool edit);
signals:
    void changed();
    void done();
private:
    void finish(bool success);
    void refreshPreference();
    QFileSystemWatcher watcher;
    QString preferenceFile;
    bool edit = true;
    bool writeError = false;
    QString executable;
    QProcess process;
    bool pending = false;
    bool error = false;
};
