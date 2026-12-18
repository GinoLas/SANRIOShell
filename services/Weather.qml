pragma Singleton
// Meteo da Open-Meteo (gratuito, senza chiave): condizioni attuali, prossime 24 ore e 7 giorni
// per la località scelta nel pannello. La ricerca della città usa il geocoding di Open-Meteo.
// Si riscarica ogni Motion.weatherInterval, controllato a ogni scatto di Clock: dopo una
// sospensione si aggiorna al primo minuto, senza un Timer che giri a vuoto.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property bool hasLocation: Settings.weather.name !== ""
    property bool loading: false
    property string error: ""
    property real lastFetch: 0
    // Dati scaricati (oggetti JS di Open-Meteo), null finché non arrivano.
    property var current: null
    property var hours: []
    property var days: []

    readonly property bool ready: hasLocation && current !== null
    readonly property int code: current?.weather_code ?? -1
    readonly property bool isDay: (current?.is_day ?? 1) === 1
    readonly property string condition: categoryFor(code, isDay)
    readonly property string icon: iconFor(code, isDay)
    readonly property string label: labelFor(code)
    readonly property string temperature: ready ? formatTemp(current.temperature_2m) : ""
    readonly property color hue: hueFor(condition)

    // Ricerca della località: risultati {name, region, latitude, longitude}.
    property var results: []
    property bool searching: false

    function formatTemp(t: real): string {
        return `${Math.round(t)}°`;
    }

    // Codici WMO → categoria (decide colore e icona).
    function categoryFor(c: int, day: bool): string {
        if (c < 0)
            return "cloudy";
        if (c <= 1)
            return day ? "clear" : "night";
        if (c === 2)
            return day ? "partly" : "night";
        if (c === 3)
            return "cloudy";
        if (c === 45 || c === 48)
            return "fog";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86)
            return "snow";
        if (c >= 95)
            return "storm";
        return "rain";
    }

    function iconFor(c: int, day: bool): string {
        switch (categoryFor(c, day)) {
        case "clear":
            return "sunny";
        case "night":
            return c === 2 ? "partly_cloudy_night" : "clear_night";
        case "partly":
            return "partly_cloudy_day";
        case "fog":
            return "foggy";
        case "snow":
            return "weather_snowy";
        case "storm":
            return "thunderstorm";
        case "rain":
            return "rainy";
        default:
            return "cloud";
        }
    }

    function labelFor(c: int): string {
        const names = {
            0: "Sereno",
            1: "Prevalentemente sereno",
            2: "Parzialmente nuvoloso",
            3: "Coperto",
            45: "Nebbia",
            48: "Nebbia con brina",
            51: "Pioviggine leggera",
            53: "Pioviggine",
            55: "Pioviggine intensa",
            56: "Pioviggine gelata",
            57: "Pioviggine gelata intensa",
            61: "Pioggia leggera",
            63: "Pioggia",
            65: "Pioggia forte",
            66: "Pioggia gelata",
            67: "Pioggia gelata forte",
            71: "Neve leggera",
            73: "Neve",
            75: "Neve forte",
            77: "Nevischio",
            80: "Rovesci leggeri",
            81: "Rovesci",
            82: "Rovesci violenti",
            85: "Rovesci di neve",
            86: "Rovesci di neve forti",
            95: "Temporale",
            96: "Temporale con grandine",
            99: "Temporale con grandine forte"
        };
        return names[c] ?? "";
    }

    function hueFor(category: string): color {
        return Theme.weather[category] ?? Theme.weather.cloudy;
    }

    // Colore di superficie per una condizione: la superficie del tema tinta dal suo colore.
    function surfaceFor(category: string, base: color): color {
        const h = hueFor(category);
        return Qt.tint(base, Qt.rgba(h.r, h.g, h.b, Theme.weather.tint));
    }

    function refresh(): void {
        if (!hasLocation || forecast.running)
            return;
        loading = true;
        const w = Settings.weather;
        forecast.command = ["curl", "-sf", "--max-time", "15", `https://api.open-meteo.com/v1/forecast?latitude=${w.latitude}&longitude=${w.longitude}` + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day,wind_speed_10m" + "&hourly=temperature_2m,weather_code,is_day,precipitation_probability" + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max" + "&timezone=auto&forecast_days=7&forecast_hours=24"];
        forecast.running = true;
    }

    function search(query: string): void {
        const q = query.trim();
        if (q === "")
            return;
        searching = true;
        results = [];
        geocode.command = ["curl", "-sf", "--max-time", "10", "-G", "https://geocoding-api.open-meteo.com/v1/search", "--data-urlencode", `name=${q}`, "-d", "count=6", "-d", "language=it"];
        geocode.running = true;
    }

    function setLocation(place: var): void {
        Settings.weather.name = place.name;
        Settings.weather.region = place.region;
        Settings.weather.latitude = place.latitude;
        Settings.weather.longitude = place.longitude;
        results = [];
        current = null;
        hours = [];
        days = [];
        lastFetch = 0;
        Qt.callLater(root.refresh);
    }

    // Partenza: appena le impostazioni sono lette. Poi ogni minuto si guarda se è ora.
    Connections {
        target: Clock
        function onDateChanged(): void {
            if (Date.now() - root.lastFetch >= Motion.weatherInterval)
                root.refresh();
        }
    }
    Connections {
        target: Settings.weather
        function onLatitudeChanged(): void {
            if (root.lastFetch === 0)
                Qt.callLater(root.refresh);
        }
    }
    Component.onCompleted: Qt.callLater(root.refresh)

    Process {
        id: forecast

        stdout: StdioCollector {
            id: forecastOut
        }
        onExited: code => {
            root.loading = false;
            root.lastFetch = Date.now();
            try {
                if (code !== 0)
                    throw new Error();
                const data = JSON.parse(forecastOut.text);
                const h = data.hourly;
                const d = data.daily;
                root.current = data.current;
                root.hours = h.time.map((t, i) => ({
                            time: t,
                            temperature: h.temperature_2m[i],
                            code: h.weather_code[i],
                            isDay: h.is_day[i] === 1,
                            rain: h.precipitation_probability[i] ?? 0
                        }));
                root.days = d.time.map((t, i) => ({
                            date: t,
                            code: d.weather_code[i],
                            max: d.temperature_2m_max[i],
                            min: d.temperature_2m_min[i],
                            rain: d.precipitation_probability_max[i] ?? 0,
                            sunrise: d.sunrise[i],
                            sunset: d.sunset[i]
                        }));
                root.error = "";
            } catch (e) {
                root.error = "Previsioni non disponibili (rete assente?)";
            }
        }
    }

    Process {
        id: geocode

        stdout: StdioCollector {
            id: geocodeOut
        }
        onExited: code => {
            root.searching = false;
            try {
                if (code !== 0)
                    throw new Error();
                root.results = (JSON.parse(geocodeOut.text).results ?? []).map(r => ({
                            name: r.name,
                            region: [r.admin1, r.country].filter(x => x).join(", "),
                            latitude: r.latitude,
                            longitude: r.longitude
                        }));
                root.error = root.results.length === 0 ? "Nessuna località trovata" : "";
            } catch (e) {
                root.error = "Ricerca non riuscita (rete assente?)";
            }
        }
    }
}
