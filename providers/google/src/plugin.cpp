#include <QQmlExtensionPlugin>
#include <QtQml>

#include "googleauthhelper.h"

class GoogleAccountsPlugin : public QQmlExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID "org.nemomobile.glacier.accounts.google")

public:
    void registerTypes(const char* uri) override
    {
        Q_ASSERT(QLatin1String(uri) == QLatin1String("org.nemomobile.glacier.accounts.google"));
        qmlRegisterType<GoogleAuthHelper>(uri, 1, 0, "GoogleAuthHelper");
    }
};

#include "plugin.moc"
