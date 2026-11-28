@tool
extends EditorPlugin

func _enter_tree() -> void:
    add_autoload_singleton("BattleDamage", "res://addons/ddt_battle_reference/damage_resolver.gd")

func _exit_tree() -> void:
    remove_autoload_singleton("BattleDamage")
