@tool
extends "res://game/kapitola2/predmet.gd"
# Chování je ve společném skriptu kapitoly 2 (game/kapitola2/k2.gd, funkce predmet)

const Data := preload('inventory_item_buchta_state.gd')

var state: Data = load("res://game/inventory_items/buchta/inventory_item_buchta.tres")
