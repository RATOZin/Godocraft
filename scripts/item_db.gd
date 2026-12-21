class_name ItemDB
extends RefCounted

# Catalog of every block and item in the game, with their properties and recipes.
# Blocks are placeable (ids 1 to 8). Items are not placeable (ids 100 and up).

# ---- Blocks ----
const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const WOOD := 4
const LEAVES := 5
const PLANKS := 6
const COBBLE := 7
const CRAFTING_TABLE := 8

# ---- Items ----
const STICK := 100
const APPLE := 101
const WOODEN_PICKAXE := 200
const WOODEN_AXE := 201
const WOODEN_SHOVEL := 202
const STONE_PICKAXE := 203
const STONE_AXE := 204
const STONE_SHOVEL := 205


static func is_block(id: int) -> bool:
	return id >= GRASS and id <= CRAFTING_TABLE


static func item_name(id: int) -> String:
	match id:
		GRASS: return "Grama"
		DIRT: return "Terra"
		STONE: return "Pedra"
		WOOD: return "Madeira"
		LEAVES: return "Folhas"
		PLANKS: return "Tábuas"
		COBBLE: return "Pedregulho"
		CRAFTING_TABLE: return "Mesa de Trabalho"
		STICK: return "Graveto"
		APPLE: return "Maçã"
		WOODEN_PICKAXE: return "Picareta de Madeira"
		WOODEN_AXE: return "Machado de Madeira"
		WOODEN_SHOVEL: return "Pá de Madeira"
		STONE_PICKAXE: return "Picareta de Pedra"
		STONE_AXE: return "Machado de Pedra"
		STONE_SHOVEL: return "Pá de Pedra"
		_: return "Vazio"


static func color(id: int) -> Color:
	match id:
		GRASS: return Color(0.35, 0.7, 0.25)
		DIRT: return Color(0.45, 0.3, 0.15)
		STONE: return Color(0.5, 0.5, 0.5)
		WOOD: return Color(0.42, 0.27, 0.14)
		LEAVES: return Color(0.2, 0.5, 0.16)
		PLANKS: return Color(0.7, 0.55, 0.3)
		COBBLE: return Color(0.4, 0.4, 0.42)
		CRAFTING_TABLE: return Color(0.55, 0.38, 0.2)
		STICK: return Color(0.6, 0.45, 0.25)
		APPLE: return Color(0.85, 0.15, 0.15)
		_: return Color(0.7, 0.7, 0.7)


# Tools do not stack, so each one keeps its own durability.
static func max_stack(id: int) -> int:
	return 1 if tool_kind(id) != "" else 64


static func tool_kind(id: int) -> String:
	match id:
		WOODEN_PICKAXE, STONE_PICKAXE: return "pickaxe"
		WOODEN_AXE, STONE_AXE: return "axe"
		WOODEN_SHOVEL, STONE_SHOVEL: return "shovel"
		_: return ""


# How much faster a tool mines the blocks it is meant for.
static func tool_speed(id: int) -> float:
	match id:
		WOODEN_PICKAXE, WOODEN_AXE, WOODEN_SHOVEL: return 2.0
		STONE_PICKAXE, STONE_AXE, STONE_SHOVEL: return 4.0
		_: return 1.0


static func durability_max(id: int) -> int:
	match id:
		WOODEN_PICKAXE, WOODEN_AXE, WOODEN_SHOVEL: return 60
		STONE_PICKAXE, STONE_AXE, STONE_SHOVEL: return 132
		_: return 0


static func food_value(id: int) -> int:
	match id:
		APPLE: return 4
		_: return 0


# Seconds of work, before tool speed. Higher means slower to break.
static func hardness(block: int) -> float:
	match block:
		GRASS: return 0.6
		DIRT: return 0.5
		STONE: return 1.5
		COBBLE: return 1.5
		WOOD: return 2.0
		PLANKS: return 2.0
		CRAFTING_TABLE: return 2.5
		LEAVES: return 0.2
		_: return 1.0


# Which tool kind mines a block faster.
static func best_tool_for(block: int) -> String:
	match block:
		STONE, COBBLE: return "pickaxe"
		WOOD, PLANKS, CRAFTING_TABLE: return "axe"
		GRASS, DIRT: return "shovel"
		_: return ""


# Stone needs a pickaxe to drop anything. Other blocks drop without a tool.
static func needs_tool_for_drop(block: int) -> bool:
	return block == STONE or block == COBBLE


# Returns [item_id, count] for what a broken block gives, or [] for nothing.
static func drops_for(block: int) -> Array:
	match block:
		GRASS: return [DIRT, 1]
		DIRT: return [DIRT, 1]
		STONE: return [COBBLE, 1]
		COBBLE: return [COBBLE, 1]
		WOOD: return [WOOD, 1]
		PLANKS: return [PLANKS, 1]
		CRAFTING_TABLE: return [CRAFTING_TABLE, 1]
		_: return []


# Recipes. "table": true means it needs the crafting table open.
static func recipes() -> Array:
	return [
		{"result": PLANKS, "count": 4, "ingredients": {WOOD: 1}, "table": false},
		{"result": STICK, "count": 4, "ingredients": {PLANKS: 2}, "table": false},
		{"result": CRAFTING_TABLE, "count": 1, "ingredients": {PLANKS: 4}, "table": false},
		{"result": WOODEN_PICKAXE, "count": 1, "ingredients": {PLANKS: 3, STICK: 2}, "table": true},
		{"result": WOODEN_AXE, "count": 1, "ingredients": {PLANKS: 3, STICK: 2}, "table": true},
		{"result": WOODEN_SHOVEL, "count": 1, "ingredients": {PLANKS: 1, STICK: 2}, "table": true},
		{"result": STONE_PICKAXE, "count": 1, "ingredients": {COBBLE: 3, STICK: 2}, "table": true},
		{"result": STONE_AXE, "count": 1, "ingredients": {COBBLE: 3, STICK: 2}, "table": true},
		{"result": STONE_SHOVEL, "count": 1, "ingredients": {COBBLE: 1, STICK: 2}, "table": true},
	]
