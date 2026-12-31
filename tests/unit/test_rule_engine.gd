extends RefCounted

const Fixtures = preload("res://tests/helpers/test_fixtures.gd")


func run(t: RefCounted) -> void:
	t.begin_suite("RuleEngine")

	t.test("walking into a wall does not change state or counters", func() -> void:
		var state := Fixtures.state_from(Fixtures.base_level())
		var before := state.state_signature()
		var outcome := RuleEngine.attempt_move(state, Vector2i.UP)
		t.equal(outcome.kind, MoveOutcome.Kind.BLOCKED, "blocked kind")
		t.equal(outcome.reason, &"wall", "wall reason")
		t.equal(state.state_signature(), before, "state unchanged")
		t.equal(state.steps, 0, "steps unchanged")
		t.equal(state.pushes, 0, "pushes unchanged")
	)

	t.test("void and grid boundary block movement", func() -> void:
		var parsed := LevelDefinition.parse({
			"schema_version": 1,
			"id": "void_fixture",
			"title": {"zh_CN": "边界", "en": "Edges"},
			"width": 7,
			"height": 4,
			"rows": [" @__$.#", "#######", "#______", "#######"]
		})
		# The surrounding rows keep this fixture structurally valid. Player at 1,0 cannot move up/out.
		t.check(parsed.ok, "void fixture parses")
		var state := BoardState.new(parsed.level)
		var up := RuleEngine.attempt_move(state, Vector2i.UP)
		t.equal(up.kind, MoveOutcome.Kind.BLOCKED, "boundary blocked")
		state.player = Vector2i(1, 1)
		var left := RuleEngine.attempt_move(state, Vector2i.LEFT)
		t.equal(left.kind, MoveOutcome.Kind.BLOCKED, "wall or void blocked")
		t.equal(left.reason, &"wall", "wall reason")
	)

	t.test("successful walk increments only steps", func() -> void:
		var state := Fixtures.state_from(Fixtures.base_level())
		var outcome := RuleEngine.attempt_move(state, Vector2i.RIGHT)
		t.equal(outcome.kind, MoveOutcome.Kind.WALK, "walk kind")
		t.equal(state.player, Vector2i(2, 1), "player moved one cell")
		t.equal(state.steps, 1, "one step")
		t.equal(state.pushes, 0, "no push")
	)

	t.test("single box can be pushed onto a goal and wins", func() -> void:
		var state := Fixtures.state_from(Fixtures.base_level())
		RuleEngine.attempt_move(state, Vector2i.RIGHT)
		RuleEngine.attempt_move(state, Vector2i.RIGHT)
		var outcome := RuleEngine.attempt_move(state, Vector2i.RIGHT)
		t.equal(outcome.kind, MoveOutcome.Kind.PUSH, "push kind")
		t.equal(outcome.box_index, 0, "box identity")
		t.equal(outcome.box_from, Vector2i(4, 1), "box origin")
		t.equal(outcome.box_to, Vector2i(5, 1), "box destination")
		t.check(outcome.arrived_on_goal, "arrival flag")
		t.check(outcome.won, "win flag")
		t.equal(state.player, Vector2i(4, 1), "player enters old box cell")
		t.equal(state.boxes[0], Vector2i(5, 1), "box moved")
		t.equal(state.steps, 3, "all moves count")
		t.equal(state.pushes, 1, "one push")
		t.equal(state.status, BoardState.Status.WON, "won status")
		t.equal(state.boxes_on_goals(), 1, "goal occupied")
	)

	t.test("box cannot be pushed into a wall", func() -> void:
		var state := Fixtures.state_from(Fixtures.box_against_wall_level())
		var before := state.state_signature()
		var outcome := RuleEngine.attempt_move(state, Vector2i.RIGHT)
		t.equal(outcome.kind, MoveOutcome.Kind.BLOCKED, "blocked kind")
		t.equal(outcome.reason, &"box_wall", "box wall reason")
		t.equal(state.state_signature(), before, "state untouched")
	)

	t.test("two adjacent boxes cannot be pushed together", func() -> void:
		var state := Fixtures.state_from(Fixtures.double_box_level())
		var before := state.state_signature()
		var outcome := RuleEngine.attempt_move(state, Vector2i.RIGHT)
		t.equal(outcome.kind, MoveOutcome.Kind.BLOCKED, "blocked kind")
		t.equal(outcome.reason, &"box_blocked_by_box", "double box reason")
		t.equal(state.state_signature(), before, "neither box moved")
		t.equal(state.steps, 0, "blocked push adds no step")
		t.equal(state.pushes, 0, "blocked push adds no push")
	)

	t.test("non-cardinal direction is rejected without mutation", func() -> void:
		var state := Fixtures.state_from(Fixtures.base_level())
		var before := state.state_signature()
		var outcome := RuleEngine.attempt_move(state, Vector2i(1, 1))
		t.equal(outcome.kind, MoveOutcome.Kind.BLOCKED, "diagonal blocked")
		t.equal(outcome.reason, &"invalid_direction", "invalid reason")
		t.equal(state.state_signature(), before, "state unchanged")
	)
