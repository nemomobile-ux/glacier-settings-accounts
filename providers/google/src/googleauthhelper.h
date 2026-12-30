#ifndef GOOGLEAUTHHELPER_H
#define GOOGLEAUTHHELPER_H

#include <QObject>
#include <QVariantMap>

#include <SignOn/Identity>
#include <SignOn/AuthSession>

class GoogleAuthHelper : public QObject
{
    Q_OBJECT
public:
    explicit GoogleAuthHelper(QObject *parent = nullptr);

    Q_INVOKABLE QVariantMap readConfig(const QString &path = QStringLiteral("/etc/glacier-accounts/google-oauth.json")) const;

    // Standard signon flow: lets signon-ui/oauth2 plugin handle auth and token caching.
    Q_INVOKABLE void beginSignIn(const QString &clientId,
                                 const QString &clientSecret,
                                 const QString &scope);

    Q_INVOKABLE bool attachToAccount(int accountId,
                                     const QString &serviceName,
                                     const QString &clientId,
                                     const QString &clientSecret,
                                     const QString &accessToken,
                                     const QString &refreshToken);

    Q_INVOKABLE bool storeTokens(int accountId,
                                 const QString &serviceName,
                                 const QString &clientId,
                                 const QString &clientSecret,
                                 const QString &accessToken,
                                 const QString &refreshToken);

signals:
    void signInSucceeded(const QString &accessToken, const QString &refreshToken);
    void signInFailed(const QString &error);

private:
    SignOn::Identity *m_identity = nullptr;
    SignOn::AuthSession *m_session = nullptr;
    QString m_clientId;
    QString m_clientSecret;
};

#endif // GOOGLEAUTHHELPER_H
