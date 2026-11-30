extends Node

enum Nivel { BAIXO, MEDIO, ALTO }

var energia_atual = 0
var energia_min = 0
var energia_max = 10
var ligado = null
var nivel = Nivel.BAIXO
