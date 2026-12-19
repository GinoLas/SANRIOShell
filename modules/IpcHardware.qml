// Comandi IPC per l'hardware: audio, luminosità, batteria, profilo energetico, rete, Bluetooth, luce notturna.
// Si chiamano con:  qs ipc call <target> <funzione> [argomenti]   (elenco: qs ipc show)
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.common
import qs.services

Scope {
    IpcHandler {
        target: "audio"

        // App che usano il microfono (indicatore privacy): "id nome tipo" per ognuna.
        function appStreams(): string {
            return Audio.appStreams.map(n => `${n.id} ${Audio.nodeName(n)} ${PwNodeType.toString(n.type)}`).join("; ") || "nessuna";
        }
        function micUsers(): string {
            return Audio.micUsers.map(n => `${n.id} ${Audio.nodeName(n)} ${PwNodeType.toString(n.type)} ${n.properties["media.class"]}`).join("; ") || "nessuna";
        }

        function up(): void {
            Audio.changeVolume(Audio.step);
        }
        function down(): void {
            Audio.changeVolume(-Audio.step);
        }
        function mute(): void {
            Audio.toggleMute();
        }
        function micMute(): void {
            Audio.toggleMicMute();
        }
        function get(): string {
            return `${Math.round(Audio.volume * 100)}%${Audio.muted ? " (muto)" : ""}`;
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            Brightness.changeBrightness(Brightness.step);
        }
        function down(): void {
            Brightness.changeBrightness(-Brightness.step);
        }
        function get(): string {
            return `${Math.round(Brightness.brightness * 100)}% (${Brightness.device})`;
        }
    }

    IpcHandler {
        target: "battery"

        function get(): string {
            return `${Math.round(Battery.percentage * 100)}% ${Battery.charging ? "in carica" : Battery.pluggedIn ? "collegato" : "a batteria"} icona=${Battery.icon}`;
        }
    }

    IpcHandler {
        target: "power"

        function get(): string {
            return PowerProfile.profile;
        }
        function set(name: string): void {
            PowerProfile.set(name);
        }
        function cycle(): void {
            PowerProfile.cycle();
        }
    }

    IpcHandler {
        target: "network"

        function toggleWifi(): void {
            NetworkService.toggleWifi();
        }
        function get(): string {
            return `${NetworkService.statusText} (wifi ${NetworkService.wifiEnabled ? "on" : "off"}, ${NetworkService.networks.length} reti)`;
        }
    }

    IpcHandler {
        target: "bluetooth"

        function toggle(): void {
            BluetoothService.toggle();
        }
        function get(): string {
            return `${BluetoothService.statusText} (disponibile: ${BluetoothService.available})`;
        }
    }

    IpcHandler {
        target: "nightlight"

        function toggle(): void {
            NightLight.toggle();
        }
        function get(): string {
            return NightLight.enabled ? `on ${NightLight.temperature}K` : "off";
        }
    }
}
