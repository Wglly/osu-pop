import QtQuick

NumberAnimation {
    property string profile: "DefaultSpatial"
    duration: Motion.ms(profile)
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.curve(profile)
}
