class_name PetCatalog
extends RefCounted

const SPECIES := {
	"dog": {"label": "Cachorro", "name": "Pingo", "personality": "Brincalhão", "description": "Pingo adora bolinhas e abana o rabo ao ver um amigo.", "color": "#db8a53", "accent": "#ffd38a", "back": "#fff0d5"},
	"cat": {"label": "Gato", "name": "Nina", "personality": "Curiosa", "description": "Nina adora investigar cantinhos e ronrona quando ganha carinho.", "color": "#8880bb", "accent": "#cbb5f5", "back": "#eee4ff"},
	"rabbit": {"label": "Coelho", "name": "Nuvem", "personality": "Carinhoso", "description": "Nuvem dá pulinhos quando fica feliz e adora provar cenouras.", "color": "#e9cfbe", "accent": "#ffaac3", "back": "#ffe7ee"},
}
const NEEDS := {
	"food": ["Fome", "food", "#e68068"],
	"clean": ["Higiene", "bath", "#5eaed1"],
	"happy": ["Felicidade", "heart", "#da72a1"],
}
const ACTIONS := {
	"feed": ["Alimentar", "food", {"food": 26}, "adorou o lanche!"],
	"bathe": ["Dar banho", "bath", {"clean": 32}, "ficou cheirosinho!"],
	"pet": ["Fazer carinho", "heart", {"happy": 22}, "ficou todo contente!"],
	"play": ["Brincar", "ball", {"happy": 30}, "adorou brincar com você!"],
}
const STAGES := ["Recém-nascido", "Bebê", "Filhote", "Jovem", "Adulto", "Melhor amigo"]
const MILESTONES := [0, 6, 16, 30, 48, 72]

static func stage(friendship: int) -> int:
	for index in range(MILESTONES.size() - 1, 0, -1):
		if friendship >= MILESTONES[index]:
			return index
	return 0
