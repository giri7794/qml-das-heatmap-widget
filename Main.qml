import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15

Window {
    width: 700
    height: 600
    visible: true
    title: "Hexagonal HeatMap"
    color: "grey"

    ScrollView {
        id: scrollView
        anchors.fill: parent
        contentWidth: heatMapItem.width
        contentHeight: heatMapItem.height + 60 // Increased to accommodate buttons
        clip: true

        HeatMapItem {
            id: heatMapItem
            x: 10
            y: 50
            rows: 9
            cols: 20
            hexSize: 40
            dataVector: {
                var data = []
                for (var i = 0; i < 180; i++) {
                    var value = -10 + (i * 0.28) // Range from -10 to 39.5
                    data.push({
                                  channelName: "Chn-" + i,
                                  value: value,
                                  thresholdMin: 0,
                                  thresholdMax: 100,
                                  units: "°C",
                                  expressionEU: "Temperature"
                              })
                }
                return data
            }
        }
    }

    Button {
        id: startButton
        text: "Start"
        width: 100
        height: 40
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 10

        onClicked: {
            updateTimer.running = true
        }
    }

    Button {
        id: stopButton
        text: "Stop"
        width: 100
        height: 40
        anchors.top: parent.top
        anchors.left: startButton.right
        anchors.margins: 10

        onClicked: {
            updateTimer.running = false
        }
    }

    Timer {
        id: updateTimer
        interval: 1000 // 1 second
        running: false
        repeat: true
        onTriggered: {
            updateWithRandomValues()
        }
    }

    function updateWithRandomValues() {
        var newData = []
        for (var i = 0; i < heatMapItem.rows * heatMapItem.cols; i++) {
            var randomValue = -10 + Math.random() * 49.5 // Random values between -10 and 39.5
            newData.push({
                             channelName: "Chn-" + i,
                             value: randomValue,
                             thresholdMin: 0,
                             thresholdMax: 100,
                             units: "°C",
                             expressionEU: "Temperature"
                         })
        }
        heatMapItem.dataVector = newData
        heatMapItem.canvas.requestPaint() // Access canvas through heatMapItem
    }
}
