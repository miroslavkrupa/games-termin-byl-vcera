@tool
extends "res://game/kapitola2/postava.gd"
# Chování je ve společném skriptu kapitoly 2 (game/kapitola2/k2.gd, funkce postava)

const Data := preload('character_pepa_state.gd')

var state: Data = load("res://game/characters/pepa/character_pepa.tres")
