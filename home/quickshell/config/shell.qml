
//@ pragma UseQApplication

import Quickshell

import "core" as Core
import "modules"

Scope {
    id: root
    Bar {}
    LazyLoader {
        active: Core.Theme.i3
        I3Bar {}
    }
    NetworkPopup {}
    BluetoothPopup {}
    AirPodsPopup {}
    BatteryPopup {}
    AudioPopup {}
    TimerPopup {}
    CalendarPopup {}
    NotificationPopup {}
    Notifications {}
    Privacy {}
    PolkitPrompt {}
    NotesPanel {}
}
