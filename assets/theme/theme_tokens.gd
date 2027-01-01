class_name ThemeTokens
extends RefCounted

# The single source of truth for the Gaslamp Ledger palette and rhythm.
const NIGHT_DEEP := Color("#120D1A")
const NIGHT_PLUM := Color("#1E152B")
const NIGHT_VELVET := Color("#2E2042")
const GOLD := Color("#C9A24B")
const GOLD_LIGHT := Color("#E9CE8B")
const GOLD_OLD := Color("#8A6A2F")
const PAPER := Color("#EDE3CC")
const PAPER_AGED := Color("#D9C8A6")
const PAPER_EDGE := Color("#A98F66")
const PAPER_INK := Color("#2B2118")
const BRASS := Color("#B08A45")
const BRASS_DARK := Color("#6F5326")
const STEEL := Color("#39404A")
const STEEL_DARK := Color("#262B32")
const STEEL_LIGHT := Color("#6A737F")
const SILVER := Color("#AEB8C4")
const SILVER_LIGHT := Color("#F1F5F9")
const SILVER_DARK := Color("#7C8794")
const GASLIGHT := Color("#F3B45F")
const GASLIGHT_LIGHT := Color("#FFD79B")
const WAX_RED := Color("#8E2A2A")
const WAX_RED_LIGHT := Color("#B84343")
const RAIN_BLUE := Color("#6E8291")

const DESIGN_WIDTH := 1280
const DESIGN_HEIGHT := 720
const CELL_SIZE := 64
const SPACE_1 := 4
const SPACE_2 := 8
const SPACE_3 := 16
const SPACE_4 := 24
const SPACE_5 := 32
const PANEL_PADDING := 24
const PANEL_PADDING_WIDE := 32
const COMPACT_PADDING := 12
const BUTTON_PAD_X := 40
const BUTTON_PAD_Y := 14
const MIN_BODY_FONT_SIZE := 14
const MIN_SECONDARY_FONT_SIZE := 12
const WALK_DURATION := 0.09
const PUSH_DURATION := 0.11
const UNDO_DURATION := 0.08
const SILVER_CADENCE := 2.2
const RAIN_ALPHA := 0.22

const DISPLAY_FONT_EN_PATH := "res://assets/fonts/GrenzeGotisch-Variable.ttf"
const DISPLAY_FONT_ZH_PATH := "res://assets/fonts/ZCOOLXiaoWei-Regular.ttf"
const HEADING_FONT_EN_PATH := "res://assets/fonts/IMFellEnglishSC-Regular.ttf"
const BODY_FONT_EN_PATH := "res://assets/fonts/IMFellEnglish-Regular.ttf"
const CJK_FONT_PATH := "res://assets/fonts/NotoSerifSC-Variable.ttf"

const UI_PARCHMENT_PANEL := "res://assets/art/ui/parchment_page.svg"
const UI_BRASS_NORMAL := "res://assets/art/ui/brass_button_normal.svg"
const UI_BRASS_HOVER := "res://assets/art/ui/brass_button_hover.svg"
const UI_BRASS_PRESSED := "res://assets/art/ui/brass_button_pressed.svg"
const UI_BRASS_DISABLED := "res://assets/art/ui/brass_button_disabled.svg"
const UI_POCKET_WATCH := "res://assets/art/ui/pocket_watch.svg"
const UI_GEAR := "res://assets/art/ui/gear.svg"
const UI_SILVER_MIRROR := "res://assets/art/ui/silver_mirror_icon.svg"
const UI_MAGNIFIER := "res://assets/art/ui/magnifying_glass.svg"
const UI_WAX_SEAL := "res://assets/art/ui/wax_seal.svg"

const BOARD_FLOOR := "res://assets/art/board/floor_cobble.svg"
const BOARD_WALL := "res://assets/art/board/wall_brick.svg"
const BOARD_GOAL := "res://assets/art/board/goal_silver.svg"
const BOARD_CRATE := "res://assets/art/board/crate_brass.svg"
const BOARD_CRATE_SETTLED := "res://assets/art/board/crate_settled.svg"
const BOARD_PLAYER := "res://assets/art/board/player_lantern.svg"

const SHADER_PARCHMENT := "res://assets/shaders/parchment_grain.gdshader"
const SHADER_SILVER := "res://assets/shaders/liquid_silver.gdshader"
const SHADER_GASLAMP := "res://assets/shaders/gaslamp_glow.gdshader"
const SHADER_RAIN := "res://assets/shaders/rain_veil.gdshader"
