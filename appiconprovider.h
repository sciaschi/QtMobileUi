#pragma once
#include <QQuickImageProvider>

class AppModel;

class AppIconProvider : public QQuickImageProvider {
public:
    explicit AppIconProvider(AppModel *model);

    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;

private:
    AppModel *m_model;
};
