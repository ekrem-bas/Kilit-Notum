package com.ekrembas.KilitNotum

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.Context
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.text.Layout
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.AlignmentSpan
import android.text.style.BackgroundColorSpan
import android.text.style.ForegroundColorSpan
import android.text.style.RelativeSizeSpan
import android.text.style.StrikethroughSpan
import android.text.style.StyleSpan
import android.text.style.UnderlineSpan
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToInt

open class KilitNotWidgetProvider : HomeWidgetProvider() {

    protected open val alwaysHideWhenEmpty: Boolean = false

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(
            context,
            appWidgetManager,
            intArrayOf(appWidgetId),
            HomeWidgetPlugin.getData(context),
        )
    }

    override fun onRestored(
        context: Context,
        oldWidgetIds: IntArray,
        newWidgetIds: IntArray,
    ) {
        super.onRestored(context, oldWidgetIds, newWidgetIds)
        onUpdate(
            context,
            AppWidgetManager.getInstance(context),
            newWidgetIds,
            HomeWidgetPlugin.getData(context),
        )
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val noteJson = parseJsonObject(widgetData.getString("kilit_not_note_json", null))
        val settingsJson = parseJsonObject(widgetData.getString("kilit_not_settings_json", null))

        val isTransparent = settingsJson?.optBoolean("isTransparentBackground", true) ?: true
        val backgroundOpacity = (settingsJson?.optDouble("backgroundOpacity", 0.40) ?: 0.40)
            .coerceIn(0.10, 0.90)
        val showCompletedTodos = settingsJson?.optBoolean("showCompletedTodos", true) ?: true
        val showTimeBadge = settingsJson?.optBoolean("showTimeBadge", true) ?: true
        val themePref = settingsJson?.optString("themePreference", "system") ?: "system"

        val isDark = when (themePref) {
            "dark" -> true
            "light" -> false
            else -> {
                val nightMode = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
                nightMode == Configuration.UI_MODE_NIGHT_YES
            }
        }

        val palette = resolvePalette(isDark, isTransparent, backgroundOpacity)

        val rawTitle = noteJson?.optString("title", "")?.trim().orEmpty()
        val segments = noteJson?.optJSONArray("segments")
        val todos = noteJson?.optJSONArray("todos")
        val timeBadge = noteJson?.optString("displayTimeBadge", "")?.trim().orEmpty()
        val alignment = noteJson?.optString("alignment", "left") ?: "left"
        val fontSize = (noteJson?.optDouble("fontSize", 15.0) ?: 15.0)
            .coerceIn(13.0, 18.0)
            .toFloat()

        val hasSegments = segments != null && segments.length() > 0
        val hasTodos = todos != null && todos.length() > 0
        val isEmpty = rawTitle.isEmpty() && !hasSegments && !hasTodos

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.kilit_not_widget)
            val options = appWidgetManager.getAppWidgetOptions(widgetId)
            val shouldHideEmpty =
                isEmpty && (alwaysHideWhenEmpty || isKeyguardHost(options))

            if (shouldHideEmpty) {
                views.setViewVisibility(android.R.id.background, View.GONE)
                views.setViewVisibility(R.id.widget_bg_fill, View.GONE)
                views.setViewVisibility(R.id.widget_bg_border, View.GONE)
                views.setViewVisibility(R.id.widget_content, View.GONE)
                appWidgetManager.updateAppWidget(widgetId, views)
                continue
            }

            views.setViewVisibility(android.R.id.background, View.VISIBLE)
            views.setViewVisibility(R.id.widget_bg_fill, View.VISIBLE)
            views.setViewVisibility(R.id.widget_bg_border, View.VISIBLE)
            views.setViewVisibility(R.id.widget_content, View.VISIBLE)

            val launchIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
            )
            views.setOnClickPendingIntent(android.R.id.background, launchIntent)

            applyTintAndAlpha(views, R.id.widget_bg_fill, palette.fillRgb, palette.fillAlpha)
            applyTintAndAlpha(views, R.id.widget_bg_border, palette.borderRgb, palette.borderAlpha)

            views.setTextColor(R.id.widget_title, palette.foregroundColor)
            views.setTextColor(R.id.widget_time, palette.mutedColor)
            views.setTextColor(R.id.widget_body, palette.foregroundColor)
            views.setTextColor(R.id.widget_todos, palette.foregroundColor)
            views.setTextViewTextSize(R.id.widget_body, TypedValue.COMPLEX_UNIT_SP, fontSize)

            if (isEmpty) {
                views.setTextViewText(R.id.widget_title, "Kilit Notum")
                views.setViewVisibility(R.id.widget_time, View.GONE)
                views.setTextViewText(
                    R.id.widget_body,
                    "Kilit ekranın şu an boş. Not eklemek için dokun.",
                )
                views.setTextColor(R.id.widget_body, palette.mutedColor)
                views.setViewVisibility(R.id.widget_todos, View.GONE)
            } else {
                views.setTextViewText(
                    R.id.widget_title,
                    if (rawTitle.isNotEmpty()) rawTitle else "Kilit Notum",
                )

                if (showTimeBadge && timeBadge.isNotEmpty()) {
                    views.setTextViewText(R.id.widget_time, timeBadge)
                    views.setViewVisibility(R.id.widget_time, View.VISIBLE)
                } else {
                    views.setViewVisibility(R.id.widget_time, View.GONE)
                }

                if (segments != null && segments.length() > 0) {
                    val bodySpan = buildStyledBody(
                        segments = segments,
                        alignment = alignment,
                        showCompletedTodos = showCompletedTodos,
                        palette = palette,
                    )
                    if (bodySpan.isNotEmpty()) {
                        views.setTextViewText(R.id.widget_body, bodySpan)
                        views.setViewVisibility(R.id.widget_body, View.VISIBLE)
                    } else {
                        views.setViewVisibility(R.id.widget_body, View.GONE)
                    }
                } else {
                    views.setViewVisibility(R.id.widget_body, View.GONE)
                }

                if (todos != null && todos.length() > 0) {
                    val todoSpan = buildTodosSpan(
                        todos = todos,
                        showCompletedTodos = showCompletedTodos,
                        palette = palette,
                    )
                    if (todoSpan.isNotEmpty()) {
                        views.setTextViewText(R.id.widget_todos, todoSpan)
                        views.setViewVisibility(R.id.widget_todos, View.VISIBLE)
                    } else {
                        views.setViewVisibility(R.id.widget_todos, View.GONE)
                    }
                } else {
                    views.setViewVisibility(R.id.widget_todos, View.GONE)
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun isKeyguardHost(options: Bundle): Boolean {
        val category = options.getInt(AppWidgetManager.OPTION_APPWIDGET_HOST_CATEGORY, -1)
        if (category != -1 && (category and AppWidgetProviderInfo.WIDGET_CATEGORY_KEYGUARD) != 0) {
            return true
        }
        for (key in options.keySet()) {
            val lower = key.lowercase()
            if (lower.contains("keyguard") ||
                lower.contains("lockscreen") ||
                lower.contains("lock_screen") ||
                lower.contains("lockstar")
            ) {
                @Suppress("DEPRECATION")
                val value = options.get(key)
                if (value == true || (value is Int && value > 0)) {
                    return true
                }
            }
        }
        return false
    }

    private fun applyTintAndAlpha(
        views: RemoteViews,
        viewId: Int,
        rgb: Int,
        alpha: Int,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setInt(viewId, "setImageAlpha", 255)
            val argb = Color.argb(alpha, Color.red(rgb), Color.green(rgb), Color.blue(rgb))
            views.setColorStateList(viewId, "setImageTintList", ColorStateList.valueOf(argb))
        } else {
            views.setInt(viewId, "setColorFilter", rgb)
            views.setInt(viewId, "setImageAlpha", alpha)
        }
    }

    private fun parseJsonObject(raw: String?): JSONObject? {
        if (raw.isNullOrBlank()) return null
        return try {
            JSONObject(raw)
        } catch (_: Exception) {
            null
        }
    }

    private fun buildStyledBody(
        segments: JSONArray,
        alignment: String,
        showCompletedTodos: Boolean,
        palette: WidgetPalette,
    ): SpannableStringBuilder {
        data class StyledPart(
            val text: String,
            val isBold: Boolean,
            val isItalic: Boolean,
            val isUnderline: Boolean,
            val isStrikethrough: Boolean,
            val inkKey: String,
            val highlightKey: String,
        )

        val lines = mutableListOf<MutableList<StyledPart>>(mutableListOf())
        for (i in 0 until segments.length()) {
            val obj = segments.optJSONObject(i) ?: continue
            val text = obj.optString("text", "")
            val parts = text.split('\n')
            for (p in parts.indices) {
                if (parts[p].isNotEmpty()) {
                    lines.last().add(
                        StyledPart(
                            text = parts[p],
                            isBold = obj.optBoolean("isBold", false),
                            isItalic = obj.optBoolean("isItalic", false),
                            isUnderline = obj.optBoolean("isUnderline", false),
                            isStrikethrough = obj.optBoolean("isStrikethrough", false),
                            inkKey = obj.optString("inkColor", "default"),
                            highlightKey = obj.optString("highlightColor", "none"),
                        ),
                    )
                }
                if (p < parts.lastIndex) {
                    lines.add(mutableListOf())
                }
            }
        }

        val builder = SpannableStringBuilder()
        var wroteLine = false
        for (line in lines) {
            val lineText = line.joinToString("") { it.text }
            val isChecked = lineText.startsWith("☑ ")
            val isUnchecked = lineText.startsWith("☐ ")
            if (isChecked && !showCompletedTodos) continue

            if (wroteLine) builder.append('\n')
            wroteLine = true

            val lineStart = builder.length
            for (part in line) {
                val start = builder.length
                val textToAppend = if (start == lineStart && (isChecked || isUnchecked)) {
                    val glyph = if (isChecked) "◉" else "○"
                    glyph + part.text.substring(1)
                } else {
                    part.text
                }
                builder.append(textToAppend)
                val end = builder.length
                if (start >= end) continue

                val styleFlag = when {
                    part.isBold && part.isItalic -> Typeface.BOLD_ITALIC
                    part.isBold -> Typeface.BOLD
                    part.isItalic -> Typeface.ITALIC
                    else -> Typeface.NORMAL
                }
                if (styleFlag != Typeface.NORMAL) {
                    builder.setSpan(
                        StyleSpan(styleFlag),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
                if (part.isUnderline) {
                    builder.setSpan(
                        UnderlineSpan(),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
                if (part.isStrikethrough) {
                    builder.setSpan(
                        StrikethroughSpan(),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
                val inkColor = resolveInkColor(part.inkKey, palette)
                if (inkColor != null) {
                    builder.setSpan(
                        ForegroundColorSpan(inkColor),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
                val highlightColor = resolveHighlightColor(part.highlightKey, palette)
                if (highlightColor != null) {
                    builder.setSpan(
                        BackgroundColorSpan(highlightColor),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
            }

            if ((isChecked || isUnchecked) && builder.length > lineStart) {
                builder.setSpan(
                    RelativeSizeSpan(1.15f),
                    lineStart,
                    lineStart + 1,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(
                        if (isChecked) palette.secondaryColor else palette.mutedColor,
                    ),
                    lineStart,
                    lineStart + 1,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }

            if (isChecked && builder.length > lineStart + 1) {
                builder.setSpan(
                    StrikethroughSpan(),
                    lineStart + 1,
                    builder.length,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(palette.mutedColor),
                    lineStart + 1,
                    builder.length,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }
        }

        if (alignment == "center" && builder.isNotEmpty()) {
            builder.setSpan(
                AlignmentSpan.Standard(Layout.Alignment.ALIGN_CENTER),
                0,
                builder.length,
                Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
            )
        }

        return builder
    }

    private fun buildTodosSpan(
        todos: JSONArray,
        showCompletedTodos: Boolean,
        palette: WidgetPalette,
    ): SpannableStringBuilder {
        val builder = SpannableStringBuilder()
        var wroteRow = false

        for (i in 0 until todos.length()) {
            val todo = todos.optJSONObject(i) ?: continue
            val isCompleted = todo.optBoolean("isCompleted", false)
            if (isCompleted && !showCompletedTodos) continue

            if (wroteRow) builder.append('\n')
            wroteRow = true

            val text = todo.optString("text", "").ifBlank { "Yeni yapılacak madde" }
            val start = builder.length
            builder.append(if (isCompleted) "◉ " else "○ ")
            val textStart = builder.length
            builder.append(text)
            val end = builder.length

            builder.setSpan(
                RelativeSizeSpan(1.15f),
                start,
                start + 1,
                Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
            )
            builder.setSpan(
                ForegroundColorSpan(
                    if (isCompleted) palette.secondaryColor else palette.mutedColor,
                ),
                start,
                start + 1,
                Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
            )

            if (isCompleted) {
                builder.setSpan(
                    StrikethroughSpan(),
                    textStart,
                    end,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(palette.mutedColor),
                    textStart,
                    end,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }
        }
        return builder
    }

    private fun resolveInkColor(key: String, palette: WidgetPalette): Int? =
        when (key) {
            "terracotta" -> palette.inkTerracotta
            "forest" -> palette.inkForest
            "ocean" -> palette.inkOcean
            else -> null
        }

    private fun resolveHighlightColor(key: String, palette: WidgetPalette): Int? =
        when (key) {
            "amber" -> palette.highlightAmber
            "mint" -> palette.highlightMint
            "blush" -> palette.highlightBlush
            else -> null
        }

    private fun resolvePalette(
        isDark: Boolean,
        isTransparent: Boolean,
        opacity: Double,
    ): WidgetPalette {
        val alphaInt = (opacity * 255).roundToInt().coerceIn(26, 230)
        return if (isTransparent) {
            if (isDark) {
                WidgetPalette(
                    fillRgb = Color.parseColor("#1C1C18"),
                    fillAlpha = alphaInt,
                    borderRgb = Color.parseColor("#57423D"),
                    borderAlpha = 255,
                    foregroundColor = Color.parseColor("#E6E2DC"),
                    mutedColor = Color.parseColor("#DEC0B9"),
                    secondaryColor = Color.parseColor("#95D4B3"),
                    inkTerracotta = Color.parseColor("#FFB4A2"),
                    inkForest = Color.parseColor("#95D4B3"),
                    inkOcean = Color.parseColor("#7CD3EA"),
                    highlightAmber = Color.parseColor("#5A4A1C"),
                    highlightMint = Color.parseColor("#174534"),
                    highlightBlush = Color.parseColor("#5C2830"),
                )
            } else {
                WidgetPalette(
                    fillRgb = Color.parseColor("#31302D"),
                    fillAlpha = alphaInt,
                    borderRgb = Color.parseColor("#FFFFFF"),
                    borderAlpha = 64,
                    foregroundColor = Color.parseColor("#FFFFFF"),
                    mutedColor = Color.argb(204, 0xFF, 0xFF, 0xFF),
                    secondaryColor = Color.parseColor("#95D4B3"),
                    inkTerracotta = Color.parseColor("#FFB4A2"),
                    inkForest = Color.parseColor("#95D4B3"),
                    inkOcean = Color.parseColor("#7CD3EA"),
                    highlightAmber = Color.parseColor("#5A4A1C"),
                    highlightMint = Color.parseColor("#174534"),
                    highlightBlush = Color.parseColor("#5C2830"),
                )
            }
        } else {
            if (isDark) {
                WidgetPalette(
                    fillRgb = Color.parseColor("#1C1C18"),
                    fillAlpha = 255,
                    borderRgb = Color.parseColor("#57423D"),
                    borderAlpha = 255,
                    foregroundColor = Color.parseColor("#E6E2DC"),
                    mutedColor = Color.parseColor("#DEC0B9"),
                    secondaryColor = Color.parseColor("#95D4B3"),
                    inkTerracotta = Color.parseColor("#FFB4A2"),
                    inkForest = Color.parseColor("#95D4B3"),
                    inkOcean = Color.parseColor("#7CD3EA"),
                    highlightAmber = Color.parseColor("#5A4A1C"),
                    highlightMint = Color.parseColor("#174534"),
                    highlightBlush = Color.parseColor("#5C2830"),
                )
            } else {
                WidgetPalette(
                    fillRgb = Color.parseColor("#F7F3ED"),
                    fillAlpha = 255,
                    borderRgb = Color.parseColor("#DEC0B9"),
                    borderAlpha = 255,
                    foregroundColor = Color.parseColor("#1C1C18"),
                    mutedColor = Color.parseColor("#57423D"),
                    secondaryColor = Color.parseColor("#2C694E"),
                    inkTerracotta = Color.parseColor("#B84A2E"),
                    inkForest = Color.parseColor("#2C694E"),
                    inkOcean = Color.parseColor("#005E6E"),
                    highlightAmber = Color.parseColor("#FDE68A"),
                    highlightMint = Color.parseColor("#D1FAE5"),
                    highlightBlush = Color.parseColor("#FFE4E6"),
                )
            }
        }
    }

    private data class WidgetPalette(
        val fillRgb: Int,
        val fillAlpha: Int,
        val borderRgb: Int,
        val borderAlpha: Int,
        val foregroundColor: Int,
        val mutedColor: Int,
        val secondaryColor: Int,
        val inkTerracotta: Int,
        val inkForest: Int,
        val inkOcean: Int,
        val highlightAmber: Int,
        val highlightMint: Int,
        val highlightBlush: Int,
    )
}
