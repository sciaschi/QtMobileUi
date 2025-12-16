#pragma once
#include <QString>

struct AppEntry {
    QString name;
    QString exec;
    QString icon;      // icon name OR absolute path
    QString desktopId; // filename base (optional)
};
