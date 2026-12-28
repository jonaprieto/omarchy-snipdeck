#include "backend.h"
#include <QTimer>

#include <QFileInfo>
#include <QSaveFile>
#include <QStandardPaths>

QString Backend::preferencePath() {
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + "/snipdeck-edit-first";
}

bool Backend::readPreference(const QString &path) {
    QFile file(path);
    return !file.open(QIODevice::ReadOnly) || file.read(16).trimmed() != "off";
}

void Backend::refreshPreference() {
    if (preferenceFile.isEmpty()) return;
    if (!watcher.files().contains(preferenceFile) && QFile::exists(preferenceFile))
        watcher.addPath(preferenceFile);
    bool value = readPreference(preferenceFile);
    if (edit != value) {
        edit = value;
        emit changed();
    }
}

void Backend::setEditFirst(bool enabled) {
    QSaveFile file(preferenceFile);
    file.setDirectWriteFallback(false);
    const QByteArray data = enabled ? "on\n" : "off\n";
    writeError = !file.open(QIODevice::WriteOnly) || file.write(data) != data.size() || !file.commit();
    refreshPreference();
    emit changed();
}

Backend::Backend(QString program, QString preference)
    : preferenceFile(preference), executable(program) {
    if (!preferenceFile.isEmpty()) {
        watcher.addPath(QFileInfo(preferenceFile).absolutePath());
        connect(&watcher, &QFileSystemWatcher::directoryChanged, this, &Backend::refreshPreference);
        connect(&watcher, &QFileSystemWatcher::fileChanged, this, &Backend::refreshPreference);
        refreshPreference();
    }
    connect(&process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError reason) {
        if (reason == QProcess::FailedToStart) finish(false);
    });
    connect(&process, &QProcess::finished, this, [this](int code, QProcess::ExitStatus status) {
        finish(status == QProcess::NormalExit && code == 0);
    });
}

QStringList Backend::arguments(int mode, bool edit) {
    static const QStringList flags{"smart", "--capture-region", "--capture-window",
                                   "--capture-fullscreen", "--scroll", "--clipboard"};
    QStringList args{flags.at(mode)};
    if (edit && mode < 4) args << "--editor" << "overlay";
    return args;
}

void Backend::capture(int mode, int seconds, bool edit) {
    if (pending || mode < 0 || mode > 5 || seconds < 0 || seconds > 10) return;
    pending = true;
    error = false;
    emit changed();
    // Give the compositor time to unmap the panel even for immediate captures.
    QTimer::singleShot(mode == 5 ? 0 : qMax(250, seconds * 1000), Qt::PreciseTimer,
                       this, [this, mode, edit] { process.start(executable, arguments(mode, edit)); });
}

void Backend::finish(bool success) {
    pending = false;
    error = !success;
    if (success) emit done();
    else emit changed();
}
