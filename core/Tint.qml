import QtQuick

ColorAnimation {
    duration: Motion.ms("FastEffects")
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.curve("FastEffects")
}
