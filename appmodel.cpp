#include "appmodel.h"
#include <QDir>
#include <QFileInfo>
#include <QSettings>
#include <QProcess>

static QStringList desktopSearchPaths() {
    QStringList paths;

    // system
    paths << "/usr/share/applications";

    // user
    paths << QDir::homePath() + "/.local/share/applications";

    // flatpak (system + user)
    paths << "/var/lib/flatpak/exports/share/applications";
    paths << QDir::homePath() + "/.local/share/flatpak/exports/share/applications";

    return paths;
}

AppModel::AppModel(QObject *parent) : QAbstractListModel(parent) {
    reload();
}

int AppModel::rowCount(const QModelIndex &parent) const {
    if (parent.isValid()) return 0;
    return m_apps.size();
}

QVariant AppModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid()) return {};
    int i = index.row();
    if (i < 0 || i >= m_apps.size()) return {};

    const auto &a = m_apps[i];
    switch (role) {
        case NameRole: return a.name;
        case ExecRole: return a.exec;
        case IconRole: return a.icon;
        case DesktopIdRole: return a.desktopId;
        default: return {};
    }
}

QHash<int, QByteArray> AppModel::roleNames() const {
    return {
        { NameRole, "name" },
        { ExecRole, "exec" },
        { IconRole, "icon" },
        { DesktopIdRole, "desktopId" }
    };
}

const AppEntry& AppModel::at(int i) const {
    return m_apps[i];
}

QVariantMap AppModel::get(int index) const {
    QVariantMap m;
    if (index < 0 || index >= m_apps.size()) return m;

    const auto &a = m_apps[index];
    m["name"] = a.name;
    m["exec"] = a.exec;
    m["icon"] = a.icon;
    m["desktopId"] = a.desktopId;
    return m;
}

void AppModel::reload() {
    beginResetModel();
    m_apps.clear();
    loadDesktopFiles();
    endResetModel();
}

void AppModel::loadDesktopFiles() {
    for (const auto &dirPath : desktopSearchPaths()) {
        QDir dir(dirPath);
        if (!dir.exists()) continue;

        const auto files = dir.entryInfoList({ "*.desktop" }, QDir::Files);
        for (const auto &fi : files) {
            addFromDesktopFile(fi.absoluteFilePath());
        }
    }

    // Optional: sort by name
    std::sort(m_apps.begin(), m_apps.end(), [](const AppEntry &a, const AppEntry &b){
        return a.name.toLower() < b.name.toLower();
    });
}

void AppModel::addFromDesktopFile(const QString &path) {
    QSettings s(path, QSettings::IniFormat);
    s.beginGroup("Desktop Entry");

    if (s.value("Type").toString() != "Application") return;
    if (s.value("NoDisplay", false).toBool()) return;
    if (s.value("Hidden", false).toBool()) return;

    AppEntry e;
    e.name = s.value("Name").toString();
    e.exec = s.value("Exec").toString();
    e.icon = s.value("Icon").toString();

    e.exec = cleanExec(e.exec);

    QFileInfo fi(path);
    e.desktopId = fi.baseName();

    if (e.name.isEmpty() || e.exec.isEmpty())
        return;

    m_apps.push_back(e);
}

QString AppModel::cleanExec(QString exec) {
    // remove desktop placeholders like %u %U %f %F %i %c %k etc.
    static const QStringList tokens = {
        "%u","%U","%f","%F","%i","%c","%k","%d","%D","%n","%N","%v","%m"
    };
    for (const auto &t : tokens) exec.replace(t, "");
    exec = exec.simplified();
    return exec;
}

void AppModel::move(int from, int to) {
    if (from < 0 || from >= m_apps.size()) return;
    if (to < 0) to = 0;
    if (to >= m_apps.size()) to = m_apps.size() - 1;
    if (from == to) return;

    // Qt move semantics: destination is index *after* removal
    int dest = to;
    if (to > from) dest = to + 1;

    beginMoveRows(QModelIndex(), from, from, QModelIndex(), dest);
    m_apps.move(from, to);
    endMoveRows();
}

void AppModel::launch(int index) {
    if (index < 0 || index >= m_apps.size()) return;
    const auto cmd = m_apps[index].exec;

    // simplest: launch through /bin/sh -c so quoting works
    QProcess::startDetached("/bin/sh", { "-c", cmd });
}
