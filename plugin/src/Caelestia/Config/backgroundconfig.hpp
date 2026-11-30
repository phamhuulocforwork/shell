#pragma once

#include <qstring.h>
#include <qvariant.h>

#include "settings/objectnode.hpp"
#include "common.hpp"
#include "enums.hpp"

namespace caelestia::shell::config {

using Qt::StringLiterals::operator""_s;

class DesktopClockBackground : public settings::ObjectNode {
    CONFIG_NODE(DesktopClockBackground, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, false)
    CONFIG_PROPERTY(qreal, opacity, 0.7)
    CONFIG_PROPERTY(bool, blur, true)
};

class DesktopClockShadow : public settings::ObjectNode {
    CONFIG_NODE(DesktopClockShadow, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, true)
    CONFIG_PROPERTY(qreal, opacity, 0.7)
    CONFIG_PROPERTY(qreal, blur, 0.4)
};

class DesktopClock : public settings::ObjectNode {
    CONFIG_NODE(DesktopClock, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, false)
    CONFIG_PROPERTY(qreal, scale, 1.0)
    CONFIG_PROPERTY(QString, position, u"bottom-right"_s)
    CONFIG_PROPERTY(QString, style, u"classic"_s)
    CONFIG_PROPERTY(QString, surfaceStyle, u"glass"_s)
    CONFIG_PROPERTY(QVariantMap, options, {})
    CONFIG_PROPERTY(bool, invertColors, false)
    CONFIG_SUBOBJECT(DesktopClockBackground, background)
    CONFIG_SUBOBJECT(DesktopClockShadow, shadow)
};

class BackgroundVisualiser : public settings::ObjectNode {
    CONFIG_NODE(BackgroundVisualiser, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, false)
    CONFIG_PROPERTY(bool, autoHide, true)
    CONFIG_PROPERTY(bool, blur, false)
    CONFIG_PROPERTY(QString, renderer, u"gpu"_s)
    CONFIG_PROPERTY(QString, style, u"aurora"_s)
    CONFIG_PROPERTY(QString, position, u"bottom"_s)
    CONFIG_PROPERTY(QString, layout, u"split"_s)
    CONFIG_PROPERTY(bool, mirrored, false)
    CONFIG_PROPERTY(qreal, heightScale, 0.40)
    CONFIG_PROPERTY(qreal, opacity, 0.75)
    CONFIG_PROPERTY(qreal, rounding, 1)
    CONFIG_PROPERTY(qreal, spacing, 1)
    CONFIG_PROPERTY(qreal, centerGap, 0.2)
    CONFIG_PROPERTY(QString, gradientMode, u"tritone"_s)
    CONFIG_PROPERTY(QString, primaryColorRole, u"primary"_s)
    CONFIG_PROPERTY(QString, secondaryColorRole, u"inversePrimary"_s)
    CONFIG_PROPERTY(QString, accentColorRole, u"tertiary"_s)
    CONFIG_PROPERTY(qreal, glow, 0.35)
    CONFIG_PROPERTY(qreal, sensitivity, 1.0)
    CONFIG_PROPERTY(int, attackMs, 45)
    CONFIG_PROPERTY(int, decayMs, 220)
    CONFIG_PROPERTY(qreal, beatReactivity, 0.50)
    CONFIG_PROPERTY(bool, monstercat, true)
    CONFIG_PROPERTY(QString, idleMode, u"ambient"_s)
    CONFIG_PROPERTY(qreal, idleTimeout, 3.0)
    CONFIG_PROPERTY(QVariantMap, options, {})
};

class BackgroundConfig : public settings::ObjectNode {
    CONFIG_NODE(BackgroundConfig, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, true)
    CONFIG_PROPERTY(bool, wallpaperEnabled, true)
    CONFIG_ENUM_PROPERTY(WallpaperTransition, wallpaperTransition, WallpaperTransition::Crossfade)
    CONFIG_SUBOBJECT(DesktopClock, desktopClock)
    CONFIG_SUBOBJECT(BackgroundVisualiser, visualiser)
};

} // namespace caelestia::shell::config
