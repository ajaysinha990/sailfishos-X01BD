import QtQuick 2.6
import Sailfish.Silica.Background 1.0
import Sailfish.Glass 1.0
import com.jolla.lipstick 0.1

GlassBlur {
    repetitions: Desktop.settings.blur_iterations
    sampleSize: Desktop.settings.blur_kernel
    deviation: GlassStyle.enabled
               ? Math.max(1.5, Desktop.settings.blur_deviation * GlassStyle.blurStrength)
               : Desktop.settings.blur_deviation
}
