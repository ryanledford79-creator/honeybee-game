extends Control

var honey: float = 0.0
var bees: int = 1
var honey_per_bee: float = 1.0
var bee_base_cost: float = 10.0
var bee_cost_growth: float = 1.15
var tap_yield: float = 1.0

const SAVE_PATH := "user://savegame.json"

@onready var honey_label: Label = $VBox/HoneyLabel
@onready var bees_label: Label = $VBox/BeesLabel
@onready var collect_button: Button = $VBox/CollectButton
@onready var buy_button: Button = $VBox/BuyBeeButton

func _ready() -> void:
	load_game()
	collect_button.pressed.connect(_on_collect_pressed)
	buy_button.pressed.connect(_on_buy_bee_pressed)
	_update_labels()

func _process(delta: float) -> void:
	honey += bees * honey_per_bee * delta
	_update_labels()

func _on_collect_pressed() -> void:
	honey += tap_yield
	_update_labels()

func _on_buy_bee_pressed() -> void:
	var cost := current_bee_cost()
	if honey >= cost:
		honey -= cost
		bees += 1
		_update_labels()
		save_game()

func current_bee_cost() -> float:
	return bee_base_cost * pow(bee_cost_growth, bees - 1)

func _update_labels() -> void:
	honey_label.text = "Honey: %d" % int(honey)
	bees_label.text = "Bees: %d (+%.1f/sec)" % [bees, bees * honey_per_bee]
	buy_button.text = "Buy Bee (Cost: %d)" % int(current_bee_cost())
	buy_button.disabled = honey < current_bee_cost()

func save_game() -> void:
	var data := {"honey": honey, "bees": bees}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		honey = parsed.get("honey", honey)
		bees = parsed.get("bees", bees)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()
