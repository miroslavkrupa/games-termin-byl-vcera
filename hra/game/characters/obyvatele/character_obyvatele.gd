@tool
extends "res://game/kapitola2/postava.gd"
# Chování je ve společném skriptu kapitoly 2 (game/kapitola2/k2.gd, funkce postava)

const Data := preload('character_obyvatele_state.gd')

var state: Data = load("res://game/characters/obyvatele/character_obyvatele.tres")
