extends Node2D
## 輕量命中火花；後續可直接替換成六幀正式 PNG 動畫。

func _ready() -> void:
    queue_redraw()
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.24)
    tween.tween_property(self, "modulate:a", 0.0, 0.24)
    tween.chain().tween_callback(queue_free)

func _draw() -> void:
    draw_circle(Vector2.ZERO, 13.0, Color(1.0, 0.78, 0.24, 0.9))
    draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 20, Color(1.0, 0.92, 0.58, 0.95), 3.0, true)
    for i in range(8):
        var angle := TAU * float(i) / 8.0
        var direction := Vector2(cos(angle), sin(angle))
        draw_line(direction * 17.0, direction * 31.0, Color(1.0, 0.72, 0.2, 0.95), 3.0, true)
