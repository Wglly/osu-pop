pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string location: Settings.weatherLocation
    property string city: ""
    property int temp: 0
    property int feelsLike: 0
    property int humidity: 0
    property int wind: 0
    property int uv: 0
    property string conditionKey: "Clear"
    property string icon: "partly_cloudy_day"
    property string status: "idle" // idle | loading | ready | error
    property string error: ""
    property string updated: ""
    property var forecast: []

    readonly property string conditionLabel: I18n.weather(conditionKey)
    readonly property string temperature: status === "ready" ? (temp + "°") : "--°"

    function conditionFromCode(code, text) {
        var c = parseInt(code);
        if (c === 113) return "Clear";
        if (c === 116) return "Partly cloudy";
        if (c === 119 || c === 122) return "Cloudy";
        if (c === 143 || c === 248 || c === 260) return "Fog";
        if (c === 149) return "Haze";
        if (c === 200 || c === 386 || c === 389) return "Thunderstorm";
        if ([179,182,185,227,230,317,320,323,326,329,332,335,338,350,362,365,368,371,374,377,392,395].indexOf(c) >= 0) return "Snow";
        if ([176,263,266,293,296,299].indexOf(c) >= 0) return "Light rain";
        if ([302,305,308,353,356,359].indexOf(c) >= 0) return "Rain";
        if (text && text.toLowerCase().indexOf("snow") >= 0) return "Snow";
        if (text && text.toLowerCase().indexOf("thunder") >= 0) return "Thunderstorm";
        if (text && text.toLowerCase().indexOf("rain") >= 0) return "Rain";
        if (text && text.toLowerCase().indexOf("fog") >= 0) return "Fog";
        return "Clear";
    }

    function iconFor(key) {
        if (key === "Clear" || key === "Sunny") return "sunny";
        if (key === "Partly cloudy") return "partly_cloudy_day";
        if (key === "Cloudy" || key === "Overcast") return "cloud";
        if (key === "Fog" || key === "Mist") return "foggy";
        if (key === "Haze" || key === "Smoke") return "blur_on";
        if (key === "Snow") return "weather_snowy";
        if (key === "Thunderstorm") return "thunderstorm";
        if (key === "Light rain" || key === "Rain") return "rainy";
        return "partly_cloudy_day";
    }

    function refresh() {
        if (proc.running) return;
        status = "loading";
        error = "";
        var loc = String(Settings.weatherLocation || "auto").trim();
        if (!loc || loc === "auto")
            loc = "auto";
        var url = "https://wttr.in/" + encodeURIComponent(loc) + "?format=j1";
        proc.command = ["curl", "-sS", "--max-time", "12", url];
        proc.running = true;
    }

    function parse(text) {
        try {
            var j = JSON.parse(text);
            if (!j.current_condition || !j.current_condition[0]) {
                status = "error";
                error = "empty weather response";
                return;
            }
            var cur = j.current_condition[0];
            temp = parseInt(cur.temp_C) || 0;
            feelsLike = parseInt(cur.FeelsLikeC) || 0;
            humidity = parseInt(cur.humidity) || 0;
            wind = parseInt(cur.windspeedKmph) || 0;
            uv = parseInt(cur.uvIndex) || 0;
            var desc = cur.weatherDesc && cur.weatherDesc[0] ? cur.weatherDesc[0].value : "";
            conditionKey = conditionFromCode(cur.weatherCode, desc);
            icon = iconFor(conditionKey);
            if (j.nearest_area && j.nearest_area[0] && j.nearest_area[0].areaName) {
                city = j.nearest_area[0].areaName[0].value;
            } else {
                city = Settings.weatherLocation === "auto" ? "" : Settings.weatherLocation;
            }
            var days = [];
            var list = j.weather || [];
            for (var i = 0; i < Math.min(3, list.length); ++i) {
                var d = list[i];
                var noon = d.hourly && d.hourly.length > 4 ? d.hourly[4] : (d.hourly ? d.hourly[0] : null);
                var key = noon ? conditionFromCode(noon.weatherCode, noon.weatherDesc[0].value) : conditionKey;
                days.push({
                    "date": d.date,
                    "max": parseInt(d.maxtempC) || 0,
                    "min": parseInt(d.mintempC) || 0,
                    "key": key,
                    "icon": iconFor(key)
                });
            }
            forecast = days;
            updated = Qt.formatDateTime(new Date(), "HH:mm");
            status = "ready";
            error = "";
        } catch (e) {
            status = "error";
            error = String(e);
        }
    }

    Component.onCompleted: {
        Qt.callLater(root.refresh);
        initialRefresh.restart();
    }

    Timer {
        id: initialRefresh
        interval: 1800
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        interval: 1200000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Settings
        function onWeatherLocationChanged() {
            root.refresh();
        }
    }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
        stderr: StdioCollector { id: errCollector }
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                root.status = "error";
                root.error = errCollector.text.trim() || ("exit " + exitCode);
            }
        }
    }
}
