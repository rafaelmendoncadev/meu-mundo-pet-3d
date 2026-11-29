class_name PetStick
extends Control

signal moved(value: Vector2)

var axis := Vector2.ZERO
var finger := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	accessibility_name = "Controle de movimento"

func point_at(at: Vector2) -> void:
	axis = ((at - get_global_rect().get_center()) / 53.0).limit_length()
	moved.emit(axis)
	queue_redraw()

func clear() -> void:
	finger = -1
	axis = Vector2.ZERO
	moved.emit(axis)
	queue_redraw()

func _draw() -> void:
	var center := size * .5
	var dot := center + axis * 49.0
	draw_circle(center + Vector2(0, 3), 69, Color(.12, .13, .22, .16), true, -1, true)
	draw_circle(center, 67, Color(.24, .24, .36, .58), true, -1, true)
	draw_arc(center, 66, 0, TAU, 64, Color(1, .98, .91, .79), 2.0, true)
	draw_arc(center, 53, 0, TAU, 52, Color(1, .98, .91, .24), 1.0, true)
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_circle(center + dir * 56.0, 2.6, Color(1, .98, .91, .81), true, -1, true)
	draw_circle(dot + Vector2(0, 3), 30, Color(.13, .15, .27, .44), true, -1, true)
	draw_circle(dot, 29, Color("#fff3d8"), true, -1, true)
	draw_arc(dot, 24, 0, TAU, 36, Color("#e9d5bf"), 1.5, true)
