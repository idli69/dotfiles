import QtQuick

Rectangle {
    id: root
    color: "#141415"

    property string loginUser: userModel.lastUser || (userModel.rowCount() > 0 ? userModel.data(userModel.index(0, 0), Qt.UserRole + 1) : "")
    property date now: new Date()

    Image {
        anchors.fill: parent
        source: config.background ? config.background : "wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 300
            easing.type: Easing.OutCubic
            running: true
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: password.forceActiveFocus()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Column {
        id: login
        anchors.centerIn: parent
        spacing: 0
        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 260
            easing.type: Easing.OutCubic
            running: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#d8d5ce"
            font.family: "Adwaita Sans"
            font.pixelSize: 112
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, "dddd, dd MMMM")
            color: "#a89984"
            font.family: "Adwaita Sans"
            font.pixelSize: 20
        }

        Item { width: 1; height: 30 }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.loginUser
            color: "#a9a17a"
            font.family: "Adwaita Sans"
            font.pixelSize: 16
        }

        Item { width: 1; height: 8 }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 320
            height: 48
            radius: 6
            color: "#252528"
            border.width: 1
            border.color: password.activeFocus ? "#9c9d8b" : "#3a3836"
            Behavior on border.color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: TextInput.AlignVCenter
                color: "#d8d5ce"
                selectionColor: "#9c9d8b"
                selectedTextColor: "#141415"
                echoMode: TextInput.Password
                font.family: "Adwaita Sans"
                font.pixelSize: 18
                clip: true
                focus: true
                onAccepted: sddm.login(root.loginUser, text, sessionModel.lastIndex)
            }
        }

        Item { width: 1; height: 8 }

        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#c0836c"
            font.family: "Adwaita Sans"
            font.pixelSize: 15
            text: ""
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            message.text = "wrong password"
            password.forceActiveFocus()
        }
        function onInformationMessage(text) {
            message.text = text
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
