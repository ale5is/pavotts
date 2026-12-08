#pragma once
#include <QObject>
#include <QVariantList>
#include <QQueue>
#include <QPointer>
#include <QWebSocket>
#include <QTcpSocket>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QTimer>
#include <QElapsedTimer>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QSet>
#include <QJsonObject>
#include <QStringList>
#include <QNetworkRequest>
class ChatController final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(QString twitchStatus READ twitchStatus NOTIFY platformStatusesChanged)
    Q_PROPERTY(QString kickStatus READ kickStatus NOTIFY platformStatusesChanged)
    Q_PROPERTY(QString youtubeStatus READ youtubeStatus NOTIFY platformStatusesChanged)
    Q_PROPERTY(QVariantList messages READ messages NOTIFY messagesChanged)
    Q_PROPERTY(QString twitchChannel READ twitchChannel WRITE setTwitchChannel NOTIFY settingsChanged)
    Q_PROPERTY(QString youtubeChannel READ youtubeChannel WRITE setYoutubeChannel NOTIFY settingsChanged)
    Q_PROPERTY(QString kickChannel READ kickChannel WRITE setKickChannel NOTIFY settingsChanged)
    Q_PROPERTY(QString sessionId READ sessionId WRITE setSessionId NOTIFY settingsChanged)
    Q_PROPERTY(QString voice READ voice WRITE setVoice NOTIFY settingsChanged)
    Q_PROPERTY(QString character READ character WRITE setCharacter NOTIFY settingsChanged)
    Q_PROPERTY(QString blacklistText READ blacklistText NOTIFY settingsChanged)
    Q_PROPERTY(QString commandPrefix READ commandPrefix WRITE setCommandPrefix NOTIFY settingsChanged)
    Q_PROPERTY(double volume READ volume WRITE setVolume NOTIFY settingsChanged)
    Q_PROPERTY(bool connected READ connected NOTIFY connectionChanged)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(bool ttsEnabled READ ttsEnabled WRITE setTtsEnabled NOTIFY settingsChanged)
    Q_PROPERTY(bool overlayEnabled READ overlayEnabled NOTIFY settingsChanged)
    Q_PROPERTY(bool tickerEnabled READ tickerEnabled NOTIFY settingsChanged)
    Q_PROPERTY(int overlayFontSize READ overlayFontSize WRITE setOverlayFontSize NOTIFY settingsChanged)
    Q_PROPERTY(int tickerMessageDurationSeconds READ tickerMessageDurationSeconds WRITE setTickerMessageDurationSeconds NOTIFY settingsChanged)
    Q_PROPERTY(int tickerAnimationDurationMs READ tickerAnimationDurationMs WRITE setTickerAnimationDurationMs NOTIFY settingsChanged)
    Q_PROPERTY(int tickerBackgroundOpacity READ tickerBackgroundOpacity WRITE setTickerBackgroundOpacity NOTIFY settingsChanged)
    Q_PROPERTY(int tickerPosition READ tickerPosition WRITE setTickerPosition NOTIFY settingsChanged)
    Q_PROPERTY(int queuedSpeech READ queuedSpeech NOTIFY speakingChanged)
public:
    explicit ChatController(QObject *parent = nullptr);
    ~ChatController() override;
    QString status() const;
    QString twitchStatus() const;
    QString kickStatus() const;
    QString youtubeStatus() const;
    QVariantList messages() const;
    QString twitchChannel() const;
    QString youtubeChannel() const;
    QString kickChannel() const;
    QString sessionId() const;
    QString voice() const;
    QString character() const;
    QString blacklistText() const;
    QString commandPrefix() const;
    double volume() const;
    bool connected() const;
    bool speaking() const;
    bool ttsEnabled() const;
    bool overlayEnabled() const;
    bool tickerEnabled() const;
    int overlayFontSize() const;
    int tickerMessageDurationSeconds() const;
    int tickerAnimationDurationMs() const;
    int tickerBackgroundOpacity() const;
    int tickerPosition() const;
    int queuedSpeech() const;
    void setTwitchChannel(const QString &v);
    void setYoutubeChannel(const QString &v);
    void setKickChannel(const QString &v);
    void setSessionId(const QString &v);
    void setVoice(const QString &v);
    void setCharacter(const QString &v);
    void setCommandPrefix(const QString &v);
    void setVolume(double v);
    void setOverlayFontSize(int size);
    void setTickerMessageDurationSeconds(int seconds);
    void setTickerAnimationDurationMs(int milliseconds);
    void setTickerBackgroundOpacity(int opacity);
    void setTickerPosition(int position);
    void setTtsEnabled(bool enabled);
    Q_INVOKABLE void connectAll();
    Q_INVOKABLE void disconnectAll();
    Q_INVOKABLE void saveSettings();
    Q_INVOKABLE void testTts();
    Q_INVOKABLE void setOverlayEnabled(bool enabled);
    Q_INVOKABLE void setTickerEnabled(bool enabled);
    Q_INVOKABLE void keepWindowOnTop(QObject *windowObject);
    Q_INVOKABLE bool startWindowSystemMove(QObject *windowObject);
    Q_INVOKABLE void clearChat();
    Q_INVOKABLE void addBlacklist(const QString &name);
    Q_INVOKABLE void removeBlacklist(const QString &name);
    Q_INVOKABLE void clearBlacklist();
    Q_INVOKABLE void clearSpeechQueue();
    Q_INVOKABLE QString oauthHelp() const;
signals:
    void statusChanged();
    void platformStatusesChanged();
    void messagesChanged();
    void settingsChanged();
    void connectionChanged();
    void speakingChanged();
private:
    void loadSettings();
    void publishMessage(const QString &name, const QString &text, const QString &platform);
    void forwardToMinecraft(const QString &name, const QString &text, const QString &platform);
    void processForSpeech(const QString &name, const QString &text);
    void speakNext();
    void finishSpeech();
    void requestSpeech(const QString &text);
    void setStatus(const QString &platform, const QString &message);
    void connectTwitch();
    void connectKick();
    void connectYouTube();
    void monitorYouTubeReply(QNetworkReply *reply);
    void handleTwitchLine(const QString &line, QWebSocket *socket);
    void handleKickFrame(const QJsonObject &frame, QWebSocket *socket);
    void requestYouTubeResolveChannel(const QString &handle);
    void requestYouTubeChannelStreams(const QString &channelId);
    void requestYouTubeInitialContinuation(const QString &videoId, bool allowChannelFallback = true);
    void pollYouTube();
    void parseYouTubeResponse(const QJsonObject &root);
    void stopYouTube();
    void setConnectedState();
    void scheduleKickRetry(const QString &reason);
    void scheduleTwitchRetry(const QString &reason);
    QString m_status = QStringLiteral("Ingresá los datos y presioná CONECTAR.");
    QString m_twitchStatus = QStringLiteral("Sin iniciar.");
    QString m_kickStatus = QStringLiteral("Sin iniciar.");
    QString m_youtubeStatus = QStringLiteral("Sin iniciar.");
    QVariantList m_messages;
    QString m_twitchChannel, m_youtubeChannel, m_kickChannel, m_sessionId;
    QString m_voice = QStringLiteral("es_002"), m_character, m_commandPrefix;
    double m_volume = 1.0;
    int m_overlayFontSize = 13;
    int m_tickerMessageDurationSeconds = 12;
    int m_tickerAnimationDurationMs = 3500;
    int m_tickerBackgroundOpacity = 92;
    int m_tickerPosition = 0; // 0 = top, 1 = bottom
    QSet<QString> m_blacklist;
    QNetworkAccessManager m_network;
    QPointer<QTcpSocket> m_minecraftSocket;
    QQueue<QByteArray> m_minecraftFrames;
    QPointer<QWebSocket> m_twitchSocket, m_kickSocket;
    QPointer<QNetworkReply> m_youtubeReply, m_ttsReply;
    QTimer m_youtubeTimer, m_twitchRetryTimer, m_kickRetryTimer, m_twitchHandshakeTimer, m_kickHandshakeTimer, m_kickLeaseTimer, m_kickHeartbeatTimer;
    QElapsedTimer m_kickLastActivity;
    QString m_twitchBuffer, m_kickChannelId, m_kickChatroomId, m_youtubeApiKey, m_youtubeClientVersion, m_youtubeContinuation;
    QString m_youtubeResolvedChannelId, m_youtubeResolvedHandle;
    QJsonObject m_youtubeContext;
    int m_kickLookupAttempt = 0;
    QSet<QString> m_youtubeSeenIds, m_youtubeRejectedVideoIds;
    QQueue<QString> m_youtubeSeenOrder;
    int m_youtubePollDelay = 5000;
    bool m_stopping = false, m_connected = false, m_speaking = false, m_ttsEnabled = false, m_overlayEnabled = false, m_tickerEnabled = false;
    bool m_twitchRejected = false, m_twitchAuthenticated = false, m_kickSubscribed = false;
    bool m_kickUseGenericRealtime = false;
    bool m_kickConnectAcknowledged = false;
    bool m_youtubeConnected = false, m_youtubeBaselineReady = false;
    int m_twitchRetryDelay = 3000, m_kickRetryDelay = 3000;
    int m_kickLeaseTimeoutMs = 35 * 60 * 1000;
    quint64 m_connectionGeneration = 0;
    QQueue<QString> m_speechQueue;
    static constexpr int MaxSpeechQueue = 256;
    quint64 m_speechGeneration = 0;
    QMediaPlayer m_player;
    QAudioOutput m_audioOutput;
    QString m_currentAudioFile;
};
