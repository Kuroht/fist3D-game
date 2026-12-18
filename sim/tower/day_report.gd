# The result of ending a day: what was earned, and any news.
class_name DayReport
extends RefCounted

var forecast: Forecast
var news: Array[TowerNews] = []
