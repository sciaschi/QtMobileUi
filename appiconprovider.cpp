#include "appiconprovider.h"
#include "appmodel.h"
#include <QIcon>
#include <QFileInfo>
#include <QPainter>

AppIconProvider::AppIconProvider(AppModel *model)
    : QQuickImageProvider(QQuickImageProvider::Image), m_model(model) {}

QImage AppIconProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize) {
    bool ok = false;
    int idx = id.toInt(&ok);
    if (!ok || !m_model || idx < 0 || idx >= m_model->rowCount())
        return {};

    const auto &entry = m_model->at(idx);

    int w = requestedSize.width()  > 0 ? requestedSize.width()  : 128;
    int h = requestedSize.height() > 0 ? requestedSize.height() : 128;

    QIcon icon;
    QFileInfo fi(entry.icon);
    if (fi.isAbsolute() && fi.exists()) {
        icon = QIcon(fi.absoluteFilePath());
    } else {
        icon = QIcon::fromTheme(entry.icon);
        if (icon.isNull())
            icon = QIcon::fromTheme("application-x-executable");
    }

    QPixmap pm = icon.pixmap(w, h);
    if (size) *size = pm.size();
    return pm.toImage();
}
