package online.prinako.pulsetap.app.overlay

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import online.prinako.pulsetap.app.models.NativeScript
import online.prinako.pulsetap.app.models.NativeStep

private data class MarkerEntry(
    val stepIndex: Int,
    val view: TextView,
    val params: WindowManager.LayoutParams,
    val baseFillColor: Int
)

class OverlayController(
    private val context: Context,
    private val onToggleRun: () -> Unit,
    private val onSaveScript: (NativeScript) -> Unit,
    private val onCloseOverlay: () -> Unit,
    private val onScriptMutated: (NativeScript) -> Unit
) {
    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())

    private var controlBarView: LinearLayout? = null
    private var controlBarParams: WindowManager.LayoutParams? = null
    private var playPauseButton: TextView? = null
    private var collapsibleButtons = mutableListOf<View>()
    private var collapseToggleButton: TextView? = null
    private var swipeLineView: SwipeLineOverlayView? = null

    private val markerEntries = mutableListOf<MarkerEntry>()

    private var currentScript: NativeScript? = null
    private var targetsVisible: Boolean = true
    private var isRunning: Boolean = false
    private var isCollapsed: Boolean = false
    private var highlightedStepIndex: Int = -1

    val isShowing: Boolean
        get() = controlBarView != null

    fun show(script: NativeScript) {
        mainHandler.post {
            hideInternal()
            currentScript = script
            targetsVisible = true
            isRunning = false
            isCollapsed = false
            highlightedStepIndex = -1
            syncSwipeLineOverlay(script.steps)
            renderAllMarkers()
            addControlBar(script)
        }
    }

    fun hide() {
        mainHandler.post {
            hideInternal()
            currentScript = null
        }
    }

    fun setRunningState(running: Boolean, paused: Boolean) {
        mainHandler.post {
            val newRunning = running && !paused
            if (newRunning == isRunning) return@post
            isRunning = newRunning
            playPauseButton?.text = if (isRunning) "⏸" else "▶"
            playPauseButton?.setTextColor(
                if (isRunning) Color.parseColor("#FFAB40") else Color.parseColor("#69F0AE")
            )
            updateMarkerTouchability(passThrough = isRunning)
            if (!isRunning) {
                applyActiveStepHighlight(-1)
            }
        }
    }

    fun setActiveStep(stepIndex: Int) {
        mainHandler.post {
            if (stepIndex == highlightedStepIndex) return@post
            applyActiveStepHighlight(stepIndex)
        }
    }

    fun getScript(): NativeScript? = currentScript

    private fun applyActiveStepHighlight(newIndex: Int) {
        val prev = highlightedStepIndex
        highlightedStepIndex = newIndex
        for (entry in markerEntries) {
            if (entry.stepIndex == prev || entry.stepIndex == newIndex) {
                val active = entry.stepIndex == newIndex && isRunning
                val strokeColor = if (active) Color.parseColor("#34D399") else Color.WHITE
                val strokeWidth = if (active) dp(3) else dp(2)
                entry.view.background = GradientDrawable().apply {
                    shape = GradientDrawable.OVAL
                    setColor(entry.baseFillColor)
                    setStroke(strokeWidth, strokeColor)
                }
            }
        }
    }

    private fun overlayWindowType(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
    }

    private fun dp(value: Int): Int = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP,
        value.toFloat(),
        context.resources.displayMetrics
    ).toInt()

    private fun syncSwipeLineOverlay(steps: List<NativeStep>) {
        val hasLineSteps = steps.any {
            it.type == NativeStep.TYPE_SWIPE || it.type == NativeStep.TYPE_PINCH
        }
        if (!hasLineSteps) {
            swipeLineView?.let {
                try {
                    windowManager.removeView(it)
                } catch (_: Exception) {
                }
            }
            swipeLineView = null
            return
        }
        if (swipeLineView == null) {
            val view = SwipeLineOverlayView(context)
            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                overlayWindowType(),
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            )
            try {
                windowManager.addView(view, params)
                swipeLineView = view
            } catch (_: Exception) {
                swipeLineView = null
            }
        }
        swipeLineView?.updateSteps(steps)
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun addControlBar(script: NativeScript) {
        collapsibleButtons.clear()
        val bar = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            elevation = dp(10).toFloat()
            setPadding(dp(7), dp(10), dp(7), dp(10))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#F00B1120"))
                cornerRadius = dp(24).toFloat()
                setStroke(dp(1), Color.parseColor("#5538BDF8"))
            }
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayWindowType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = if (script.overlayBarX >= 0) script.overlayBarX else dp(16)
            y = if (script.overlayBarY >= 0) script.overlayBarY else dp(200)
        }

        val handle = makeControlButton("≡", "#94A3B8") {}
        handle.setOnTouchListener(makeBarDragListener(bar, params))
        bar.addView(handle)

        val playBtn = makeControlButton("▶", "#69F0AE") { onToggleRun() }
        playPauseButton = playBtn
        bar.addView(playBtn)

        val addTap = makeControlButton("+", "#60A5FA") { addNewStep(NativeStep.TYPE_TAP) }
        val addSwipe = makeControlButton("↗", "#C084FC") { addNewStep(NativeStep.TYPE_SWIPE) }
        val visBtn = makeControlButton("👁", "#E2E8F0") { toggleTargetsVisibility() }
        val saveBtn = makeControlButton("✓", "#34D399") {
            currentScript?.let {
                onSaveScript(it)
                Toast.makeText(context, "Script saved", Toast.LENGTH_SHORT).show()
            }
        }
        val closeBtn = makeControlButton("✕", "#F87171") { onCloseOverlay() }

        collapsibleButtons.addAll(listOf(addTap, addSwipe, visBtn, saveBtn, closeBtn))
        collapsibleButtons.forEach { bar.addView(it) }

        val collapseBtn = makeControlButton("−", "#38BDF8") { toggleCollapsed() }
        collapseToggleButton = collapseBtn
        bar.addView(collapseBtn)

        try {
            windowManager.addView(bar, params)
            controlBarView = bar
            controlBarParams = params
        } catch (_: Exception) {
            controlBarView = null
        }
    }

    private fun toggleCollapsed() {
        isCollapsed = !isCollapsed
        val vis = if (isCollapsed) View.GONE else View.VISIBLE
        collapsibleButtons.forEach { it.visibility = vis }
        collapseToggleButton?.text = if (isCollapsed) "⤢" else "−"
    }

    private fun makeControlButton(label: String, hexColor: String, onClick: () -> Unit): TextView {
        return TextView(context).apply {
            text = label
            setTextColor(Color.parseColor(hexColor))
            textSize = 17f
            gravity = Gravity.CENTER
            val size = dp(40)
            layoutParams = LinearLayout.LayoutParams(size, size).apply {
                topMargin = dp(3)
                bottomMargin = dp(3)
            }
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#1E293B"))
            }
            setOnClickListener { onClick() }
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun makeBarDragListener(
        targetView: View,
        params: WindowManager.LayoutParams
    ): View.OnTouchListener {
        var initialX = 0
        var initialY = 0
        var touchX = 0f
        var touchY = 0f
        var moved = false
        return View.OnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = params.x
                    initialY = params.y
                    touchX = event.rawX
                    touchY = event.rawY
                    moved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = event.rawX - touchX
                    val dy = event.rawY - touchY
                    if (dx * dx + dy * dy > 16f) moved = true
                    params.x = (initialX + dx.toInt()).coerceAtLeast(0)
                    params.y = (initialY + dy.toInt()).coerceAtLeast(0)
                    try {
                        windowManager.updateViewLayout(targetView, params)
                    } catch (_: Exception) {
                    }
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (moved) {
                        currentScript?.let {
                            it.overlayBarX = params.x
                            it.overlayBarY = params.y
                            onScriptMutated(it)
                        }
                    }
                    true
                }
                else -> false
            }
        }
    }

    private fun addNewStep(stepType: String) {
        val script = currentScript ?: return
        if (isRunning) {
            Toast.makeText(context, "Pause before editing targets", Toast.LENGTH_SHORT).show()
            return
        }
        val metrics = context.resources.displayMetrics
        val cx = (metrics.widthPixels / 2f) + ((script.steps.size % 4) * dp(24))
        val cy = (metrics.heightPixels / 2f) + ((script.steps.size % 4) * dp(24))
        val step = if (stepType == NativeStep.TYPE_SWIPE) {
            NativeStep(
                type = NativeStep.TYPE_SWIPE,
                x = cx,
                y = cy,
                endX = cx,
                endY = (cy - dp(120)).coerceAtLeast(dp(60).toFloat()),
                durationMs = 300L,
                delayAfterMs = 400L
            )
        } else {
            NativeStep(
                type = NativeStep.TYPE_TAP,
                x = cx,
                y = cy,
                durationMs = 50L,
                delayAfterMs = 300L
            )
        }
        script.steps.add(step)
        renderAllMarkers()
        onScriptMutated(script)
    }

    private fun toggleTargetsVisibility() {
        targetsVisible = !targetsVisible
        val vis = if (targetsVisible) View.VISIBLE else View.GONE
        markerEntries.forEach { it.view.visibility = vis }
        swipeLineView?.visibility = vis
    }

    private fun renderAllMarkers() {
        clearMarkers()
        val script = currentScript ?: return
        val sizePx = dp(script.markerSizeDp)

        script.steps.forEachIndexed { index, step ->
            val number = index + 1
            val isDualPoint =
                step.type == NativeStep.TYPE_SWIPE || step.type == NativeStep.TYPE_PINCH
            val fillHex = when (step.type) {
                NativeStep.TYPE_SWIPE -> "#CC7C3AED"
                NativeStep.TYPE_PINCH -> "#CC0891B2"
                NativeStep.TYPE_COLOR_MATCH -> "#CCD97706"
                NativeStep.TYPE_IMAGE_MATCH -> "#CC059669"
                else -> "#CC2563EB"
            }

            addMarkerBadge(
                stepIndex = index,
                label = number.toString(),
                centerX = step.x,
                centerY = step.y,
                sizePx = sizePx,
                opacity = script.markerOpacity,
                fillColor = Color.parseColor(fillHex),
                onMoved = { newX, newY ->
                    step.x = newX
                    step.y = newY
                    if (isDualPoint) swipeLineView?.redraw()
                },
                onMoveFinished = { onScriptMutated(script) },
                onLongPress = {
                    if (!isRunning && script.steps.size > 1) {
                        script.steps.removeAt(index)
                        renderAllMarkers()
                        onScriptMutated(script)
                    }
                }
            )

            if (isDualPoint) {
                addMarkerBadge(
                    stepIndex = index,
                    label = if (step.type == NativeStep.TYPE_PINCH) "${number}P" else "${number}E",
                    centerX = step.endX,
                    centerY = step.endY,
                    sizePx = (sizePx * 0.85f).toInt().coerceAtLeast(dp(28)),
                    opacity = script.markerOpacity,
                    fillColor = Color.parseColor("#CCDB2777"),
                    onMoved = { newX, newY ->
                        step.endX = newX
                        step.endY = newY
                        swipeLineView?.redraw()
                    },
                    onMoveFinished = { onScriptMutated(script) },
                    onLongPress = {}
                )
            }
        }

        syncSwipeLineOverlay(script.steps)
        if (!targetsVisible) {
            markerEntries.forEach { it.view.visibility = View.GONE }
            swipeLineView?.visibility = View.GONE
        }
        if (isRunning) {
            updateMarkerTouchability(passThrough = true)
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun addMarkerBadge(
        stepIndex: Int,
        label: String,
        centerX: Float,
        centerY: Float,
        sizePx: Int,
        opacity: Float,
        fillColor: Int,
        onMoved: (Float, Float) -> Unit,
        onMoveFinished: () -> Unit,
        onLongPress: () -> Unit
    ) {
        val half = sizePx / 2
        val view = TextView(context).apply {
            text = label
            setTextColor(Color.WHITE)
            textSize = 13f
            gravity = Gravity.CENTER
            alpha = opacity
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(fillColor)
                setStroke(dp(2), Color.WHITE)
            }
        }

        val flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            (if (isRunning) WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE else 0)

        val params = WindowManager.LayoutParams(
            sizePx,
            sizePx,
            overlayWindowType(),
            flags,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = (centerX - half).toInt()
            y = (centerY - half).toInt()
        }

        var initialX = 0
        var initialY = 0
        var touchX = 0f
        var touchY = 0f
        var moved = false
        var downTime = 0L

        view.setOnTouchListener { _, event ->
            if (isRunning) return@setOnTouchListener false
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = params.x
                    initialY = params.y
                    touchX = event.rawX
                    touchY = event.rawY
                    moved = false
                    downTime = System.currentTimeMillis()
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = event.rawX - touchX
                    val dy = event.rawY - touchY
                    if (dx * dx + dy * dy > 16f) moved = true
                    params.x = initialX + dx.toInt()
                    params.y = initialY + dy.toInt()
                    try {
                        windowManager.updateViewLayout(view, params)
                    } catch (_: Exception) {
                    }
                    onMoved((params.x + half).toFloat(), (params.y + half).toFloat())
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (moved) {
                        onMoveFinished()
                    } else if (System.currentTimeMillis() - downTime >= 600L) {
                        onLongPress()
                    }
                    true
                }
                else -> false
            }
        }

        try {
            windowManager.addView(view, params)
            markerEntries.add(MarkerEntry(stepIndex, view, params, fillColor))
        } catch (_: Exception) {
        }
    }

    private fun updateMarkerTouchability(passThrough: Boolean) {
        markerEntries.forEach { entry ->
            entry.params.flags = if (passThrough) {
                entry.params.flags or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
            } else {
                entry.params.flags and WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE.inv()
            }
            try {
                windowManager.updateViewLayout(entry.view, entry.params)
            } catch (_: Exception) {
            }
        }
    }

    private fun clearMarkers() {
        markerEntries.forEach { entry ->
            try {
                windowManager.removeView(entry.view)
            } catch (_: Exception) {
            }
        }
        markerEntries.clear()
        highlightedStepIndex = -1
    }

    private fun hideInternal() {
        clearMarkers()
        swipeLineView?.let {
            try {
                windowManager.removeView(it)
            } catch (_: Exception) {
            }
        }
        swipeLineView = null
        controlBarView?.let {
            try {
                windowManager.removeView(it)
            } catch (_: Exception) {
            }
        }
        controlBarView = null
        controlBarParams = null
        playPauseButton = null
        collapseToggleButton = null
        collapsibleButtons.clear()
    }
}

private class SwipeLineOverlayView(context: Context) : View(context) {
    private var steps: List<NativeStep> = emptyList()
    private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#B3A855F7")
        strokeWidth = 6f
        style = Paint.Style.STROKE
    }

    fun updateSteps(newSteps: List<NativeStep>) {
        steps = newSteps.filter {
            it.type == NativeStep.TYPE_SWIPE || it.type == NativeStep.TYPE_PINCH
        }
        invalidate()
    }

    fun redraw() {
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        for (step in steps) {
            canvas.drawLine(step.x, step.y, step.endX, step.endY, linePaint)
        }
    }
}
