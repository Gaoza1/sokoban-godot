extends Node

# Small typed gateway to the Localization autoload so presentation scripts can
# be parsed in standalone tests without relying on a global identifier lookup.
var locale: Node:
	get:
		return get_node("/root/Loc")
