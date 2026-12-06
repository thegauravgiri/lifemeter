package np.com.gauravgiri.lifemeter

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Quote-of-the-day widget: today's line about time on the cobalt tile.
 * The app saves the day's quote when it opens; on other days the widget
 * picks a bundled line by date (see WidgetArt.quoteOfDay), so it changes
 * every day either way.
 */
class LifeQuoteWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val quote = WidgetArt.quoteOfDay(context, widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.quote_widget)
            views.setOnClickPendingIntent(
                R.id.quote_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )
            views.setTextViewText(R.id.quote_text, "“${quote.text}”")
            views.setTextViewText(R.id.quote_author, context.getString(R.string.quote_author, quote.author))
            // ZenQuotes' free tier asks for a visible credit.
            views.setViewVisibility(R.id.quote_credit, if (quote.zen) View.VISIBLE else View.GONE)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
