pragma Singleton

import QtQuick
import M3Shapes

QtObject {
    id: root

    readonly property var shapeEnumMap: ({
        "Rounded": -1,
        "Default": -1,
        "Custom": MaterialShape.Custom,
        "Circle": MaterialShape.Circle,
        "Square": MaterialShape.Square,
        "Slanted": MaterialShape.Slanted,
        "Arch": MaterialShape.Arch,
        "Fan": MaterialShape.Fan,
        "Arrow": MaterialShape.Arrow,
        "SemiCircle": MaterialShape.SemiCircle,
        "Oval": MaterialShape.Oval,
        "Pill": MaterialShape.Pill,
        "Triangle": MaterialShape.Triangle,
        "Diamond": MaterialShape.Diamond,
        "ClamShell": MaterialShape.ClamShell,
        "Pentagon": MaterialShape.Pentagon,
        "Gem": MaterialShape.Gem,
        "Sunny": MaterialShape.Sunny,
        "VerySunny": MaterialShape.VerySunny,
        "Cookie4Sided": MaterialShape.Cookie4Sided,
        "Cookie6Sided": MaterialShape.Cookie6Sided,
        "Cookie7Sided": MaterialShape.Cookie7Sided,
        "Cookie9Sided": MaterialShape.Cookie9Sided,
        "Cookie12Sided": MaterialShape.Cookie12Sided,
        "Ghostish": MaterialShape.Ghostish,
        "Clover4Leaf": MaterialShape.Clover4Leaf,
        "Clover8Leaf": MaterialShape.Clover8Leaf,
        "Burst": MaterialShape.Burst,
        "SoftBurst": MaterialShape.SoftBurst,
        "Boom": MaterialShape.Boom,
        "SoftBoom": MaterialShape.SoftBoom,
        "Flower": MaterialShape.Flower,
        "Puffy": MaterialShape.Puffy,
        "PuffyDiamond": MaterialShape.PuffyDiamond,
        "PixelCircle": MaterialShape.PixelCircle,
        "PixelTriangle": MaterialShape.PixelTriangle,
        "Bun": MaterialShape.Bun,
        "Heart": MaterialShape.Heart
    })

    function resolveShapeEnum(shapeKey: string, fallbackKey: string): int {
        const key = (shapeKey && shapeKey !== "" && shapeKey !== "Default") ? shapeKey : fallbackKey;
        if (!key || key === "Rounded" || root.shapeEnumMap[key] === undefined)
            return -1;
        return root.shapeEnumMap[key];
    }
}
