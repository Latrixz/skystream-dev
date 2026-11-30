package com.lingjhf.vlc_player

import android.graphics.PixelFormat
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout

/**
 * A place behind Flutter's own surface for the video to be shown on a surface
 * the display hardware composes itself.
 *
 * The platform view costs a weak GPU three passes for every frame of video:
 * libVLC draws it into a TextureView, the view is drawn into Flutter's texture,
 * and Flutter draws the whole screen again. A 2016 television box (Mali-450)
 * showed 24 fps video at anything from 17 to 83 ms a frame. Here MediaCodec
 * hands its buffers straight to a SurfaceView, and Flutter, over it, draws only
 * when the controls change.
 *
 * The host activity offers the place with [install]; without it there is none
 * and the platform view is used.
 */
object VlcUnderlay {
    /** Where the video's container goes: the view holding Flutter's. */
    var host: FrameLayout? = null
        private set

    /**
     * Makes room for video between [host]'s window and Flutter's surface in
     * [flutter]. Call before [flutter] is attached to the window.
     *
     * Flutter's surface stays under the window, above only other surfaces:
     * put over the whole window, as Flutter's transparent mode does, it
     * covered the platform views shown through hybrid composition.
     */
    fun install(host: FrameLayout, flutter: View) {
        val surface = surfaceIn(flutter) ?: return
        surface.setZOrderMediaOverlay(true)
        surface.holder.setFormat(PixelFormat.TRANSLUCENT)
        this.host = host
    }

    /** The host's window is going. */
    fun uninstall(host: FrameLayout) {
        if (this.host === host) this.host = null
    }

    private fun surfaceIn(view: View): SurfaceView? = when (view) {
        is SurfaceView -> view
        is ViewGroup -> (0 until view.childCount).firstNotNullOfOrNull { surfaceIn(view.getChildAt(it)) }
        else -> null
    }
}
