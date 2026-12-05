import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: window
    Component.onCompleted: { chat.setOverlayEnabled(chat.overlayEnabled); chat.setTickerEnabled(chat.tickerEnabled); chat.setTtsEnabled(chat.ttsEnabled) }
    width: 1280
    height: 720
    minimumWidth: 360
    minimumHeight: 620
    visible: true
    title: "PavoTTS — Chat nativo"
    color: "#0b1019"
    property bool settingsPage: true
    property bool compact: width < 760

    function keepFocusedFieldVisible() {
        var item = window.activeFocusItem
        if (!item || !settingsPage || !settingsFlickable.visible)
            return

        var viewportHeight = settingsFlickable.height
        var keyboard = Qt.inputMethod.keyboardRectangle
        if (Qt.inputMethod.visible && keyboard.height > 0) {
            var keyboardTop = settingsFlickable.mapFromItem(window.contentItem, 0, keyboard.y).y
            viewportHeight = Math.max(0, Math.min(viewportHeight, keyboardTop))
        }

        if (viewportHeight <= 0)
            return

        var point = item.mapToItem(settingsFlickable.contentItem, 0, 0)
        var itemTop = point.y
        var itemBottom = point.y + item.height
        var visibleTop = settingsFlickable.contentY
        var visibleBottom = visibleTop + viewportHeight - 24
        var targetY = settingsFlickable.contentY

        if (itemBottom > visibleBottom)
            targetY = itemBottom - viewportHeight + 40
        else if (itemTop < visibleTop)
            targetY = itemTop - 20

        targetY = Math.max(0, Math.min(settingsFlickable.contentHeight - viewportHeight, targetY))
        settingsFlickable.contentY = targetY
    }

    function scheduleFocusedFieldScroll() {
        focusScrollTimer.restart()
    }

    onActiveFocusItemChanged: {
        Qt.callLater(function() { window.scheduleFocusedFieldScroll() })
    }

    Timer {
        id: focusScrollTimer
        interval: 350
        repeat: false
        onTriggered: window.keepFocusedFieldVisible()
    }

    Window {
        id: desktopChatOverlay
        property bool expanded: false
        property real savedBubbleX: Screen.width - 92
        property real savedBubbleY: 84
        visible: Qt.platform.os !== "android" && chat.overlayEnabled
        transientParent: null
        width: expanded ? 390 : 68
        height: expanded ? 470 : 68
        x: savedBubbleX
        y: savedBubbleY
        color: "transparent"
        title: "PavoTTS — Chat flotante"
        flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

        function clampToScreen() {
            x = Math.max(0, Math.min(Screen.width - width, x))
            y = Math.max(0, Math.min(Screen.height - height, y))
        }

        function expandFromBubble() {
            if (expanded)
                return
            savedBubbleX = x
            savedBubbleY = y
            expanded = true
            x = Math.max(0, Math.min(Screen.width - width, savedBubbleX + 68 - width))
            y = Math.max(0, Math.min(Screen.height - height, savedBubbleY))
            show()
            raise()
            requestActivate()
        }

        function collapseToBubble() {
            if (!expanded)
                return
            expanded = false
            x = Math.max(0, Math.min(Screen.width - 68, savedBubbleX))
            y = Math.max(0, Math.min(Screen.height - 68, savedBubbleY))
        }

        onVisibleChanged: {
            if (visible)
                Qt.callLater(function() { chat.keepWindowOnTop(desktopChatOverlay) })
        }

        onActiveChanged: {
            if (!active && expanded)
                collapseToBubble()
        }

        Rectangle {
            anchors.fill: parent
            radius: desktopChatOverlay.expanded ? 16 : width / 2
            color: desktopChatOverlay.expanded ? "#ed101925" : "#ed2388e8"
            border.color: desktopChatOverlay.expanded ? "#43536a" : "#8cc8ff"
            border.width: 1

            Behavior on radius { NumberAnimation { duration: 140 } }

            Item {
                anchors.fill: parent
                visible: !desktopChatOverlay.expanded

                Text {
                    anchors.centerIn: parent
                    text: "P"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 30
                }

                Rectangle {
                    width: 13
                    height: 13
                    radius: 7
                    color: chat.connected ? "#50e3a4" : "#ffc078"
                    border.color: "#142033"
                    border.width: 2
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                }

                DragHandler {
                    id: bubbleDragHandler
                    target: null
                    acceptedButtons: Qt.LeftButton
                    onActiveChanged: {
                        if (active) {
                            chat.startWindowSystemMove(desktopChatOverlay)
                        } else {
                            Qt.callLater(function() {
                                desktopChatOverlay.clampToScreen()
                            })
                        }
                    }
                }

                TapHandler {
                    id: bubbleTapHandler
                    acceptedButtons: Qt.LeftButton
                    onTapped: desktopChatOverlay.expandFromBubble()
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 9
                visible: desktopChatOverlay.expanded

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 9
                        color: "#2388e8"
                        Text { anchors.centerIn: parent; text: "P"; color: "white"; font.bold: true }
                    }
                    ColumnLayout {
                        spacing: 0
                        Label { text: "PavoTTS · CHAT EN VIVO"; color: "white"; font.bold: true; font.pixelSize: 12 }
                        Label { text: chat.connected ? "Conectado" : "Esperando conexión"; color: "#9aacc2"; font.pixelSize: 10 }
                    }
                    Item { Layout.fillWidth: true }
                    ToolButton {
                        text: "—"
                        font.pixelSize: 19
                        onClicked: desktopChatOverlay.collapseToBubble()
                    }
                    DragHandler {
                        target: null
                        onActiveChanged: {
                            if (active) {
                                chat.startWindowSystemMove(desktopChatOverlay)
                            } else {
                                Qt.callLater(function() {
                                    desktopChatOverlay.clampToScreen()
                                    desktopChatOverlay.savedBubbleX = Math.max(0, Math.min(Screen.width - 68, desktopChatOverlay.x + desktopChatOverlay.width - 68))
                                    desktopChatOverlay.savedBubbleY = Math.max(0, Math.min(Screen.height - 68, desktopChatOverlay.y))
                                })
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#344256" }

                ListView {
                    id: overlayMessageList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 7
                    model: chat.messages.slice(-8)
                    delegate: Rectangle {
                        required property var modelData
                        width: ListView.view.width
                        height: overlayMessageText.implicitHeight + 38
                        radius: 9
                        color: "#d91b293a"
                        border.color: "#33465e"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 9
                            spacing: 4
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 7
                                Rectangle {
                                    radius: 5
                                    color: modelData.platform === "Twitch" ? "#39265b" : (modelData.platform === "Kick" ? "#164a35" : "#572b32")
                                    implicitWidth: overlayPlatform.implicitWidth + 12
                                    implicitHeight: 21
                                    Label {
                                        id: overlayPlatform
                                        anchors.centerIn: parent
                                        text: modelData.platform.toUpperCase()
                                        color: modelData.platform === "Twitch" ? "#d2b7ff" : (modelData.platform === "Kick" ? "#8bf0bd" : "#ffaaaa")
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                }
                                Label { text: modelData.name; color: "white"; font.bold: true; font.pixelSize: Math.max(10, chat.overlayFontSize - 1); elide: Text.ElideRight; Layout.fillWidth: true }
                                Label { text: modelData.time; color: "#8194aa"; font.pixelSize: 9 }
                            }
                            Label {
                                id: overlayMessageText
                                Layout.fillWidth: true
                                text: modelData.text
                                color: "#f0f5fc"
                                wrapMode: Text.Wrap
                                maximumLineCount: 4
                                elide: Text.ElideRight
                                font.pixelSize: chat.overlayFontSize
                            }
                        }
                    }
                    onCountChanged: Qt.callLater(function() { overlayMessageList.positionViewAtEnd() })
                }

                Label {
                    Layout.fillWidth: true
                    text: chat.messages.length === 0 ? "Los mensajes aparecerán acá cuando conectes tus canales." : "Hacé clic fuera para volver a la burbuja."
                    color: "#8295ad"
                    font.pixelSize: 10
                }
            }
        }
    }

    Window {
        id: desktopTicker
        function removeTickerMessage(messageId) {
            for (let i = 0; i < tickerMessages.count; ++i) {
                if (tickerMessages.get(i).messageId === messageId) {
                    tickerMessages.remove(i)
                    return
                }
            }
        }

        visible: Qt.platform.os !== "android" && chat.tickerEnabled
        transientParent: null
        x: 0
        y: chat.tickerPosition === 0 ? 0 : Math.max(0, Screen.height - height)
        width: Screen.width
        height: 42
        // Transparencia original del ticker: el alfa se aplica al panel,
        // no a la ventana completa ni mediante efectos nativos de Windows.
        color: "transparent"
        title: "PavoTTS — Mensajes en línea"
        flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
        onVisibleChanged: {
            if (visible)
                Qt.callLater(function() { tickerPanel.syncTickerHistory() })
        }

        Rectangle {
            id: tickerPanel
            anchors.fill: parent
            // Fondo semitransparente original, controlado por el deslizador.
            color: Qt.rgba(16 / 255, 25 / 255, 37 / 255, chat.tickerBackgroundOpacity / 100)
            border.color: Qt.rgba(67 / 255, 83 / 255, 106 / 255, chat.tickerBackgroundOpacity / 100)
            radius: 8
            clip: true

            ListModel {
                id: tickerMessages
            }

            property int nextTickerMessageId: 1
            // Keep duplicate detection constant-time during fast chat bursts.
            property var knownTickerMessageKeys: ({})
            property var tickerMessageKeyOrder: []
            // Serialize insertions: ListView's add transition cannot animate several
            // delegates from the same right edge at the same time without overlap.
            property var pendingTickerMessages: []
            property bool tickerInsertionActive: false

            Timer {
                id: tickerInsertionTimer
                interval: Math.max(1, chat.tickerAnimationDurationMs)
                repeat: false
                onTriggered: {
                    tickerPanel.tickerInsertionActive = false
                    tickerPanel.appendNextTickerMessage()
                }
            }

            function appendNextTickerMessage() {
                if (tickerInsertionActive || pendingTickerMessages.length === 0)
                    return

                const message = pendingTickerMessages.shift()
                // At capacity, remove the first visible (oldest) ticker item.
                // Keep the newer messages and make room for the incoming one.
                if (tickerMessages.count >= 100)
                    tickerMessages.remove(0)

                tickerInsertionActive = true
                tickerMessages.append({
                    messageId: nextTickerMessageId++,
                    platform: message.platform || "",
                    name: message.name || "",
                    text: message.text || ""
                })
                // Follow the newest item. The content offset animates the existing
                // row left while the new delegate enters from the right edge.
                Qt.callLater(function() {
                    tickerList.positionViewAtEnd()
                })
                tickerInsertionTimer.start()
            }

            function tickerMessageKey(message) {
                return JSON.stringify([
                    message.platform || "",
                    message.time || "",
                    message.name || "",
                    message.text || ""
                ])
            }

            function enqueueTickerMessage(message) {
                const key = tickerMessageKey(message)
                if (knownTickerMessageKeys[key] === true)
                    return

                knownTickerMessageKeys[key] = true
                tickerMessageKeyOrder.push(key)
                if (tickerMessageKeyOrder.length > 256) {
                    const expiredKey = tickerMessageKeyOrder.shift()
                    delete knownTickerMessageKeys[expiredKey]
                }

                // Queue incoming messages in arrival order. Only one delegate may
                // run its right-to-left entrance transition at a time.
                if (pendingTickerMessages.length >= 100)
                    pendingTickerMessages.pop()
                pendingTickerMessages.push({
                    platform: message.platform || "",
                    name: message.name || "",
                    text: message.text || ""
                })
                appendNextTickerMessage()
            }

            function syncTickerHistory() {
                const history = chat.messages
                for (let i = 0; i < history.length; ++i)
                    enqueueTickerMessage(history[i])

                // Keep the newest messages visible after the initial history is loaded.
                Qt.callLater(function() {
                    tickerList.forceLayout()
                    tickerList.positionViewAtEnd()
                })
            }

            Component.onCompleted: Qt.callLater(function() {
                tickerPanel.syncTickerHistory()
            })

            Connections {
                target: chat
                function onMessagesChanged() {
                    // The initial history is synchronized when the ticker becomes visible.
                    // While visible, process only the newly appended message.
                    if (!desktopTicker.visible)
                        return
                    const history = chat.messages
                    if (history.length > 0)
                        tickerPanel.enqueueTickerMessage(history[history.length - 1])
                }
            }

            ListView {
                id: tickerList
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                orientation: ListView.Horizontal
                spacing: 18
                clip: true
                model: tickerMessages
                boundsBehavior: Flickable.StopAtBounds
                interactive: false
                cacheBuffer: width

                // Smoothly move the row left as newer messages arrive.
                Behavior on contentX {
                    NumberAnimation {
                        duration: Math.min(500, Math.max(180, chat.tickerAnimationDurationMs))
                        easing.type: Easing.OutCubic
                    }
                }

                // Each new item starts at the visible right edge, then settles into
                // its natural position after the older items have shifted left.
                add: Transition {
                    NumberAnimation {
                        properties: "x"
                        from: tickerList.contentX + tickerList.width
                        duration: chat.tickerAnimationDurationMs
                        easing.type: Easing.Linear
                    }
                }
                // Al desaparecer uno, los que siguen se desplazan hacia el borde izquierdo.
                displaced: Transition {
                    NumberAnimation {
                        properties: "x"
                        duration: 350
                        easing.type: Easing.OutCubic
                    }
                }

                delegate: Item {
                    id: tickerDelegate
                    required property int index
                    required property int messageId
                    required property string platform
                    required property string name
                    required property string text
                    // Ancho natural: los mensajes quedan en fila, uno detrás del otro.
                    width: tickerPlatform.implicitWidth + tickerMessageText.implicitWidth + 12
                    height: tickerList.height
                    opacity: 1

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0
                        Text {
                            id: tickerPlatform
                            text: tickerDelegate.platform
                            color: tickerDelegate.platform === "YouTube" ? "#ff3333"
                                   : tickerDelegate.platform === "Twitch" ? "#a970ff"
                                   : tickerDelegate.platform === "Kick" ? "#53d769" : "white"
                            font.pixelSize: 17
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }
                        Text {
                            id: tickerMessageText
                            text: "  " + tickerDelegate.name + ": " + tickerDelegate.text
                            color: "white"
                            font.pixelSize: 17
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Timer {
                        id: messageLifetime
                        interval: Math.max(1, chat.tickerMessageDurationSeconds) * 1000
                        repeat: false
                        running: desktopTicker.visible
                        onTriggered: tickerFade.start()
                    }

                    NumberAnimation {
                        id: tickerFade
                        target: tickerDelegate
                        property: "opacity"
                        to: 0
                        duration: 500
                        easing.type: Easing.OutCubic
                        onFinished: desktopTicker.removeTickerMessage(tickerDelegate.messageId)
                    }
                }
            }
        }
    }

    Connections {
        target: Qt.inputMethod
        function onVisibleChanged() {
            if (Qt.inputMethod.visible)
                Qt.callLater(function() { window.scheduleFocusedFieldScroll() })
        }
    }

    component Panel: Rectangle {
        radius: 16
        color: "#141d2b"
        border.color: "#26354a"
        border.width: 1
    }
    component Field: TextField {
        Layout.fillWidth: true
        implicitHeight: 46
        color: "#f3f6fb"
        placeholderTextColor: "#8392a8"
        leftPadding: 14
        rightPadding: 14
        background: Rectangle {
            radius: 9
            color: "#0d1521"
            border.color: parent.activeFocus ? "#36a3ff" : "#2a3b51"
        }
    }
    component ActionButton: Button {
        implicitHeight: 44
        contentItem: Text {
            text: parent.text
            color: "#ffffff"
            font.pixelSize: 14
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 9
            color: parent.down ? "#176fc1" : (parent.enabled ? "#2388e8" : "#344154")
        }
    }

    header: Rectangle {
        color: "#111a27"
        height: 68
        border.color: "#26354a"
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            spacing: 12
            Rectangle {
                width: 38
                height: 38
                radius: 11
                color: "#2388e8"
                Text { anchors.centerIn: parent; text: "P"; color: "white"; font.bold: true; font.pixelSize: 22 }
            }
            ColumnLayout {
                spacing: 0
                Text { text: "PavoTTS"; color: "white"; font.bold: true; font.pixelSize: 19 }
                Text { text: "CHAT MULTIPLATAFORMA"; color: "#8da2bd"; font.pixelSize: 9; font.letterSpacing: 1.5 }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                radius: 20
                color: chat.connected ? "#123b32" : "#342b24"
                implicitWidth: stateLabel.implicitWidth + 22
                implicitHeight: 30
                Text {
                    id: stateLabel
                    anchors.centerIn: parent
                    text: chat.connected ? "● CONECTADO" : "● DESCONECTADO"
                    color: chat.connected ? "#59e0b0" : "#ffc078"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: compact ? 12 : 22
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Button {
                text: "⚙  Configuración"
                checkable: true
                checked: settingsPage
                onClicked: settingsPage = true
                palette.button: "#1b293a"
                palette.buttonText: "#f0f5fc"
                background: Rectangle {
                    radius: 9
                    color: "#1b293a"
                    border.color: parent.checked ? "#2388e8" : "#34465d"
                    border.width: parent.checked ? 2 : 1
                }
                contentItem: Text {
                    text: parent.text
                    color: "#f0f5fc"
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Button {
                text: "☰  Chat en vivo"
                checkable: true
                checked: !settingsPage
                onClicked: settingsPage = false
                palette.button: "#1b293a"
                palette.buttonText: "#f0f5fc"
                background: Rectangle {
                    radius: 9
                    color: "#1b293a"
                    border.color: parent.checked ? "#2388e8" : "#34465d"
                    border.width: parent.checked ? 2 : 1
                }
                contentItem: Text {
                    text: parent.text
                    color: "#f0f5fc"
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Item { Layout.fillWidth: true }
             ActionButton {
                text: chat.connected ? "Desconectar" : "Conectar"
                onClicked: chat.connected ? chat.disconnectAll() : chat.connectAll()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3
            Label {
                Layout.fillWidth: true
                text: chat.status
                color: "#9fb2ca"
                wrapMode: Text.Wrap
                font.pixelSize: 12
            }
            Label {
                Layout.fillWidth: true
                text: "Twitch: " + chat.twitchStatus + "   |   Kick: " + chat.kickStatus + "   |   YouTube: " + chat.youtubeStatus
                color: "#7f91a8"
                wrapMode: Text.Wrap
                font.pixelSize: 10
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: settingsPage ? 0 : 1

            Flickable {
                id: settingsFlickable
                clip: true
                contentWidth: width
                contentHeight: settingsColumn.implicitHeight
                ScrollBar.vertical: ScrollBar {}
                ColumnLayout {
                    id: settingsColumn
                    width: parent.width
                    spacing: 14

                    GridLayout {
                        Layout.fillWidth: true
                        columns: compact ? 1 : 2
                        columnSpacing: 14
                        rowSpacing: 14

                        Panel {
                            Layout.fillWidth: true
                            implicitHeight: twitchColumn.implicitHeight + 28
                            ColumnLayout {
                                id: twitchColumn
                                anchors.fill: parent
                                anchors.margins: 14
                                Label { text: "TWITCH"; color: "#b78cff"; font.bold: true; font.letterSpacing: 1.2 }
                                Field { placeholderText: "Nombre del canal (ej. ale5is14)"; text: chat.twitchChannel; onTextEdited: chat.twitchChannel = text }
                                Label { text: "Lectura anónima por IRC/WebSocket. Solo lectura; algunos canales o restricciones pueden impedir el acceso."; color: "#7f91a8"; font.pixelSize: 10; wrapMode: Text.Wrap }
                            }
                        }

                        Panel {
                            Layout.fillWidth: true
                            implicitHeight: youtubeColumn.implicitHeight + 28
                            ColumnLayout {
                                id: youtubeColumn
                                anchors.fill: parent
                                anchors.margins: 14
                                Label { text: "YOUTUBE LIVE"; color: "#ff7777"; font.bold: true; font.letterSpacing: 1.2 }
                                Field { placeholderText: "Canal o @handle (ej. @ale5is)"; text: chat.youtubeChannel; onTextEdited: chat.youtubeChannel = text }
                                Label { text: "Lectura del chat en vivo mediante InnerTube."; color: "#7f91a8"; font.pixelSize: 10; wrapMode: Text.Wrap }
                            }
                        }

                        Panel {
                            Layout.fillWidth: true
                            implicitHeight: kickColumn.implicitHeight + 28
                            ColumnLayout {
                                id: kickColumn
                                anchors.fill: parent
                                anchors.margins: 14
                                Label { text: "KICK"; color: "#65e6a6"; font.bold: true; font.letterSpacing: 1.2 }
                                Field { placeholderText: "Canal de Kick"; text: chat.kickChannel; onTextEdited: chat.kickChannel = text }
                                Label { text: "Negociación REST y chat realtime Centrifugo."; color: "#7f91a8"; font.pixelSize: 10; wrapMode: Text.Wrap }
                            }
                        }

                        Panel {
                            Layout.fillWidth: true
                            implicitHeight: ttsColumn.implicitHeight + 28
                            ColumnLayout {
                                id: ttsColumn
                                anchors.fill: parent
                                anchors.margins: 14
                                Label { text: "VOZ Y LECTURA"; color: "#62c4ff"; font.bold: true; font.letterSpacing: 1.2 }
                                Field { placeholderText: "TikTok Session ID"; echoMode: TextInput.Password; text: chat.sessionId; onTextEdited: chat.sessionId = text }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Field { placeholderText: "Voz (es_002)"; text: chat.voice; onTextEdited: chat.voice = text }
                                    Field { Layout.maximumWidth: 110; placeholderText: "Prefijo"; text: chat.character; onTextEdited: chat.character = text }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Label { text: "Volumen"; color: "#cbd6e5" }
                                    Slider { Layout.fillWidth: true; from: 0; to: 1; value: chat.volume; onMoved: chat.volume = value }
                                    Label { text: Math.round(chat.volume * 100) + "%"; color: "white"; Layout.minimumWidth: 42 }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Switch {
                                        text: chat.ttsEnabled ? "TTS activado" : "Activar TTS"
                                        checked: chat.ttsEnabled
                                        onToggled: chat.ttsEnabled = checked
                                    }
                                    Item { Layout.fillWidth: true }
                                    Label { text: chat.queuedSpeech + " en cola"; color: "#91a4bd"; font.pixelSize: 11 }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    ActionButton { text: "Probar voz"; enabled: chat.ttsEnabled; onClicked: chat.testTts() }
                                    Button { text: "Vaciar cola"; onClicked: chat.clearSpeechQueue() }
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: "La prueba funciona sin conectar Twitch, Kick ni YouTube. Solo necesitás configurar el TikTok Session ID y la voz."
                                    color: "#91a4bd"
                                    font.pixelSize: 10
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }

                    Panel {
                        Layout.fillWidth: true
                        implicitHeight: overlayColumn.implicitHeight + 28
                        ColumnLayout {
                            id: overlayColumn
                            anchors.fill: parent
                            anchors.margins: 14
                            Label { text: "CHAT FLOTANTE Y CINTA"; color: "#62c4ff"; font.bold: true; font.letterSpacing: 1.2 }
                            RowLayout {
                                Layout.fillWidth: true
                                Switch {
                                    text: chat.tickerEnabled ? "Cinta visible" : "Activar línea de mensajes"
                                    checked: chat.tickerEnabled
                                    onToggled: chat.setTickerEnabled(checked)
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Ubicación de la cinta"; color: "#cbd6e5"; font.pixelSize: 11 }
                                ActionButton {
                                    text: "Arriba"
                                    enabled: chat.tickerPosition !== 0
                                    onClicked: chat.tickerPosition = 0
                                }
                                ActionButton {
                                    text: "Abajo"
                                    enabled: chat.tickerPosition !== 1
                                    onClicked: chat.tickerPosition = 1
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Transparencia del fondo"; color: "#cbd6e5"; font.pixelSize: 11 }
                                Slider {
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 100
                                    stepSize: 1
                                    snapMode: Slider.SnapAlways
                                    value: chat.tickerBackgroundOpacity
                                    onMoved: chat.tickerBackgroundOpacity = Math.round(value)
                                }
                                Label {
                                    text: chat.tickerBackgroundOpacity + "%"
                                    color: "white"
                                    Layout.minimumWidth: 42
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Velocidad de desplazamiento"; color: "#cbd6e5"; font.pixelSize: 11 }
                                Slider {
                                    Layout.fillWidth: true
                                    from: 500
                                    to: 10000
                                    stepSize: 250
                                    snapMode: Slider.SnapAlways
                                    value: chat.tickerAnimationDurationMs
                                    onMoved: chat.tickerAnimationDurationMs = Math.round(value)
                                }
                                Label {
                                    text: (chat.tickerAnimationDurationMs / 1000).toFixed(1) + " s"
                                    color: "white"
                                    Layout.minimumWidth: 42
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Tiempo visible por mensaje"; color: "#cbd6e5"; font.pixelSize: 11 }
                                Slider {
                                    Layout.fillWidth: true
                                    from: 3
                                    to: 60
                                    stepSize: 1
                                    snapMode: Slider.SnapAlways
                                    value: chat.tickerMessageDurationSeconds
                                    onMoved: chat.tickerMessageDurationSeconds = Math.round(value)
                                }
                                Label {
                                    text: chat.tickerMessageDurationSeconds + " s"
                                    color: "white"
                                    Layout.minimumWidth: 42
                                    horizontalAlignment: Text.AlignRight
                                }
                            }
                            Label {
                                Layout.fillWidth: true
                                text: "Cada mensaje entra desde la derecha, se detiene a la izquierda durante el tiempo configurado y luego desaparece con un efecto. Después comienza el siguiente, sin repetir mensajes."
                                color: "#91a4bd"
                                font.pixelSize: 10
                                wrapMode: Text.Wrap
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Switch {
                                    text: chat.overlayEnabled ? "Burbuja flotante activada" : "Activar burbuja flotante"
                                    checked: chat.overlayEnabled
                                    onToggled: chat.setOverlayEnabled(checked)
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label { text: "Tamaño del texto"; color: "#cbd6e5"; font.pixelSize: 11 }
                                Slider {
                                    Layout.fillWidth: true
                                    from: 10
                                    to: 28
                                    stepSize: 1
                                    snapMode: Slider.SnapAlways
                                    value: chat.overlayFontSize
                                    onMoved: chat.overlayFontSize = Math.round(value)
                                }
                                Label { text: chat.overlayFontSize + " px"; color: "white"; Layout.minimumWidth: 42; horizontalAlignment: Text.AlignRight }
                            }
                            Label {
                                Layout.fillWidth: true
                                text: Qt.platform.os === "android" ? "En Android, la burbuja y la cinta se muestran sobre otras aplicaciones mediante el permiso de superposición." : "En PC, activa una ventana de chat sin bordes y siempre visible sobre otras ventanas. Arrastrá su encabezado para moverla y usá × para ocultarla. Para verla sobre juegos, usá modo ventana sin bordes; algunos juegos en pantalla completa exclusiva pueden taparla."
                                color: "#91a4bd"
                                font.pixelSize: 10
                                wrapMode: Text.Wrap
                            }
                            Label {
                                Layout.fillWidth: true
                                text: "El servicio en primer plano mantiene el proceso activo y usa un bloqueo parcial de CPU para ayudar a recibir mensajes mientras PavoTTS está minimizado. Android puede seguir limitando la red o detener la app si se fuerza su cierre."
                                color: "#91a4bd"
                                font.pixelSize: 10
                                wrapMode: Text.Wrap
                            }
                        }
                    }

                    Panel {
                        Layout.fillWidth: true
                        implicitHeight: blacklistColumn.implicitHeight + 28
                        ColumnLayout {
                            id: blacklistColumn
                            anchors.fill: parent
                            anchors.margins: 14
                            Label { text: "BLACKLIST"; color: "#ffbd70"; font.bold: true; font.letterSpacing: 1.2 }
                            RowLayout {
                                Layout.fillWidth: true
                                Field { id: blacklistEntry; placeholderText: "Nombre de usuario" }
                                ActionButton { text: "Agregar"; onClicked: { chat.addBlacklist(blacklistEntry.text); blacklistEntry.text = "" } }
                                ActionButton { text: "Quitar"; onClicked: { chat.removeBlacklist(blacklistEntry.text); blacklistEntry.text = "" } }
                                ActionButton { text: "Vaciar"; onClicked: chat.clearBlacklist() }
                            }
                            TextArea {
                                Layout.fillWidth: true
                                readOnly: true
                                text: chat.blacklistText
                                color: "#cbd6e5"
                                background: Rectangle { color: "#0d1521"; radius: 8 }
                                wrapMode: TextEdit.Wrap
                                implicitHeight: 68
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        ActionButton { text: "Guardar configuración"; onClicked: chat.saveSettings() }
                    }
                }
            }

            ColumnLayout {
                spacing: 10
                Panel {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        RowLayout {
                            Layout.fillWidth: true
                            Label { text: "CHAT MULTIPLATAFORMA"; color: "white"; font.bold: true; font.pixelSize: 16 }
                            Item { Layout.fillWidth: true }
                            Label { text: chat.messages.length + " mensajes"; color: "#8195ae"; font.pixelSize: 11 }
                            Button { text: "Limpiar"; onClicked: chat.clearChat() }
                        }
                        ListView {
                            id: chatList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 12
                            model: chat.messages
                            delegate: Rectangle {
                                required property var modelData
                                width: ListView.view.width
                                height: messageColumn.implicitHeight + 30
                                radius: 9
                                color: "#0e1724"
                                ColumnLayout {
                                    id: messageColumn
                                    anchors.fill: parent
                                    anchors.margins: 16
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle {
                                            radius: 6
                                            color: modelData.platform === "Twitch" ? "#39265b" : (modelData.platform === "Kick" ? "#164a35" : "#572b32")
                                            implicitWidth: platformName.implicitWidth + 18
                                            implicitHeight: 30
                                            Label {
                                                id: platformName
                                                anchors.centerIn: parent
                                                text: modelData.platform.toUpperCase()
                                                color: modelData.platform === "Twitch" ? "#d2b7ff" : (modelData.platform === "Kick" ? "#8bf0bd" : "#ffaaaa")
                                                font.pixelSize: 13
                                                font.bold: true
                                            }
                                        }
                                        Label { text: modelData.name; color: "#ffffff"; font.bold: true; font.pixelSize: 18 }
                                        Item { Layout.fillWidth: true }
                                        Label { text: modelData.time; color: "#8294aa"; font.pixelSize: 11 }
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.text
                                        color: "#f0f5fc"
                                        wrapMode: Text.Wrap
                                        font.pixelSize: 21
                                        font.weight: Font.Medium
                                    }
                                }
                            }
                            onCountChanged: Qt.callLater(function() { chatList.positionViewAtEnd() })
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: !chat.ttsEnabled ? "◉ Solo chat · TTS desactivado" : (chat.speaking ? "🔊 Reproduciendo voz" : "◉ TTS activado · En espera"); color: chat.ttsEnabled ? (chat.speaking ? "#63e4b0" : "#90a2b8") : "#ffc078" }
                    Item { Layout.fillWidth: true }
                    Label { text: "Cola: " + chat.queuedSpeech; color: "#90a2b8" }
                    ActionButton {
                        text: chat.ttsEnabled ? "Desactivar TTS" : "Activar TTS"
                        onClicked: chat.ttsEnabled = !chat.ttsEnabled
                    }
                }
            }
        }
    }
}
