# KnowledgeEntry.gd
# Resource representing a single entry in the knowledge encyclopedia.
# DISCLAIMER: Content stored in KnowledgeEntry resources is for educational
# purposes only and is NOT a substitute for professional medical advice.
class_name KnowledgeEntry
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var category: String = ""  # "herb", "nutrition", or "wellbeing"
@export var description: String = ""
@export var uses: Array = []
@export var safety_notes: String = ""
@export var contraindications: Array = []
@export var educational_note: String = ""
