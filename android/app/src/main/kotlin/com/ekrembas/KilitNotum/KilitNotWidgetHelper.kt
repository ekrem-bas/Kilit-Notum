package com.ekrembas.KilitNotum

import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.text.Layout
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.AbsoluteSizeSpan
import android.text.style.AlignmentSpan
import android.text.style.BackgroundColorSpan
import android.text.style.ForegroundColorSpan
import android.text.style.RelativeSizeSpan
import android.text.style.StrikethroughSpan
import android.text.style.StyleSpan
import android.text.style.UnderlineSpan
import android.util.TypedValue
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToInt

object KilitNotWidgetHelper {

    const val NOTE_JSON_KEY = "kilit_not_note_json"
    const val SETTINGS_JSON_KEY = "kilit_not_settings_json"
    const val NOTE_PLAIN_BODY_KEY = "kilit_not_plain_body"
    const val WIDGET_DIRTY_KEY = "kilit_not_widget_dirty"

    const val ACTION_WIDGET_ITEM_CLICK = "com.ekrembas.KilitNotum.ACTION_WIDGET_ITEM_CLICK"
    const val EXTRA_ITEM_ACTION = "extra_item_action"
    const val ACTION_TOGGLE_INLINE_CHECKBOX = "toggle_inline_checkbox"
    const val ACTION_TOGGLE_TODO = "toggle_todo"
    const val ACTION_OPEN_APP = "open_app"
    const val EXTRA_LINE_INDEX = "extra_line_index"
    const val EXTRA_TODO_ID = "extra_todo_id"

    data class WidgetPalette(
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

    data class WidgetRow(
        val span: CharSequence,
        val fontSizeSp: Float,
        val inlineLineIndex: Int? = null,
        val todoId: String? = null,
        val stableId: Long = 0L,
    )

    fun isNoteEmpty(noteJson: JSONObject?): Boolean {
        if (noteJson == null) return true
        val rawTitle = noteJson.optString("title", "").trim()
        val segments = noteJson.optJSONArray("segments")
        val todos = noteJson.optJSONArray("todos")
        val hasSegments = segments != null && segments.length() > 0
        val hasTodos = todos != null && todos.length() > 0
        return rawTitle.isEmpty() && !hasSegments && !hasTodos
    }

    fun buildRowRemoteViews(
        context: Context,
        row: WidgetRow,
        foregroundColor: Int,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.kilit_not_widget_item)
        views.setTextViewText(R.id.widget_item_text, row.span)
        views.setTextColor(R.id.widget_item_text, foregroundColor)
        views.setTextViewTextSize(
            R.id.widget_item_text,
            TypedValue.COMPLEX_UNIT_SP,
            row.fontSizeSp,
        )

        val fillInIntent = Intent().apply {
            when {
                row.inlineLineIndex != null -> {
                    putExtra(EXTRA_ITEM_ACTION, ACTION_TOGGLE_INLINE_CHECKBOX)
                    putExtra(EXTRA_LINE_INDEX, row.inlineLineIndex)
                }
                row.todoId != null -> {
                    putExtra(EXTRA_ITEM_ACTION, ACTION_TOGGLE_TODO)
                    putExtra(EXTRA_TODO_ID, row.todoId)
                }
                else -> {
                    putExtra(EXTRA_ITEM_ACTION, ACTION_OPEN_APP)
                }
            }
        }
        views.setOnClickFillInIntent(R.id.widget_item_root, fillInIntent)
        return views
    }

    fun parseJsonObject(raw: String?): JSONObject? {
        if (raw.isNullOrBlank()) return null
        return try {
            JSONObject(raw)
        } catch (_: Exception) {
            null
        }
    }

    fun isDarkTheme(context: Context, settingsJson: JSONObject?): Boolean {
        val themePref = settingsJson?.optString("themePreference", "system") ?: "system"
        return when (themePref) {
            "dark" -> true
            "light" -> false
            else -> {
                val nightMode =
                    context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
                nightMode == Configuration.UI_MODE_NIGHT_YES
            }
        }
    }

    fun resolvePalette(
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

    fun buildWidgetRows(
        noteJson: JSONObject?,
        showCompletedTodos: Boolean,
        palette: WidgetPalette,
    ): List<WidgetRow> {
        if (noteJson == null) return emptyList()
        val fontSize = noteJson.optDouble("fontSize", 16.0)
            .coerceIn(12.0, 24.0)
            .toFloat()
        val alignment = noteJson.optString("alignment", "left")
        val segments = noteJson.optJSONArray("segments")
        val todos = noteJson.optJSONArray("todos")

        val rows = mutableListOf<WidgetRow>()
        if (segments != null && segments.length() > 0) {
            rows.addAll(
                buildStyledBodyRows(
                    segments = segments,
                    alignment = alignment,
                    fontSize = fontSize,
                    showCompletedTodos = showCompletedTodos,
                    palette = palette,
                ),
            )
        }

        if (todos != null && todos.length() > 0) {
            for (i in 0 until todos.length()) {
                val todo = todos.optJSONObject(i) ?: continue
                val isCompleted = todo.optBoolean("isCompleted", false)
                if (isCompleted && !showCompletedTodos) continue

                val id = todo.optString("id", "")
                val text = todo.optString("text", "").ifBlank { "Yeni yapılacak madde" }
                val builder = SpannableStringBuilder()
                builder.append(if (isCompleted) "◉ " else "○ ")
                val textStart = builder.length
                builder.append(text)
                val end = builder.length

                builder.setSpan(
                    RelativeSizeSpan(1.4f),
                    0,
                    1,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(
                        if (isCompleted) palette.secondaryColor else palette.mutedColor,
                    ),
                    0,
                    1,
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

                val stableTodoId = if (id.isNotEmpty()) {
                    (1L shl 32) or (id.hashCode().toLong() and 0xFFFFFFFFL)
                } else {
                    (1L shl 33) + i.toLong()
                }
                rows.add(
                    WidgetRow(
                        span = builder,
                        fontSizeSp = fontSize,
                        todoId = id.ifEmpty { null },
                        stableId = stableTodoId,
                    ),
                )
            }
        }
        return rows
    }

    private fun buildStyledBodyRows(
        segments: JSONArray,
        alignment: String,
        fontSize: Float,
        showCompletedTodos: Boolean,
        palette: WidgetPalette,
    ): List<WidgetRow> {
        data class StyledPart(
            val text: String,
            val isBold: Boolean,
            val isItalic: Boolean,
            val isUnderline: Boolean,
            val isStrikethrough: Boolean,
            val inkKey: String,
            val highlightKey: String,
            val fontSize: Float?,
        )

        val lines = mutableListOf<MutableList<StyledPart>>(mutableListOf())
        for (i in 0 until segments.length()) {
            val obj = segments.optJSONObject(i) ?: continue
            val text = obj.optString("text", "")
            val rawFontSize = obj.optDouble("fontSize", Double.NaN)
            val partFontSize = if (rawFontSize.isNaN()) {
                null
            } else {
                rawFontSize.coerceIn(12.0, 24.0).toFloat()
            }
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
                            fontSize = partFontSize,
                        ),
                    )
                }
                if (p < parts.lastIndex) {
                    lines.add(mutableListOf())
                }
            }
        }

        val rows = mutableListOf<WidgetRow>()
        for (lineIndex in lines.indices) {
            val line = lines[lineIndex]
            val lineText = line.joinToString("") { it.text }
            val isChecked = lineText.startsWith("☑ ")
            val isUnchecked = lineText.startsWith("☐ ")
            if (isChecked && !showCompletedTodos) continue

            val builder = SpannableStringBuilder()
            for (part in line) {
                val start = builder.length
                val textToAppend = if (start == 0 && (isChecked || isUnchecked)) {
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
                if (part.fontSize != null) {
                    builder.setSpan(
                        AbsoluteSizeSpan(part.fontSize.roundToInt(), true),
                        start,
                        end,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
            }

            if ((isChecked || isUnchecked) && builder.isNotEmpty()) {
                builder.setSpan(
                    RelativeSizeSpan(1.4f),
                    0,
                    1,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(
                        if (isChecked) palette.secondaryColor else palette.mutedColor,
                    ),
                    0,
                    1,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }

            if (isChecked && builder.length > 1) {
                builder.setSpan(
                    StrikethroughSpan(),
                    1,
                    builder.length,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
                builder.setSpan(
                    ForegroundColorSpan(palette.mutedColor),
                    1,
                    builder.length,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }

            if (alignment == "center" && builder.isNotEmpty()) {
                builder.setSpan(
                    AlignmentSpan.Standard(Layout.Alignment.ALIGN_CENTER),
                    0,
                    builder.length,
                    Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                )
            }

            rows.add(
                WidgetRow(
                    span = builder,
                    fontSizeSp = fontSize,
                    inlineLineIndex = if (isChecked || isUnchecked) lineIndex else null,
                    stableId = lineIndex.toLong(),
                ),
            )
        }
        return rows
    }

    fun toggleInlineCheckbox(widgetData: SharedPreferences, targetLineIndex: Int): Boolean {
        if (targetLineIndex < 0) return false
        val noteJson = parseJsonObject(widgetData.getString(NOTE_JSON_KEY, null)) ?: return false
        val segments = noteJson.optJSONArray("segments") ?: return false

        var currentLine = 0
        var atLineStart = true
        var toggled = false

        for (i in 0 until segments.length()) {
            val seg = segments.optJSONObject(i) ?: continue
            val text = seg.optString("text", "")
            if (text.isEmpty()) continue

            val updated = StringBuilder(text.length)
            var idx = 0
            while (idx < text.length) {
                val ch = text[idx]
                if (!toggled && atLineStart && currentLine == targetLineIndex) {
                    if (ch == '☐') {
                        updated.append('☑')
                        toggled = true
                        atLineStart = false
                        idx++
                        continue
                    } else if (ch == '☑') {
                        updated.append('☐')
                        toggled = true
                        atLineStart = false
                        idx++
                        continue
                    }
                }
                updated.append(ch)
                if (ch == '\n') {
                    currentLine++
                    atLineStart = true
                } else {
                    atLineStart = false
                }
                idx++
            }
            seg.put("text", updated.toString())
        }

        if (!toggled) return false

        val plainBuilder = StringBuilder()
        for (i in 0 until segments.length()) {
            val seg = segments.optJSONObject(i) ?: continue
            plainBuilder.append(seg.optString("text", ""))
        }
        val nextPlainBody = plainBuilder.toString()
        noteJson.put("plainBody", nextPlainBody)

        widgetData.edit()
            .putString(NOTE_JSON_KEY, noteJson.toString())
            .putString(NOTE_PLAIN_BODY_KEY, nextPlainBody)
            .putBoolean(WIDGET_DIRTY_KEY, true)
            .commit()
        return true
    }

    fun toggleTodoItem(widgetData: SharedPreferences, targetTodoId: String): Boolean {
        if (targetTodoId.isEmpty()) return false
        val noteJson = parseJsonObject(widgetData.getString(NOTE_JSON_KEY, null)) ?: return false
        val todos = noteJson.optJSONArray("todos") ?: return false

        var toggled = false
        for (i in 0 until todos.length()) {
            val todo = todos.optJSONObject(i) ?: continue
            if (todo.optString("id", "") == targetTodoId) {
                todo.put("isCompleted", !todo.optBoolean("isCompleted", false))
                toggled = true
                break
            }
        }
        if (!toggled) return false

        widgetData.edit()
            .putString(NOTE_JSON_KEY, noteJson.toString())
            .putBoolean(WIDGET_DIRTY_KEY, true)
            .commit()
        return true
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
}
