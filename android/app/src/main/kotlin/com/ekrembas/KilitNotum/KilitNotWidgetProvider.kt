package com.ekrembas.KilitNotum

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.concurrent.ConcurrentHashMap

open class KilitNotWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val MAX_INLINE_COLLECTION_ROWS = 60
        private val lastRenderedHiddenState = ConcurrentHashMap<Int, Boolean>()
    }

    protected open val alwaysHideWhenEmpty: Boolean = false

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == KilitNotWidgetHelper.ACTION_WIDGET_ITEM_CLICK) {
            val itemAction = intent.getStringExtra(KilitNotWidgetHelper.EXTRA_ITEM_ACTION)
            val widgetData = HomeWidgetPlugin.getData(context)
            val changed = when (itemAction) {
                KilitNotWidgetHelper.ACTION_TOGGLE_INLINE_CHECKBOX -> {
                    val lineIndex = intent.getIntExtra(KilitNotWidgetHelper.EXTRA_LINE_INDEX, -1)
                    KilitNotWidgetHelper.toggleInlineCheckbox(widgetData, lineIndex)
                }
                KilitNotWidgetHelper.ACTION_TOGGLE_TODO -> {
                    val todoId = intent.getStringExtra(KilitNotWidgetHelper.EXTRA_TODO_ID).orEmpty()
                    KilitNotWidgetHelper.toggleTodoItem(widgetData, todoId)
                }
                KilitNotWidgetHelper.ACTION_OPEN_APP -> {
                    val launchIntent = Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
                    context.startActivity(launchIntent)
                    false
                }
                else -> false
            }

            if (changed) {
                refreshAllWidgets(context, widgetData)
            }
            return
        }
        super.onReceive(context, intent)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val widgetData = HomeWidgetPlugin.getData(context)
        val noteJson = KilitNotWidgetHelper.parseJsonObject(
            widgetData.getString(KilitNotWidgetHelper.NOTE_JSON_KEY, null),
        )
        val isEmpty = KilitNotWidgetHelper.isNoteEmpty(noteJson)
        val shouldHideEmpty = isEmpty && (alwaysHideWhenEmpty || isKeyguardHost(newOptions))
        if (lastRenderedHiddenState[appWidgetId] == shouldHideEmpty) {
            // Avoid re-binding ListView/RemoteViews during drag or resize when visibility is unchanged.
            return
        }
        onUpdate(
            context,
            appWidgetManager,
            intArrayOf(appWidgetId),
            widgetData,
        )
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        for (widgetId in appWidgetIds) {
            lastRenderedHiddenState.remove(widgetId)
        }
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
        val noteJson = KilitNotWidgetHelper.parseJsonObject(
            widgetData.getString(KilitNotWidgetHelper.NOTE_JSON_KEY, null),
        )
        val settingsJson = KilitNotWidgetHelper.parseJsonObject(
            widgetData.getString(KilitNotWidgetHelper.SETTINGS_JSON_KEY, null),
        )

        val isTransparent = settingsJson?.optBoolean("isTransparentBackground", true) ?: true
        val backgroundOpacity = (settingsJson?.optDouble("backgroundOpacity", 0.40) ?: 0.40)
            .coerceIn(0.10, 0.90)
        val showTimeBadge = settingsJson?.optBoolean("showTimeBadge", true) ?: true
        val showCompletedTodos = settingsJson?.optBoolean("showCompletedTodos", true) ?: true
        val isDark = KilitNotWidgetHelper.isDarkTheme(context, settingsJson)

        val palette = KilitNotWidgetHelper.resolvePalette(
            isDark = isDark,
            isTransparent = isTransparent,
            opacity = backgroundOpacity,
        )

        val rawTitle = noteJson?.optString("title", "")?.trim().orEmpty()
        val timeBadge = noteJson?.optString("displayTimeBadge", "")?.trim().orEmpty()
        val isEmpty = KilitNotWidgetHelper.isNoteEmpty(noteJson)
        val rows = if (isEmpty) {
            emptyList()
        } else {
            KilitNotWidgetHelper.buildWidgetRows(
                noteJson = noteJson,
                showCompletedTodos = showCompletedTodos,
                palette = palette,
            )
        }

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.kilit_not_widget)
            val options = appWidgetManager.getAppWidgetOptions(widgetId)
            val shouldHideEmpty =
                isEmpty && (alwaysHideWhenEmpty || isKeyguardHost(options))
            lastRenderedHiddenState[widgetId] = shouldHideEmpty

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
            views.setOnClickPendingIntent(R.id.widget_header, launchIntent)
            views.setOnClickPendingIntent(R.id.widget_empty_body, launchIntent)

            applyTintAndAlpha(views, R.id.widget_bg_fill, palette.fillRgb, palette.fillAlpha)
            applyTintAndAlpha(views, R.id.widget_bg_border, palette.borderRgb, palette.borderAlpha)

            views.setTextColor(R.id.widget_title, palette.foregroundColor)
            views.setTextColor(R.id.widget_time, palette.mutedColor)

            var needsRemoteAdapterNotify = false

            if (isEmpty) {
                views.setTextViewText(R.id.widget_title, "Kilit Notum")
                views.setViewVisibility(R.id.widget_time, View.GONE)
                views.setTextViewText(
                    R.id.widget_empty_body,
                    "Kilit ekranın şu an boş. Not eklemek için dokun.",
                )
                views.setTextColor(R.id.widget_empty_body, palette.mutedColor)
                views.setViewVisibility(R.id.widget_empty_body, View.VISIBLE)
                views.setViewVisibility(R.id.widget_list, View.GONE)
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

                views.setViewVisibility(R.id.widget_empty_body, View.GONE)
                views.setViewVisibility(R.id.widget_list, View.VISIBLE)

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                    rows.size <= MAX_INLINE_COLLECTION_ROWS
                ) {
                    // Bundle rows synchronously inside RemoteViews on API 31+ to avoid
                    // RemoteViewsService IPC round-trips and "Loading..." flashes.
                    val collectionBuilder = RemoteViews.RemoteCollectionItems.Builder()
                        .setHasStableIds(true)
                        .setViewTypeCount(1)
                    for (row in rows) {
                        collectionBuilder.addItem(
                            row.stableId,
                            KilitNotWidgetHelper.buildRowRemoteViews(
                                context = context,
                                row = row,
                                foregroundColor = palette.foregroundColor,
                            ),
                        )
                    }
                    views.setRemoteAdapter(R.id.widget_list, collectionBuilder.build())
                } else {
                    val serviceIntent = Intent(context, KilitNotWidgetService::class.java).apply {
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                        data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                    }
                    @Suppress("DEPRECATION")
                    views.setRemoteAdapter(R.id.widget_list, serviceIntent)
                    needsRemoteAdapterNotify = true
                }

                val clickIntent = Intent(context, this::class.java).apply {
                    action = KilitNotWidgetHelper.ACTION_WIDGET_ITEM_CLICK
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                }
                val templateFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                } else {
                    PendingIntent.FLAG_UPDATE_CURRENT
                }
                val clickPendingIntent = PendingIntent.getBroadcast(
                    context,
                    widgetId,
                    clickIntent,
                    templateFlags,
                )
                views.setPendingIntentTemplate(R.id.widget_list, clickPendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
            if (needsRemoteAdapterNotify) {
                @Suppress("DEPRECATION")
                appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_list)
            }
        }
    }

    private fun refreshAllWidgets(context: Context, widgetData: SharedPreferences) {
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val homeIds = appWidgetManager.getAppWidgetIds(
            ComponentName(context, KilitNotWidgetProvider::class.java),
        )
        if (homeIds.isNotEmpty()) {
            KilitNotWidgetProvider().onUpdate(context, appWidgetManager, homeIds, widgetData)
        }
        val lockIds = appWidgetManager.getAppWidgetIds(
            ComponentName(context, KilitNotLockWidgetProvider::class.java),
        )
        if (lockIds.isNotEmpty()) {
            KilitNotLockWidgetProvider().onUpdate(context, appWidgetManager, lockIds, widgetData)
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
}
