#include "googleauthhelper.h"

#include <Accounts/Account>
#include <Accounts/Manager>
#include <Accounts/Service>
#include <SignOn/AuthSession>
#include <SignOn/Error>
#include <SignOn/Identity>
#include <SignOn/IdentityInfo>
#include <SignOn/SessionData>

#include <QVariantMap>

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QStandardPaths>

GoogleAuthHelper::GoogleAuthHelper(QObject *parent)
    : QObject(parent)
{
}

// Create per-account Buteo sync profiles from the installed templates.
// Buteo OOP runner registers a D-Bus service named
// "com.buteo.msyncd.plugin.<profileName>", so account suffixes must use
// "-<accountId>" rather than ".<accountId>" (a leading digit in the final
// D-Bus name element is invalid).
static void createGoogleSyncProfiles(Accounts::Manager &manager,
                                     Accounts::Account *account,
                                     int accountId)
{
    struct ProfileSpec {
        const char *templateName;
        const char *serviceName;
    };
    static const ProfileSpec specs[] = {
        { "google.Mail", "google-gmail" },
        { "google.Calendars", "google-calendars" },
        { "google.Contacts", "google-contacts" },
    };

    const QString dirPath = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation)
        + QStringLiteral("/system/privileged/msyncd/sync");
    if (!QDir().mkpath(dirPath)) {
        qWarning() << "GoogleAuthHelper: cannot create sync profile dir" << dirPath;
        return;
    }

    for (const auto &spec : specs) {
        const QString templateName = QString::fromLatin1(spec.templateName);
        const QString profileName = templateName + QLatin1Char('-') + QString::number(accountId);
        QFile src(QStringLiteral("/etc/buteo/profiles/sync/") + templateName + QStringLiteral(".xml"));
        if (!src.open(QIODevice::ReadOnly)) {
            qWarning() << "GoogleAuthHelper: sync profile template missing" << src.fileName();
            continue;
        }
        QString xml = QString::fromUtf8(src.readAll());
        src.close();

        static const QRegularExpression nameRe(QStringLiteral("(<profile\\s+name=\")[^\"]*(\"[^>]*type=\"sync\")"));
        xml.replace(nameRe, QStringLiteral("\\1") + profileName + QStringLiteral("\\2"));
        if (!xml.contains(QStringLiteral("name=\"accountid\""))) {
            static const QRegularExpression insertRe(QStringLiteral("(<profile[^>]*type=\"sync\"[^>]*>)"));
            xml.replace(insertRe, QStringLiteral("\\1\n    <key name=\"accountid\" value=\"%1\"/>").arg(accountId));
        }

        QFile dst(dirPath + QLatin1Char('/') + profileName + QStringLiteral(".xml"));
        if (!dst.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
            qWarning() << "GoogleAuthHelper: cannot write sync profile" << dst.fileName();
            continue;
        }
        dst.write(xml.toUtf8());
        dst.close();

        Accounts::Service srv = manager.service(QLatin1String(spec.serviceName));
        if (srv.isValid()) {
            account->selectService(srv);
            account->setValue(templateName + QStringLiteral("/profile_id"), profileName);
            account->syncAndBlock();
        }
        qWarning() << "GoogleAuthHelper: created sync profile" << profileName;
    }
    account->selectService(Accounts::Service());

    QDBusInterface iface(QStringLiteral("com.meego.msyncd"),
                         QStringLiteral("/synchronizer"),
                         QStringLiteral("com.meego.msyncd"));
    if (iface.isValid())
        iface.call(QStringLiteral("createSyncProfileForAccount"), accountId);
}

QVariantMap GoogleAuthHelper::readConfig(const QString &path) const
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return {};

    const QJsonDocument doc = QJsonDocument::fromJson(f.readAll());
    if (!doc.isObject())
        return {};

    return doc.object().toVariantMap();
}

void GoogleAuthHelper::beginSignIn(const QString &clientId,
                                   const QString &clientSecret,
                                   const QString &scope)
{
    m_clientId = clientId;
    m_clientSecret = clientSecret;

    SignOn::IdentityInfo info;
    info.setCaption(QStringLiteral("Google"));
    info.setMethod(QStringLiteral("oauth2"), QStringList() << QStringLiteral("web_server"));

    m_identity = SignOn::Identity::newIdentity(info, this);
    if (!m_identity) {
        emit signInFailed(QStringLiteral("Failed to create signon identity"));
        return;
    }

    m_session = m_identity->createSession(QStringLiteral("oauth2"));
    if (!m_session) {
        emit signInFailed(QStringLiteral("Failed to create signon session"));
        return;
    }

    connect(m_session, &SignOn::AuthSession::response, this, [this](const SignOn::SessionData &sessionData) {
        const QVariantMap data = sessionData.toMap();
        const QString accessToken = data.value(QStringLiteral("AccessToken")).toString();
        const QString refreshToken = data.value(QStringLiteral("RefreshToken")).toString();
        qWarning() << "GoogleAuthHelper: signon response, hasAccess=" << !accessToken.isEmpty()
                   << "hasRefresh=" << !refreshToken.isEmpty();
        if (accessToken.isEmpty()) {
            emit signInFailed(QStringLiteral("No access token in signon response"));
            return;
        }
        // Persist identity so we can attach it to the account.
        if (m_identity) {
            SignOn::IdentityInfo info;
            info.setCaption(QStringLiteral("Google"));
            info.setMethod(QStringLiteral("oauth2"), QStringList() << QStringLiteral("web_server"));
            if (!refreshToken.isEmpty())
                info.setSecret(refreshToken);
            m_identity->storeCredentials(info);
        }
        emit signInSucceeded(accessToken, refreshToken);
    });

    connect(m_session, &SignOn::AuthSession::error, this, [this](const SignOn::Error &err) {
        qWarning() << "GoogleAuthHelper: signon error" << err.type() << err.message();
        emit signInFailed(err.message());
    });

    QVariantMap params;
    params[QStringLiteral("Host")] = QStringLiteral("accounts.google.com");
    params[QStringLiteral("AuthHost")] = QStringLiteral("accounts.google.com");
    params[QStringLiteral("AuthPath")] = QStringLiteral("/o/oauth2/v2/auth?access_type=offline&prompt=consent");
    params[QStringLiteral("TokenHost")] = QStringLiteral("oauth2.googleapis.com");
    params[QStringLiteral("TokenPath")] = QStringLiteral("/token");
    params[QStringLiteral("RedirectUri")] = QStringLiteral("http://localhost:8080/");
    params[QStringLiteral("ResponseType")] = QStringLiteral("code");
    params[QStringLiteral("ClientId")] = clientId;
    params[QStringLiteral("ClientSecret")] = clientSecret;
    params[QStringLiteral("Scope")] = scope.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    params[QStringLiteral("ForceTokenRefresh")] = true;

    qWarning() << "GoogleAuthHelper: starting signon oauth2 session";
    m_session->process(SignOn::SessionData(params), QStringLiteral("web_server"));
}

bool GoogleAuthHelper::attachToAccount(int accountId,
                                       const QString &serviceName,
                                       const QString &clientId,
                                       const QString &clientSecret,
                                       const QString &accessToken,
                                       const QString &refreshToken)
{
    Q_UNUSED(clientId)
    Q_UNUSED(clientSecret)
    Q_UNUSED(accessToken)
    Q_UNUSED(refreshToken)

    Accounts::Manager *manager = new Accounts::Manager(this);
    Accounts::Account *account = manager->account(accountId);
    if (!account) {
        qWarning() << "GoogleAuthHelper: attachToAccount: account not found" << accountId;
        return false;
    }

    Accounts::Service service = manager->service(serviceName);
    if (!service.isValid()) {
        qWarning() << "GoogleAuthHelper: attachToAccount: service not found" << serviceName;
        return false;
    }

    SignOn::Identity *identity = m_identity;
    if (!identity) {
        quint32 credentialsId = account->credentialsId();
        if (credentialsId != 0)
            identity = SignOn::Identity::existingIdentity(credentialsId, this);
    }

    if (!identity) {
        qWarning() << "GoogleAuthHelper: attachToAccount: no identity";
        return false;
    }

    auto attach = [account, service, accountId](quint32 id) {
        qWarning() << "GoogleAuthHelper: attaching identity" << id << "to account" << accountId;
        account->selectService(service);
        account->setCredentialsId(id);
        account->selectService(Accounts::Service());
        account->setCredentialsId(id);
        account->syncAndBlock();
    };

    const quint32 id = identity->id();
    if (id != 0) {
        attach(id);
        return true;
    }

    connect(identity, &SignOn::Identity::credentialsStored, this, [attach](quint32 id) {
        attach(id);
    });
    connect(identity, &SignOn::Identity::error, this, [](const SignOn::Error &err) {
        qWarning() << "GoogleAuthHelper: identity store error" << err.type() << err.message();
    });
    return true;
}

bool GoogleAuthHelper::storeTokens(int accountId,
                                   const QString &serviceName,
                                   const QString &clientId,
                                   const QString &clientSecret,
                                   const QString &accessToken,
                                   const QString &refreshToken)
{
    Q_UNUSED(clientId)
    Q_UNUSED(clientSecret)
    Q_UNUSED(accessToken)

    qWarning() << "GoogleAuthHelper::storeTokens accountId=" << accountId << "service=" << serviceName
               << "hasRefresh=" << !refreshToken.isEmpty() << "hasAccess=" << !accessToken.isEmpty();

    Accounts::Manager manager;
    Accounts::Account *account = manager.account(accountId);
    if (!account) {
        qWarning() << "GoogleAuthHelper: account not found" << accountId;
        return false;
    }

    Accounts::Service service = manager.service(serviceName);
    if (!service.isValid()) {
        qWarning() << "GoogleAuthHelper: service not found" << serviceName;
        return false;
    }

    account->selectService(service);

    quint32 credentialsId = account->credentialsId();
    if (credentialsId == 0) {
        account->selectService(Accounts::Service());
        credentialsId = account->credentialsId();
        account->selectService(service);
    }

    SignOn::Identity *identity = nullptr;
    if (credentialsId != 0)
        identity = SignOn::Identity::existingIdentity(credentialsId, this);

    SignOn::IdentityInfo info;
    info.setCaption(QStringLiteral("Google"));
    info.setMethod(QStringLiteral("oauth2"), QStringList() << QStringLiteral("web_server"));

    if (!refreshToken.isEmpty())
        info.setSecret(refreshToken);

    if (!identity)
        identity = SignOn::Identity::newIdentity(info, this);

    if (!identity) {
        qWarning() << "GoogleAuthHelper: failed to create identity";
        return false;
    }

    QObject::connect(identity, &SignOn::Identity::credentialsStored, this,
                     [this, account, service, accountId, clientId, clientSecret,
                      accessToken, refreshToken](quint32 id) {
        qWarning() << "GoogleAuthHelper: credentials stored, id=" << id << "accountId=" << accountId;
        account->selectService(service);
        account->setCredentialsId(id);
        account->selectService(Accounts::Service());
        account->setCredentialsId(id);
        account->syncAndBlock();

        createGoogleSyncProfiles(*account->manager(), account, accountId);

        if (accessToken.isEmpty() || refreshToken.isEmpty())
            return;

        // Seed the signon oauth2 plugin token store so QMF IMAP/SMTP
        // (glacier-gsync mail credentials plugin) can refresh tokens
        // without launching signon-ui.
        SignOn::Identity *stored = SignOn::Identity::existingIdentity(id, this);
        if (!stored)
            return;
        SignOn::AuthSessionP session = stored->createSession(QStringLiteral("oauth2"));
        if (!session)
            return;
        QVariantMap provided;
        provided[QStringLiteral("AccessToken")] = accessToken;
        provided[QStringLiteral("RefreshToken")] = refreshToken;
        provided[QStringLiteral("ExpiresIn")] = 3600;

        QVariantMap params;
        params[QStringLiteral("Host")] = QStringLiteral("accounts.google.com");
        params[QStringLiteral("AuthPath")] = QStringLiteral("o/oauth2/auth?access_type=offline");
        params[QStringLiteral("TokenPath")] = QStringLiteral("o/oauth2/token");
        params[QStringLiteral("RedirectUri")] = QStringLiteral("http://127.0.0.1");
        params[QStringLiteral("ResponseType")] = QStringLiteral("code");
        params[QStringLiteral("ClientId")] = clientId;
        params[QStringLiteral("ClientSecret")] = clientSecret;
        params[QStringLiteral("ProvidedTokens")] = provided;
        params[QStringLiteral("UiPolicy")] = static_cast<int>(SignOn::NoUserInteractionPolicy);

        connect(session, &SignOn::AuthSession::response, this, [](const SignOn::SessionData &) {
            qWarning() << "GoogleAuthHelper: signon oauth2 tokens seeded";
        });
        connect(session, &SignOn::AuthSession::error, this, [](const SignOn::Error &err) {
            qWarning() << "GoogleAuthHelper: signon oauth2 seed error" << err.type() << err.message();
        });
        session->process(SignOn::SessionData(params), QStringLiteral("web_server"));
    });
    QObject::connect(identity, &SignOn::Identity::error, this, [](const SignOn::Error &err) {
        qWarning() << "GoogleAuthHelper: identity error" << err.type() << err.message();
    });

    identity->storeCredentials(info);
    return true;
}
