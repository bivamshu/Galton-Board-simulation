extends SceneTree
## Drops all the balls and checks the shape they make.
## godot --headless --fixed-fps 60 --path . -s tests/distribution.gd

var board: Node2D
var ticks := 0


func _initialize() -> void:
	board = load("res://main.tscn").instantiate()
	root.add_child(board)
	board.rate = 32.0


func _physics_process(_delta: float) -> bool:
	ticks += 1
	if board.landed < board.TOTAL and ticks < 60 * 90:
		return false
	var spread: float = sqrt(board.ROWS) / 2.0
	print(board.counts, "  landed %d  mean %.2f  spread %.2f (expected %.2f)" % [board.landed, board.mean(), board.deviation(), spread])
	var ok: bool = board.landed == board.TOTAL and absf(board.mean() - board.ROWS / 2.0) < 0.25 and absf(board.deviation() - spread) < 0.2
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
	return true
