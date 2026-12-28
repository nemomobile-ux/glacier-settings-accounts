// SPDX-FileCopyrightText: 2013 - 2023 Jolla Ltd.
// SPDX-FileCopyrightText: 2020 Open Mobile Platform LLC.
// SPDX-FileCopyrightText: 2024 - 2025 Jolla Mobile Ltd
//
// SPDX-License-Identifier: BSD-3-Clause

#include <QQmlExtensionPlugin>
#include <QQmlEngine>
#include <QtQml>

#include <QTranslator>
#include <QGuiApplication>
#include <QLocale>

#include "globalaccountmanager_p.h"

#include "account.h"
#include "accountmanager.h"
#include "accountmodel.h"
#include "provider.h"
#include "providermodel.h"
#include "service.h"
#include "servicetype.h"
#include "servicemodel.h"
#include "signinparameters.h"
#include "accountauthenticator.h"
#include "accountvalue.h"

#ifdef HAVE_BUTEO
#include "accountsyncmanager.h"
#include "accountsyncoptions.h"
#endif

// using custom translator so it gets properly removed from qApp when engine is deleted
class AppTranslator: public QTranslator
{
    Q_OBJECT
public:
    AppTranslator(QObject *parent)
        : QTranslator(parent)
    {
        qApp->installTranslator(this);
    }

    virtual ~AppTranslator()
    {
        qApp->removeTranslator(this);
    }
};


class GlacierAccountsPlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID "org.nemomobile.glacier.accounts")

public:

    void initializeEngine(QQmlEngine *engine, const char *uri)
    {
        Q_UNUSED(uri)
        Q_ASSERT(QLatin1String(uri) == QLatin1String("Glacier.Accounts"));

        AppTranslator *engineeringEnglish = new AppTranslator(engine);
        AppTranslator *translator = new AppTranslator(engine);
        engineeringEnglish->load("glacier_components_accounts_qt6_eng_en", "/usr/share/translations");
        translator->load(QLocale(), "glacier_components_accounts_qt6", "-", "/usr/share/translations");
    }

    virtual void registerTypes(const char *uri)
    {
        Q_UNUSED(uri)
        Q_ASSERT(QLatin1String(uri) == QLatin1String("Glacier.Accounts"));

        qmlRegisterType<Account>("Glacier.Accounts", 1, 0, "Account");
        qmlRegisterType<AccountManager>("Glacier.Accounts", 1, 0, "AccountManager");
        qmlRegisterType<AccountModel>("Glacier.Accounts", 1, 0, "AccountModel");
        qmlRegisterType<Provider>("Glacier.Accounts", 1, 0, "Provider");
        qmlRegisterType<ProviderModel>("Glacier.Accounts", 1, 0, "ProviderModel");
        qmlRegisterType<Service>("Glacier.Accounts", 1, 0, "Service");
        qmlRegisterType<ServiceType>("Glacier.Accounts", 1, 0, "ServiceType");
        qmlRegisterType<ServiceModel>("Glacier.Accounts", 1, 0, "ServiceModel");
        qmlRegisterType<SignInParameters>("Glacier.Accounts", 1, 0, "SignInParameters");
#ifdef HAVE_BUTEO
        qmlRegisterType<AccountSyncManager>("Glacier.Accounts", 1, 0, "AccountSyncManager");
        qmlRegisterType<AccountSyncOptions>("Glacier.Accounts", 1, 0, "AccountSyncOptions");
        qmlRegisterType<AccountSyncSchedule>("Glacier.Accounts", 1, 0, "AccountSyncSchedule");
#endif
        qmlRegisterType<AccountAuthenticator>("Glacier.Accounts", 1, 0, "AccountAuthenticator");
        qmlRegisterUncreatableType<AccountAuthenticatorCredentials>("Glacier.Accounts", 1, 0,
                                                                    "AccountAuthenticatorCredentials", "");
        qmlRegisterType<AccountValue>("Glacier.Accounts", 1, 0, "AccountValue");
    }
};

#include "plugin.moc"
