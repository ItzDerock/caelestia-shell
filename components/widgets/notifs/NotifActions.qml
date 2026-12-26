pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Models
import Caelestia.Scheme
import qs.components.controls

Column {
    id: root

    required property NotifData notif
    required property color buttonColour

    readonly property color fillColour: notif.urgency === NotifData.Critical ? Colours.palette.secondary : buttonColour
    readonly property color buttonTextColour: notif.urgency === NotifData.Critical ? Colours.palette.onSecondary : Colours.palette.onSurfaceVariant

    // ButtonRow splits leftover width equally, so text actions go inline only if the widest
    // label fits its equal share; otherwise each gets its own full-width row.
    readonly property bool inlineActions: {
        const count = notif.actions.length;
        if (count === 0 || notif.hasActionIcons)
            return true;
        const font = actionMetrics.font; // Re-evaluate when the font changes
        const share = (width - closeBtn.implicitWidth - copyBtn.implicitWidth - row.spacing * (count + 1)) / count;
        let widest = 0;
        for (let i = 0; i < count; i++)
            widest = Math.max(widest, Math.ceil(actionMetrics.advanceWidth(labelFor(notif.actions[i]))));
        return widest + Tokens.padding.medium * 2 <= share;
    }

    // The spec lets the "default" action (invoked by clicking the notification) carry
    // an empty label, which would render as a blank button.
    function labelFor(action: var): string {
        return action.text || (action.identifier === "default" ? Tr.tr("Open") : action.identifier);
    }

    function invoke(action: var): void {
        action.invoke();
        if (!notif.resident)
            notif.dismiss();
    }

    spacing: Tokens.spacing.extraSmall

    FontMetrics {
        id: actionMetrics

        font: Tokens.font.body.small
    }

    Repeater {
        model: root.inlineActions ? [] : root.notif.actions

        TextAction {
            width: root.width
        }
    }

    ButtonRow {
        id: row

        width: root.width
        spacing: Tokens.spacing.extraSmall

        IconButton {
            id: closeBtn

            isRound: true
            shapeMorph: true
            fillWidth: !root.inlineActions || root.notif.actions.length === 0
            inactiveColour: root.fillColour
            inactiveOnColour: root.buttonTextColour
            icon: "close"
            padding: Tokens.padding.extraSmall
            onClicked: root.notif.dismiss()
        }

        Repeater {
            model: root.inlineActions ? root.notif.actions : []

            delegate: root.notif.hasActionIcons ? iconAction : textAction
        }

        IconButton {
            id: copyBtn

            isRound: true
            shapeMorph: true
            fillWidth: !root.inlineActions || root.notif.actions.length === 0
            inactiveColour: root.fillColour
            inactiveOnColour: root.buttonTextColour
            icon: copyTimer.running ? "inventory" : "content_copy"
            padding: Tokens.padding.extraSmall
            onClicked: {
                Quickshell.clipboardText = root.notif.body;
                copyTimer.restart();
            }
            label.animate: true

            Timer {
                id: copyTimer

                interval: 3000
            }
        }
    }

    Component {
        id: textAction

        TextAction {
            shapeMorph: true
            fillWidth: true
        }
    }

    Component {
        id: iconAction

        ButtonBase {
            id: button

            required property var modelData

            isRound: true
            shapeMorph: true
            fillWidth: true
            padding: Tokens.padding.extraSmall
            inactiveColour: root.fillColour
            inactiveOnColour: root.buttonTextColour
            implicitWidth: implicitHeight
            implicitHeight: icon.implicitHeight + padding * 2
            onClicked: root.invoke(modelData)

            IconImage {
                id: icon

                anchors.centerIn: parent
                implicitSize: Math.round(Tokens.font.icon.medium.pointSize * 1.3)
                asynchronous: true
                source: Quickshell.iconPath(button.modelData.identifier)
            }
        }
    }

    component TextAction: TextButton {
        required property var modelData

        isRound: true
        inactiveColour: root.fillColour
        inactiveOnColour: root.buttonTextColour
        text: root.labelFor(modelData)
        onClicked: root.invoke(modelData)

        label.horizontalAlignment: Text.AlignHCenter
        label.anchors.left: left
        label.anchors.right: right
        label.anchors.verticalCenter: verticalCenter
        label.anchors.centerIn: undefined
        label.anchors.margins: Tokens.padding.medium
        label.elide: Text.ElideRight
    }
}
