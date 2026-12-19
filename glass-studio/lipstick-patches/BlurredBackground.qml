import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Silica.Background 1.0
import Sailfish.Glass 1.0
import org.nemomobile.lipstick 0.1
import \"materials\" as M

Background {
    id: background

    property color color: GlassStyle.enabled
                          ? Theme.rgba(palette.overlayBackgroundColor, GlassStyle.backdropOpacity)
                          : Theme.rgba(palette.overlayBackgroundColor, 0.65)

    sourceItem: Lipstick.compositor.blurSource
                || Lipstick.compositor.wallpaper.applicationWallpaperItem
    material: M.BlurMaterial
}
