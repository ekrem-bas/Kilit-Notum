package com.ekrembas.KilitNotum

import android.content.Context
import android.content.Intent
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
        val backgroundOpacity = (settingsJson?.optDouble("backgroundOpacity", 0.40) ?: 0.40)
            .coerceIn(0.10, 0.90)
        val showCompletedTodos = settingsJson?.optBoolean("showCompletedTodos", true) ?: true
        val isDark = KilitNotWidgetHelper.isDarkTheme(context, settingsJson)

        val palette = KilitNotWidgetHelper.resolvePalette(
            isDark = isDark,
            isTransparent = isTransparent,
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
        if (position !in rows.indices) {
            return RemoteViews(context.packageName, R.layout.kilit_not_widget_loading)
        }
        return KilitNotWidgetHelper.buildRowRemoteViews(
            context = context,
            row = rows[position],
            foregroundColor = foregroundColor,
        )
    }

    override fun getLoadingView(): RemoteViews =
        RemoteViews(context.packageName, R.layout.kilit_not_widget_loading)

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long =
        if (position in rows.indices) rows[position].stableId else position.toLong()

    override fun hasStableIds(): Boolean = true
}
