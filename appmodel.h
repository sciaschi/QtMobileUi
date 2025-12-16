#pragma once
#include <QAbstractListModel>
#include "appentry.h"

class AppModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        ExecRole,
        IconRole,
        DesktopIdRole
    };

    explicit AppModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    const AppEntry& at(int i) const;

    Q_INVOKABLE void reload();
    Q_INVOKABLE void move(int from, int to);
    Q_INVOKABLE void launch(int index);
    Q_INVOKABLE QVariantMap get(int index) const;
private:
    QList<AppEntry> m_apps;

    void loadDesktopFiles();
    void addFromDesktopFile(const QString &path);

    static QString cleanExec(QString exec);
};
