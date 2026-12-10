package com.ekrembas.KilitNotum

import android.content.Context
import android.content.Intent
import android.util.TypedValue
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetPlugin

class KilitNotWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return KilitNotWidgetFactory(applicationContext)
    }
}

private class KilitNotWidgetFactory(
    private val context: Context,
) : RemoteViewsService.RemoteViewsFactory {

    private var rows: List<KilitNotWidgetHelper.WidgetRow> = emptyList()
    private var foregroundColor: Int = 0

    override fun onCreate() {
        loadRows()
    }

    override fun onDataSetChanged() {
        loadRows()
    }

    private fun loadRows() {
        val widgetData = HomeWidgetPlugin.getData(context)
        val noteJson = KilitNotWidgetHelper.parseJsonObject(
            widgetData.getString(KilitNotWidgetHelper.NOTE_JSON_KEY, null),
        )
        val settingsJson = KilitNotWidgetHelper.parseJsonObject(
            widgetData.getString(KilitNotWidgetHelper.SETTINGS_JSON_KEY, null),
        )

        val isTransparent = settingsJson?.optBoolean("isTransparentBackground", true) ?: true
        val isFrostedGlass = settingsJson?.optBoolean("isFrostedGlassEnabled", true) ?: true
        val backgroundOpacity = (settingsJson?.optDouble("backgroundOpacity", 0.40) ?: 0.40)
            .coerceIn(0.10, 0.90)
        val showCompletedTodos = settingsJson?.optBoolean("showCompletedTodos", true) ?: true
        val isDark = KilitNotWidgetHelper.isDarkTheme(context, settingsJson)

        val palette = KilitNotWidgetHelper.resolvePalette(
            isDark = isDark,
            isTransparent = isTransparent,
            isFrostedGlass = isFrostedGlass,
            opacity = backgroundOpacity,
        )
        foregroundColor = palette.foregroundColor
        rows = KilitNotWidgetHelper.buildWidgetRows(
            noteJson = noteJson,
            showCompletedTodos = showCompletedTodos,
            palette = palette,
        )
    }

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount(): Int = rows.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.kilit_not_widget_item)
        if (position !in rows.indices) return views

        val row = rows[position]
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
                    putExtra(
                        KilitNotWidgetHelper.EXTRA_ITEM_ACTION,
                        KilitNotWidgetHelper.ACTION_TOGGLE_INLINE_CHECKBOX,
                    )
                    putExtra(KilitNotWidgetHelper.EXTRA_LINE_INDEX, row.inlineLineIndex)
                }
                row.todoId != null -> {
                    putExtra(
                        KilitNotWidgetHelper.EXTRA_ITEM_ACTION,
                        KilitNotWidgetHelper.ACTION_TOGGLE_TODO,
                    )
                    putExtra(KilitNotWidgetHelper.EXTRA_TODO_ID, row.todoId)
                }
                else -> {
                    putExtra(
                        KilitNotWidgetHelper.EXTRA_ITEM_ACTION,
                        KilitNotWidgetHelper.ACTION_OPEN_APP,
                    )
                }
            }
        }
        views.setOnClickFillInIntent(R.id.widget_item_root, fillInIntent)
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = false
}
