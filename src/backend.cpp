#include "backend.h"
#include <QTimer>

Backend::Backend(QString program) : executable(program) {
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
