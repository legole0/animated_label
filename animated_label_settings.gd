@tool
@icon("res://addons/animated_label/LabelSettings.svg")
extends Resource
class_name AnimatedLabelSettings

@export var font: SpriteFrames
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var font_size: float
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var line_spacing: float
