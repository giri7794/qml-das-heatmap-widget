// HeatMapItem.qml
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    width: cols * 1.5 * hexSize + hexSize
    height: rows * Math.sqrt(3) * hexSize + hexSize

    property int rows: 10
    property int cols: 10
    property real hexSize: 40
    property var dataVector: [] // Array of {channelName, value, thresholdMin, thresholdMax, units, expressionEU}
    property alias canvas: canvas // Expose canvas for external access

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            var w = hexSize * 2
            var h = Math.sqrt(3) * hexSize
            var xStart = hexSize * 1
            var yStart = hexSize * Math.sqrt(4) / 2

            for (var row = 0; row < rows; row++) {
                for (var col = 0; col < cols; col++) {
                    var index = row * cols + col
                    var xOffset = xStart + col * (1.5 * hexSize)
                    var yOffset = yStart + row * h + (col % 2 ? h/2 : 0)

                    var label = index < dataVector.length ? dataVector[index].value.toFixed(2) : ""
                    var color = index < dataVector.length ? getCellColor(dataVector[index]) : "#CCCCCC"
                    drawHex(ctx, xOffset, yOffset, hexSize, label, color)
                }
            }
        }

        function drawHex(ctx, x, y, size, label, fillColor) {
            ctx.beginPath()
            for (var i = 0; i < 6; i++) {
                var angle = Math.PI/3 * i
                var x_i = x + size * Math.cos(angle)
                var y_i = y + size * Math.sin(angle)
                if (i === 0) ctx.moveTo(x_i, y_i)
                else ctx.lineTo(x_i, y_i)
            }
            ctx.closePath()
            ctx.fillStyle = fillColor
            ctx.fill()
            ctx.strokeStyle = "black"
            ctx.stroke()

            ctx.fillStyle = "black"
            ctx.font = "12px sans-serif"
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            ctx.fillText(label, x, y)
        }

        function getCellColor(data) {
            var value = data.value
            // Fixed thresholds
            var min = -5 // SkyBlue
            var mid = 20 // Green
            var max = 35 // Red

            if (value <= min) return "#87CEEB" // SkyBlue
            if (value >= max) return "#FF0000" // Red

            if (value <= mid) {
                var ratio = (value - min) / (mid - min) // -5 to 20
                return interpolateColor("#87CEEB", "#00FF00", ratio) // SkyBlue to Green
            } else {
                var ratio = (value - mid) / (max - mid) // 20 to 35
                return interpolateColor("#00FF00", "#FF0000", ratio) // Green to Red
            }
        }

        function interpolateColor(color1, color2, ratio) {
            var r1 = parseInt(color1.slice(1, 3), 16)
            var g1 = parseInt(color1.slice(3, 5), 16)
            var b1 = parseInt(color1.slice(5, 7), 16)
            var r2 = parseInt(color2.slice(1, 3), 16)
            var g2 = parseInt(color2.slice(3, 5), 16)
            var b2 = parseInt(color2.slice(5, 7), 16)

            var r = Math.round(r1 + (r2 - r1) * ratio)
            var g = Math.round(g1 + (g2 - g1) * ratio)
            var b = Math.round(b1 + (b2 - b1) * ratio)

            return "#" + ((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1)
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: (mouse) => {
            var point = Qt.point(mouse.x, mouse.y)
            var rowCol = getCellAtPoint(mouse.x, mouse.y)
            if (rowCol.row >= 0 && rowCol.col >= 0) {
                var index = rowCol.row * cols + rowCol.col
                if (index < dataVector.length) {
                    var data = dataVector[index]
                    tooltip.text = `${data.channelName}(${data.units})`
                    tooltip.x = mouse.x + 10
                    tooltip.y = mouse.y + 10
                    tooltip.visible = true
                } else {
                    tooltip.visible = false
                }
            } else {
                tooltip.visible = false
            }
        }
        onExited: {
            tooltip.visible = false
        }
    }

    ToolTip {
        id: tooltip
        visible: false
        background: Rectangle {
            color: "#f0f0f0"
            border.color: "black"
            border.width: 1
        }
        contentItem: Text {
            text: tooltip.text
            font.pixelSize: 12
            color: "black"
        }
    }

    function getCellAtPoint(x, y) {
        var h = Math.sqrt(3) * hexSize
        var xStart = hexSize * 0.75
        var yStart = hexSize * Math.sqrt(3) / 2

        for (var row = 0; row < rows; row++) {
            for (var col = 0; col < cols; col++) {
                var xOffset = xStart + col * (1.5 * hexSize)
                var yOffset = yStart + row * h + (col % 2 ? h/2 : 0)
                var dx = x - xOffset
                var dy = y - yOffset
                if (Math.sqrt(dx * dx + dy * dy) < hexSize * 0.866) {
                    return { row: row, col: col }
                }
            }
        }
        return { row: -1, col: -1 }
    }
}
