extends Node3D

const Utilities = preload("res://scripts/utility_services.gd")
const Economy = preload("res://scripts/economy_config.gd")
const Commercial = preload("res://scripts/commercial_config.gd")
const FiscalSystem = preload("res://scripts/fiscal_system.gd")
const UrbanContent = preload("res://scripts/urban_content.gd")
const Construction = preload("res://scripts/construction_config.gd")
const Population = preload("res://scripts/population_config.gd")
const PerformanceConfig = preload("res://scripts/performance_config.gd")
const CoastalContent = preload("res://scripts/coastal_content.gd")
const BuildingInfo = preload("res://scripts/building_info.gd")
const TransportContent = preload("res://scripts/transport_content.gd")
const TransportSystem = preload("res://scripts/transport_system.gd")
const TransportGraphics = preload("res://scripts/transport_graphics.gd")
const ExchangeContent = preload("res://scripts/exchange_content.gd")
const ExchangeSystem = preload("res://scripts/exchange_system.gd")
const SaveManager = preload("res://scripts/save_manager.gd")
const TUTORIAL_STEPS := [
	{"title": "Bienvenue dans ta ville", "text": "Ce didacticiel t'accompagne pour découvrir l'interface et construire ta première maison."},
	{"title": "Barre supérieure", "text": "Habitants, solde en W, bonheur et niveau sont affichés en haut de l'écran."},
	{"title": "Menus et notifications", "text": "Ouvre le menu de construction avec le livre. Les alertes apparaissent à droite."},
	{"title": "Caméra", "text": "Sur ordinateur : clic et molette. Sur mobile : un doigt pour déplacer, deux doigts pour zoomer et incliner."},
	{"title": "Construction guidée - 1/3", "text": "Ouvre le menu de construction, puis appuie sur SUIVANT."},
	{"title": "Construction guidée - 2/3", "text": "Choisis une maison dans le catalogue et consulte sa fiche."},
	{"title": "Construction guidée - 3/3", "text": "Place la maison sur la grille, déplace l'aperçu si besoin, puis valide avec les quatre flèches."},
	{"title": "Services publics et finances", "text": "La mairie regroupe les services, la population et les finances. Les factures quotidiennes arrivent à 16 h."},
	{"title": "À toi de jouer", "text": "Tu connais les bases. Construis, observe les jauges et développe ta ville."}
]
const PAN_SPEED := 80.0
const TAP_MAX_MOVE := 12.0
const TOUCH_MOUSE_GUARD_MS := 250
const TOUCH_GESTURE_MIN_TOTAL := 4.0
const TOUCH_GESTURE_AXIS_RATIO := 1.2
const TOUCH_STROKE_DEADZONE_PX := 8.0
const TOUCH_STROKE_MIN_MOVE := 0.25
const TOUCH_STROKE_LOCK_MIN := 0.45
const TOUCH_STROKE_TURN_THRESHOLD := 1.0
const ROAD_STROKE_ZOOM_REFERENCE := 184.0
const ROAD_STROKE_MOUSE_DEADZONE_PX := 4.0
const ROAD_STROKE_MIN_ZOOM_SCALE := 0.35
const ROAD_STROKE_MAX_ZOOM_SCALE := 4.0
const BUILD_CELL := 2.0
const MAP_CELLS := 500
const MAP_SAVE_VERSION := 2
const COMMERCIAL_ACCOUNTS_VERSION := 2
const MAX_LEVEL := 100
const SAVE_PATH := "user://sauvegarde.json"
const POP_TAX_PER_HABITANT := Economy.POP_TAX_PER_HABITANT
const HOUSE_BASE_POPULATION := Population.BASE_HOUSING_CAPACITY
const HOUSE_POPULATION_PER_LEVEL := Population.HOUSING_CAPACITY_PER_LEVEL
const MAX_BUILDING_LEVEL := Population.MAX_HOUSING_LEVEL
const MAX_CARS := 6
const MAX_PEDESTRIANS := 10
const PEDESTRIANS_PER_RESIDENT := 10.0
const MAX_VISIBLE_NOTIFICATIONS := 4
const MIN_CAM_DIST := 24.0
const MAX_CAM_DIST := 600.0
const MAX_SHOPS_PER_CATEGORY := 5
const SHOP_TYPES := ["epicerie", "boucherie", "poissonnerie", "fleuriste", "primeur", "cafe", "restaurant"]
const CAT_NAMES := {"service": "Services", "services_publics": "Services publics", "utilities": "Services publics", "habitation": "Habitations", "commodites": "Commodités", "proximite": "Proximité", "commercial": "Commercial", "entreprise": "Entreprise", "usine": "Usine", "gouvernement": "Gouvernement", "voirie": "Voirie", "residences": "Résidences", "amenagement": "Aménagement urbain", "cote": "Aménagement côtier"}
const HOUSING_CATS := {
	"petite_maison": {"name": "Petite maison", "cost": 50, "time": 300.0, "income": 10, "capacity": 2, "unlock": 1, "xp": 15, "coin_h": 2.2},
	"grande_maison": {"name": "Grande maison", "cost": 120, "time": 600.0, "income": 25, "capacity": 5, "unlock": 3, "xp": 25, "coin_h": 2.8},
	"appart_banlieue": {"name": "Appartement de banlieue", "cost": 250, "time": 900.0, "income": 50, "capacity": 12, "unlock": 6, "xp": 35, "coin_h": 3.2},
	"grand_appart": {"name": "Grand appartement", "cost": 500, "time": 1200.0, "income": 100, "capacity": 25, "unlock": 10, "xp": 45, "coin_h": 4.2},
	"gratte_ciel": {"name": "Gratte-ciel", "cost": 1000, "time": 1800.0, "income": 200, "capacity": 60, "unlock": 15, "xp": 60, "coin_h": 6.0}
}
const ARCHITECTURE_HOUSES := {
	"maison_familiale": {"name": "Maison familiale", "base": "petite_maison", "unlock": 1, "architecture": "familiale"},
	"maison_contemporaine": {"name": "Maison contemporaine", "base": "grande_maison", "unlock": 3, "architecture": "contemporaine"},
	"maison_campagne": {"name": "Maison de campagne", "base": "grande_maison", "unlock": 2, "architecture": "campagne"},
	"maison_bourgeoise": {"name": "Maison bourgeoise", "base": "grand_appart", "unlock": 6, "architecture": "bourgeoise"},
	"maison_mediterraneenne": {"name": "Maison méditerranéenne", "base": "grande_maison", "unlock": 4, "architecture": "mediterraneenne"}
}
const PUBLIC_SERVICE_GROUPS := {
	"electricity": "Électricité",
	"water": "Eau",
	"gas": "Gaz",
	"pompiers": "Pompiers",
	"police": "Police",
	"sante": "Santé",
	"education": "Éducation"
}
const PUBLIC_SERVICE_DEFS := {
	"caserne_pompiers": {"name": "Caserne de pompiers", "group": "pompiers", "size": 5, "cost": 250, "xp": 25, "unlock": 3},
	"centre_secours_principal": {"name": "Centre de secours principal", "group": "pompiers", "size": 7, "cost": 500, "xp": 40, "unlock": 8},
	"commissariat_police": {"name": "Commissariat de police", "group": "police", "size": 5, "cost": 250, "xp": 25, "unlock": 4},
	"hotel_de_police": {"name": "Hôtel de police", "group": "police", "size": 7, "cost": 500, "xp": 40, "unlock": 9},
	"clinique": {"name": "Clinique", "group": "sante", "size": 5, "cost": 200, "xp": 25, "unlock": 5},
	"hopital_central": {"name": "Hôpital", "group": "sante", "size": 7, "cost": 500, "xp": 40, "unlock": 10},
	"ecole_primaire": {"name": "École primaire", "group": "education", "size": 5, "cost": 150, "xp": 20, "unlock": 3},
	"college_public": {"name": "Collège", "group": "education", "size": 7, "cost": 300, "xp": 35, "unlock": 7},
	"lycee_moderne": {"name": "Lycée", "group": "education", "size": 7, "cost": 450, "xp": 45, "unlock": 10}
}
const HOUSING_LEVEL_NAMES := [
	"Bungalow", "Maison", "Maison", "Appartement", "Appartement",
	"Immeuble", "Immeuble", "Gratte-ciel", "Gratte-ciel", "Ville"
]
const STYLES := {
	"classique": {"name": "classique", "cost_mult": 1.0, "income_mult": 1.0},
	"moderne": {"name": "moderne", "cost_mult": 1.3, "income_mult": 1.2},
	"luxe": {"name": "luxe", "cost_mult": 1.8, "income_mult": 1.5}
}
const COMMODITE_GROUPS := {
	"arbre": {"label": "Arbre", "size": 1, "cost": 10, "xp": 2, "keys": ["chene", "pin", "palmier", "bouleau", "sapin", "cerisier", "olivier", "bambou", "magnolia", "if"], "names": ["Chêne", "Pin", "Palmier", "Bouleau", "Sapin", "Cerisier", "Olivier", "Bambou", "Magnolia", "If"]},
	"rocher": {"label": "Roche", "size": 1, "cost": 10, "xp": 2, "keys": ["granit", "basalte", "calcaire", "schiste", "porphyre"], "names": ["Granit", "Basalte", "Calcaire", "Schiste", "Porphyre"]},
	"fontaine": {"label": "Fontaine", "size": 1, "cost": 10, "xp": 2, "keys": ["ronde", "carre", "cascade", "luxe", "moderne"], "names": ["Ronde", "Carrée", "Cascade", "Luxe", "Moderne"]},
	"parc": {"label": "Parc", "size": 2, "cost": 50, "xp": 5, "keys": ["fleuri", "zen", "japonais", "aventure", "aquatique", "romantique", "sportif", "ecologique", "medieval", "futuriste"], "names": ["Fleuri", "Zen", "Japonais", "Aventure", "Aquatique", "Romantique", "Sportif", "Écologique", "Médiéval", "Futuriste"]}
}
var CATEGORIES := {
	"voirie": ["route", "chemin", "trottoir", "trottoir_2", "pave"],
	"service": ["parc"],
	"services_publics": ["ecole", "college", "universite", "commissariat", "pompiers", "hopital", "eau", "electricite", "assainissement"],
	"utilities": [],
	"proximite": ["epicerie", "boucherie", "poissonnerie", "fleuriste", "primeur", "cafe", "restaurant"],
	"commercial": ["centre_commercial"],
	"entreprise": ["bureau", "btp", "tech"],
	"usine": ["usine"],
	"gouvernement": ["mairie"]
}
var DEFS := {
	"route": {"name": "Route", "cat": "voirie", "cost": 0, "xp": 5, "unlock": 1, "time": 0.0, "income": 0, "random": false},
	"riviere": {"name": "Créer une rivière", "cat": "voirie", "cost": 0, "xp": 2, "unlock": 1, "time": 0.0, "income": 0, "random": false, "size": 2, "size_x": 2, "size_z": 2, "river_tool": true},
	"chemin": {"name": "Chemin", "cat": "voirie", "cost": 0, "xp": 3, "unlock": 1, "time": 0.0, "income": 0, "random": false},
	"trottoir": {"name": "Trottoir", "cat": "voirie", "cost": 0, "xp": 2, "unlock": 1, "time": 0.0, "income": 0, "random": false, "size": 1},
	"trottoir_2": {"name": "Trottoir pavé fin", "cat": "voirie", "cost": 0, "xp": 2, "unlock": 1, "time": 0.0, "income": 0, "random": false, "size": 1},
	"pave": {"name": "Voirie pavée", "cat": "voirie", "cost": 0, "xp": 2, "unlock": 1, "time": 0.0, "income": 0, "random": false, "size": 2},
	"parc": {"name": "Parc", "cat": "service", "cost": 30, "xp": 10, "unlock": 2, "time": 0.0, "income": 0, "random": false},
	"ecole": {"name": "École", "cat": "services_publics", "cost": 120, "xp": 25, "unlock": 5, "time": 0.0, "income": 0, "random": false},
	"hopital": {"name": "Hôpital", "cat": "services_publics", "cost": 200, "xp": 30, "unlock": 10, "time": 0.0, "income": 0, "random": false},
	"college": {"name": "Collège/Lycée", "cat": "services_publics", "cost": 200, "xp": 35, "unlock": 8, "time": 0.0, "income": 0, "random": false},
	"universite": {"name": "Université", "cat": "services_publics", "cost": 400, "xp": 50, "unlock": 12, "time": 0.0, "income": 0, "random": false},
	"commissariat": {"name": "Commissariat", "cat": "services_publics", "cost": 250, "xp": 30, "unlock": 6, "time": 0.0, "income": 0, "random": false},
	"pompiers": {"name": "Caserne de pompiers", "cat": "services_publics", "cost": 300, "xp": 35, "unlock": 9, "time": 0.0, "income": 0, "random": false},
	"eau": {"name": "Station d'eau", "cat": "services_publics", "cost": 200, "xp": 30, "unlock": 4, "time": 0.0, "income": 0, "random": false},
	"electricite": {"name": "Centrale électrique", "cat": "services_publics", "cost": 250, "xp": 35, "unlock": 7, "time": 0.0, "income": 0, "random": false},
	"assainissement": {"name": "Station d'assainissement", "cat": "services_publics", "cost": 180, "xp": 28, "unlock": 5, "time": 0.0, "income": 0, "random": false},
	"commerce": {"name": "Commerce", "cat": "proximite", "cost": 80, "xp": 20, "unlock": 1, "time": 120.0, "income": 16, "random": false},
	"epicerie": {"name": "Épicerie", "cat": "proximite", "cost": 60, "xp": 12, "unlock": 1, "time": 100.0, "income": 12, "random": false},
	"fleuriste": {"name": "Fleuriste", "cat": "proximite", "cost": 80, "xp": 14, "unlock": 1, "time": 120.0, "income": 15, "random": false},
	"primeur": {"name": "Primeur", "cat": "proximite", "cost": 85, "xp": 15, "unlock": 2, "time": 135.0, "income": 16, "random": false},
	"cafe": {"name": "Café", "cat": "proximite", "cost": 120, "xp": 20, "unlock": 3, "time": 180.0, "income": 22, "random": false},
	"boulangerie": {"name": "Boulangerie", "cat": "proximite", "cost": 70, "xp": 14, "unlock": 2, "time": 120.0, "income": 14, "random": false},
	"poissonnerie": {"name": "Poissonnerie", "cat": "proximite", "cost": 90, "xp": 16, "unlock": 2, "time": 150.0, "income": 18, "random": false},
	"boucherie": {"name": "Boucherie", "cat": "proximite", "cost": 100, "xp": 18, "unlock": 2, "time": 180.0, "income": 20, "random": false},
	"bar": {"name": "Bar", "cat": "proximite", "cost": 110, "xp": 20, "unlock": 3, "time": 180.0, "income": 22, "random": false},
	"restaurant": {"name": "Restaurant", "cat": "proximite", "cost": 150, "xp": 24, "unlock": 4, "time": 270.0, "income": 30, "random": false},
	"pharmacie": {"name": "Pharmacie", "cat": "proximite", "cost": 130, "xp": 22, "unlock": 6, "time": 240.0, "income": 26, "random": false},
	"centre_commercial": {"name": "Centre commercial", "cat": "commercial", "cost": 400, "xp": 40, "unlock": 8, "time": 720.0, "income": 120, "random": false, "big": true},
	"bureau": {"name": "Bureau", "cat": "entreprise", "cost": 200, "xp": 30, "unlock": 5, "time": 600.0, "income": 60, "random": true},
	"btp": {"name": "Entreprise BTP", "cat": "entreprise", "cost": 300, "xp": 36, "unlock": 12, "time": 900.0, "income": 90, "random": true},
	"tech": {"name": "Entreprise Tech", "cat": "entreprise", "cost": 450, "xp": 45, "unlock": 18, "time": 1200.0, "income": 135, "random": true},
	"usine": {"name": "Usine", "cat": "usine", "cost": 600, "xp": 50, "unlock": 15, "time": 5400.0, "income": 400, "random": false},
	"mairie": {"name": "Mairie", "cat": "gouvernement", "cost": 0, "xp": 30, "unlock": 1, "time": 1800.0, "income": 0, "random": false, "population_tax": true, "coin_h": 4.0}
}

var island
var city_graphics = preload("res://scripts/city_graphics.gd").new()
var utility_services = Utilities.new()
var save_manager = SaveManager.new()
var fiscal_system = FiscalSystem.new()
var transport_system = TransportSystem.new()
var exchange_system = ExchangeSystem.new()
var exchange_panel: PanelContainer
var exchange_body: VBoxContainer
var exchange_tab := "electricity"
var transport_panel: PanelContainer
var transport_body: VBoxContainer
var transport_tab := "overview"
var transport_selected_line := ""
var transport_selected_stop := ""
var transport_selected_bus := ""
var transport_refresh_timer := 0.0
var transport_routes_dirty := true
var transport_last_day := 1
var transport_parked_nodes: Dictionary = {}
var utilities_animation_enabled := true
var performance_profile := "balanced"
var performance_fps_mode := "auto"
var performance_effects_enabled := true
var application_active := true
var performance_light: DirectionalLight3D
var performance_environment: Environment
var performance_profile_option: OptionButton
var performance_fps_option: OptionButton
var pivot: Node3D
var camera: Camera3D
var habitants_value: Label
var argent_value: Label
var pending_value: Label
var bonheur_value: Label
var bonheur_panel: PanelContainer
var niveau_value: Label
var xp_value: Label
var clock_label: Label
var info_label: Label
var message_label: Label
var notification_label: Label
var selected_label: Label
var message_timer := 0.0
var clock_timer := 0.0
var visibility_timer := 0.0
var buildings_revision := 0
var visibility_cache_valid := false
var visibility_cache_camera_position := Vector3.ZERO
var visibility_cache_cam_dist := -1.0
var visibility_cache_profile := ""
var visibility_cache_buildings_revision := -1
var visibility_cache_building_count := -1
var visibility_rebuild_count := 0
var selected_timer := 0.0
var notification_shown_count := -1
var notification_shown_total := -1
var notification_shown_private_total := 0.0
var notification_hide_timer := 0.0
var building_grid: GridContainer
var menu_panel: PanelContainer
var category_band: PanelContainer
var category_buttons: Dictionary = {}
var book_button: Button
var rotation_button: Button
var cancel_road_button: Button
var icon_cache: Dictionary = {}
var indicator_icon_cache: Dictionary = {}
var rubik_regular: FontFile
var rubik_medium: FontFile
var rubik_semibold: FontFile
var rubik_bold: FontFile
var ui_theme: Theme
var top_bar: HBoxContainer
var inhabitants_panel: PanelContainer
var population_panel: PanelContainer
var population_gauges: VBoxContainer
var population_header: Label
var notification_stack: VBoxContainer
var notification_entries: Array = []
var last_objective_text := ""
var niveau_panel: PanelContainer
var xp_popup: PanelContainer
var xp_current_label: Label
var xp_needed_label: Label
var xp_hold_active := false
var hover_notified_cell := Vector2i(-1, -1)
var buildings: Dictionary = {}
var rivers: Dictionary = {}
var river_cells: Dictionary = {}
var occupied: Dictionary = {}
var cell_to_primary: Dictionary = {}
var rng := RandomNumberGenerator.new()
var last_save_error := ""
var last_load_error := ""

var mode := "explorer"
var build_rotation := 0
var build_rotation_manual := false
var ghost_node: Node3D = null
var ghost_cell := Vector2i(-1, -1)
var road_stroke_active := false
var road_stroke_path: Array = []
var road_stroke_path_indices: Dictionary = {}
var road_stroke_order: Array = []
var road_stroke_primary: Dictionary = {}
var road_stroke_footprints: Dictionary = {}
var road_stroke_ghosts: Dictionary = {}
var road_stroke_invalid_cells: Dictionary = {}
var road_stroke_last_point := Vector3.ZERO
var road_stroke_has_last_point := false
var road_stroke_touch := false
var road_stroke_last_screen := Vector2.ZERO
var road_stroke_start_point := Vector3.ZERO
var road_stroke_lock_axis := "none"
var road_stroke_lock_point := Vector3.ZERO
var road_ghost_materials: Dictionary = {}
var current_category := "service"
var current_public_subcategory := ""
var current_public_main_subcategory := ""
var current_utility_subcategory := ""
var current_residence_subcategory := ""
var current_urban_subcategory := ""
var current_coastal_subcategory := ""
var argent: int = Economy.STARTING_BALANCE
var private_argent: float = 0.0
var population := 0
var bonheur := 100
var last_population_game_minute := -1.0
var population_change_progress := 0.0
var population_arrivals_recent := 0
var current_utility_report: Dictionary = {}
var protected_population_floor := 0
var population_departure_active := false
var loaded_save_timestamp := -1.0
var level := 1
var xp := 0
var schools := 0
var enterprises := 0
var growth_timer := 0.0
var objective_timer := 0.0
var autosave_timer := 0.0
var total_collected := 0
var objectives: Array = []
var obj_label: Label
var info_panel: PanelContainer
var info_header: PanelContainer
var build_info_panel: PanelContainer
var build_info_title: Label
var build_info_details: Label
var build_info_icon: TextureRect
var build_info_action_button: Button
var build_info_return_button: Button
var build_info_kind := ""
var build_info_placed_mode := false
var build_info_placed_cell := Vector2i(-1, -1)
var build_info_bus_id := ""
var settings_panel: PanelContainer
var mail_button: Button
var mail_badge: Label
var mail_panel: PanelContainer
var mail_list: VBoxContainer
var mail_detail: RichTextLabel
var mail_pay_button: Button
var selected_mail_id := ""
var utility_panel: PanelContainer
var utility_text: RichTextLabel
var history_panel: PanelContainer
var history_text: RichTextLabel
var utility_refresh_timer := 0.0
var utility_alert_cooldown := {}
var grid_overlay: Node3D
var grid_visible := false
var info_title: Label
var info_level: Label
var info_cost: Label
var info_income: Label
var info_next: Label
var construction_progress_bar: ProgressBar
var info_charges: Label
var info_countdown: Label
var upgrade_button: Button
var info_rotate_button: Button
var info_move_button: Button
var services_box: VBoxContainer
var info_cell := Vector2i(-1, -1)
var mairie_tab := "overview"
var tutorial_panel: PanelContainer
var tutorial_title: Label
var tutorial_text: Label
var tutorial_progress: Label
var tutorial_step := 0
var tutorial_active := false
var tutorial_flags: Dictionary = {}

var cam_dist := 184.0
var azimuth := 0.0
var elevation := deg_to_rad(45.0)
var mouse_down := false
var right_down := false
var tap_candidate := false
var moved := 0.0
var touches: Dictionary = {}
var touch_roles: Dictionary = {}
var touch_gesture := "none"
var touch_gesture_start_positions: Dictionary = {}
var pinch_dist := 0.0
var press_active := false
var press_elapsed := 0.0
var press_start := Vector2.ZERO
var press_checked := false
var press_target_cell := Vector2i(-1, -1)
var long_press_done := false
var pan_after_press := false
var action_cell := Vector2i(-1, -1)
var sell_item_button: Button
var rotate_item_button: Button
var move_item_button: Button
var moving_ghost: Node3D = null
var moving_original: Node3D = null
var moving_from_cell := Vector2i(-1, -1)
var moving_to_cell := Vector2i(-1, -1)
var moving_valid := false
var demolish_hover_cell := Vector2i(-1, -1)
var demolish_click_cell := Vector2i(-1, -1)
var demolish_last_pick_msec := -1000
var demolish_last_pick_position := Vector2(-1000, -1000)
var hover_panel: PanelContainer
var hover_label: Label
var hover_cell := Vector2i(-1, -1)
var hover_position := Vector2.ZERO
var hover_timer := 0.0
var cursor_check_timer := 0.0
var progress_timer := 0.0
var produce_timer := 0.0
var last_input_touch := false
var last_touch_msec := -1000
var last_tap_time := 0.0
var last_tap_cell := Vector2i(-1, -1)
var last_bus_tap_id := ""
var last_bus_tap_time := 0.0
var notification_timer := 0.0
var road_edit_mode := false
var road_edit_cells: Dictionary = {}
var road_edit_selected: Dictionary = {}
var traffic_agents: Array = []
var traffic_timer := 0.0
var traffic_material_cache: Dictionary = {}
var traffic_mesh_cache: Dictionary = {}


func _ready() -> void:
	var had_save := FileAccess.file_exists(SAVE_PATH)
	rng.randomize()
	_add_housing_defs()
	_add_commodite_defs()
	_add_public_service_defs()
	_add_utility_defs()
	_add_content_defs()
	_add_coastal_defs()
	_apply_economy_config()
	_setup_sizes()
	_filter_defs()
	_setup_fonts()
	_setup_environment()
	_setup_light()
	_apply_performance_profile()
	_setup_camera()
	island = preload("res://scripts/island.gd").new()
	add_child(island)
	_setup_ui()
	_select_tool("explorer")
	_setup_objectives()
	_update_stats()
	_update_camera()
	load_game()
	_initialize_tutorial(had_save)
	_update_utility_services(0.0)
	_update_objective_label()
	_update_visibility()


func _create_tutorial_ui(layer: CanvasLayer) -> void:
	tutorial_panel = PanelContainer.new()
	tutorial_panel.anchor_left = 0.20
	tutorial_panel.anchor_right = 0.80
	tutorial_panel.anchor_top = 1.0
	tutorial_panel.anchor_bottom = 1.0
	tutorial_panel.offset_top = -230.0
	tutorial_panel.offset_bottom = -20.0
	tutorial_panel.visible = false
	layer.add_child(tutorial_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	tutorial_panel.add_child(box)
	tutorial_title = _make_label(21)
	box.add_child(tutorial_title)
	tutorial_text = _make_label(17)
	tutorial_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tutorial_text)
	tutorial_progress = _make_label(15)
	box.add_child(tutorial_progress)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 5)
	box.add_child(buttons)
	var previous := _make_tool_button("PRÉCÉDENT", 15)
	previous.pressed.connect(_tutorial_previous)
	buttons.add_child(previous)
	var next := _make_tool_button("SUIVANT", 15)
	next.pressed.connect(_tutorial_next)
	buttons.add_child(next)
	var skip := _make_tool_button("PASSER", 15)
	skip.pressed.connect(_tutorial_skip)
	buttons.add_child(skip)


func _initialize_tutorial(had_save: bool) -> void:
	if not had_save:
		tutorial_step = 0
		tutorial_flags.clear()
		tutorial_active = true
	_refresh_tutorial()


func _restart_tutorial() -> void:
	tutorial_step = 0
	tutorial_flags.clear()
	tutorial_active = true
	_refresh_tutorial()


func _refresh_tutorial() -> void:
	if tutorial_panel == null:
		return
	tutorial_panel.visible = tutorial_active
	if not tutorial_active:
		if book_button != null:
			book_button.modulate = Color.WHITE
		return
	tutorial_step = clampi(tutorial_step, 0, TUTORIAL_STEPS.size() - 1)
	var step: Dictionary = TUTORIAL_STEPS[tutorial_step]
	tutorial_title.text = str(step["title"])
	tutorial_text.text = str(step["text"])
	tutorial_progress.text = "%d/%d" % [tutorial_step + 1, TUTORIAL_STEPS.size()]
	if book_button != null:
		book_button.modulate = Color(1.0, 0.92, 0.55) if tutorial_step in [2, 4, 5, 6] else Color.WHITE


func _tutorial_next() -> void:
	if not tutorial_active:
		return
	if tutorial_step == 4 and not bool(tutorial_flags.get("menu", false)):
		_message("Ouvre d'abord le menu de construction avec le livre.")
		return
	if tutorial_step == 5 and not bool(tutorial_flags.get("house", false)):
		_message("Choisis une maison et consulte sa fiche.")
		return
	if tutorial_step == 6 and not bool(tutorial_flags.get("placed", false)):
		_message("Place une maison sur la grille pour continuer.")
		return
	tutorial_step += 1
	if tutorial_step >= TUTORIAL_STEPS.size():
		tutorial_active = false
	_refresh_tutorial()


func _tutorial_previous() -> void:
	if not tutorial_active:
		return
	tutorial_step = maxi(0, tutorial_step - 1)
	_refresh_tutorial()


func _tutorial_skip() -> void:
	if not tutorial_active:
		return
	tutorial_step += 1
	if tutorial_step >= TUTORIAL_STEPS.size():
		tutorial_active = false
	_refresh_tutorial()


func _tutorial_action(action: String) -> void:
	if not tutorial_active:
		return
	tutorial_flags[action] = true
	_refresh_tutorial()


func _setup_fonts() -> void:
	rubik_regular = load("res://assets/fonts/Rubik-Regular.ttf") as FontFile
	rubik_medium = load("res://assets/fonts/Rubik-Medium.ttf") as FontFile
	rubik_semibold = load("res://assets/fonts/Rubik-SemiBold.ttf") as FontFile
	rubik_bold = load("res://assets/fonts/Rubik-Bold.ttf") as FontFile
	for font in [rubik_regular, rubik_medium, rubik_semibold, rubik_bold]:
		if font != null:
			font.allow_system_fallback = false
	if is_inside_tree():
		ui_theme = Theme.new()
		ui_theme.default_font = rubik_regular
		ui_theme.default_font_size = 20
		get_tree().root.theme = ui_theme


func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.62, 0.78, 0.95)
	# Lumiere ambiante pour adoucir les ombres
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.75, 0.82, 0.95)
	environment.ambient_light_energy = 0.4
	# Brouillard legaer pour la profondeur
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.72, 0.82, 0.92)
	environment.fog_density = 0.002
	environment.fog_sky_affect = 0.3
	performance_environment = environment
	var world_environment := WorldEnvironment.new()
	world_environment.environment = performance_environment
	add_child(world_environment)


func _setup_light() -> void:
	performance_light = DirectionalLight3D.new()
	performance_light.rotation_degrees = Vector3(-55, -35, 0)
	performance_light.light_color = Color(1.0, 0.96, 0.88)
	performance_light.light_energy = 1.1
	performance_light.shadow_enabled = true
	performance_light.directional_shadow_max_distance = 200.0
	performance_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(performance_light)


func _performance_interval(base_seconds: float) -> float:
	return base_seconds * float(PerformanceConfig.get_profile(performance_profile)["update_scale"])


func _selected_fps() -> int:
	match performance_fps_mode:
		"30":
			return 30
		"60":
			return 60
		"none":
			return 0
	return PerformanceConfig.default_fps(performance_profile, OS.has_feature("mobile"))


func _apply_performance_profile() -> void:
	var profile := PerformanceConfig.get_profile(performance_profile)
	Engine.max_fps = _selected_fps()
	if performance_light != null:
		performance_light.shadow_enabled = bool(profile["shadows"])
		performance_light.directional_shadow_max_distance = float(profile["shadow_distance"])
		performance_light.directional_shadow_mode = int(profile["shadow_mode"])
	if performance_environment != null:
		performance_environment.fog_enabled = bool(profile["fog"])
	performance_effects_enabled = bool(profile["effects"])
	_update_visibility()
	_sync_performance_options()


func _sync_performance_options() -> void:
	if performance_profile_option != null:
		for index in range(performance_profile_option.item_count):
			if str(performance_profile_option.get_item_metadata(index)) == performance_profile:
				performance_profile_option.select(index)
				break
	if performance_fps_option != null:
		for index in range(performance_fps_option.item_count):
			if str(performance_fps_option.get_item_metadata(index)) == performance_fps_mode:
				performance_fps_option.select(index)
				break


func _on_performance_profile_selected(index: int) -> void:
	if performance_profile_option == null:
		return
	performance_profile = str(performance_profile_option.get_item_metadata(index))
	_apply_performance_profile()


func _on_performance_fps_selected(index: int) -> void:
	if performance_fps_option == null:
		return
	performance_fps_mode = str(performance_fps_option.get_item_metadata(index))
	Engine.max_fps = _selected_fps()


func _setup_camera() -> void:
	pivot = Node3D.new()
	add_child(pivot)
	camera = Camera3D.new()
	camera.fov = 45.0
	camera.far = 3000.0
	pivot.add_child(camera)
	camera.current = true


func _update_camera() -> void:
	pivot.rotation.y = azimuth
	camera.position = Vector3(0, cam_dist * sin(elevation), cam_dist * cos(elevation))
	camera.rotation_degrees = Vector3(-rad_to_deg(elevation), 0, 0)
	if not is_inside_tree() or island == null:
		return
	var world_position := pivot.global_transform * camera.position
	var clearance: float = island.terrain_height_at(world_position.x, world_position.z) + 1.0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var node: Node3D = b["node"]
		if node == null or not is_instance_valid(node):
			continue
		var box := _fallback_building_aabb(b)
		var box_end := box.position + box.size
		if world_position.x >= box.position.x and world_position.x <= box_end.x and world_position.z >= box.position.z and world_position.z <= box_end.z:
			clearance = maxf(clearance, box_end.y + 0.8)
	if world_position.y < clearance:
		world_position.y = clearance
		camera.global_position = world_position
		camera.look_at(pivot.global_position, Vector3.UP)


func _setup_ui() -> void:
	if rubik_regular == null:
		_setup_fonts()
	var layer := CanvasLayer.new()
	add_child(layer)

	top_bar = HBoxContainer.new()
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 6)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(top_bar)
	get_viewport().size_changed.connect(_layout_top_bar)
	_layout_top_bar()

	var cadre_hab := _make_cadre("Habitants", false, _indicator_icon("habitants"))
	top_bar.add_child(cadre_hab["panel"])
	habitants_value = cadre_hab["value"]
	inhabitants_panel = cadre_hab["panel"] as PanelContainer
	inhabitants_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	inhabitants_panel.gui_input.connect(_on_habitants_frame_gui_input)

	var cadre_argent := _make_cadre("", false, _indicator_icon("argent"))
	top_bar.add_child(cadre_argent["panel"])
	argent_value = cadre_argent["value"]
	pending_value = cadre_argent["small"]

	var cadre_bonheur := _make_cadre("Bonheur des habitants", false, _indicator_icon("bonheur"))
	top_bar.add_child(cadre_bonheur["panel"])
	bonheur_value = cadre_bonheur["value"]
	bonheur_panel = cadre_bonheur["panel"] as PanelContainer

	var cadre_niveau := _make_cadre("Niveau", false, _indicator_icon("xp"))
	top_bar.add_child(cadre_niveau["panel"])
	niveau_value = cadre_niveau["value"]
	xp_value = cadre_niveau["small"]
	if xp_value != null:
		xp_value.visible = false
	niveau_panel = cadre_niveau["panel"] as PanelContainer
	niveau_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	niveau_panel.gui_input.connect(_on_niveau_frame_gui_input)
	_create_xp_popup(layer)

	# Horloge temps reel en haut a droite, sous le cadre du niveau
	clock_label = _make_label(22)
	clock_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	clock_label.offset_left = -180
	clock_label.offset_top = 100
	clock_label.offset_right = -8
	clock_label.offset_bottom = 128
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	layer.add_child(clock_label)

	info_label = _make_label(22)
	info_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	info_label.offset_top = 100
	info_label.offset_bottom = 128
	info_label.visible = false
	layer.add_child(info_label)

	obj_label = _make_label(20)
	obj_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	obj_label.offset_top = 132
	obj_label.offset_bottom = 160
	obj_label.visible = false
	layer.add_child(obj_label)

	info_panel = PanelContainer.new()
	info_panel.anchor_left = 0.08
	info_panel.anchor_top = 0.12
	info_panel.anchor_right = 0.92
	info_panel.anchor_bottom = 0.88
	info_panel.visible = false
	layer.add_child(info_panel)
	var info_vbox := VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 8)
	info_panel.add_child(info_vbox)
	info_header = PanelContainer.new()
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color.WHITE
	header_style.corner_radius_top_left = 5
	header_style.corner_radius_top_right = 5
	header_style.corner_radius_bottom_left = 5
	header_style.corner_radius_bottom_right = 5
	header_style.content_margin_left = 10.0
	header_style.content_margin_right = 10.0
	header_style.content_margin_top = 7.0
	header_style.content_margin_bottom = 7.0
	info_header.add_theme_stylebox_override("panel", header_style)
	info_vbox.add_child(info_header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	info_header.add_child(header_row)
	info_title = _make_label(26)
	info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		info_title.add_theme_font_override("font", rubik_bold)
	header_row.add_child(info_title)
	info_countdown = _make_label(18)
	info_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_countdown.size_flags_horizontal = Control.SIZE_SHRINK_END
	info_countdown.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		info_countdown.add_theme_font_override("font", rubik_bold)
	header_row.add_child(info_countdown)
	info_level = _make_label(20)
	info_vbox.add_child(info_level)
	info_cost = _make_label(20)
	info_vbox.add_child(info_cost)
	info_income = _make_label(20)
	info_vbox.add_child(info_income)
	info_next = _make_label(20)
	info_vbox.add_child(info_next)
	construction_progress_bar = ProgressBar.new()
	construction_progress_bar.max_value = 100.0
	construction_progress_bar.show_percentage = false
	construction_progress_bar.custom_minimum_size = Vector2(0, 18)
	construction_progress_bar.visible = false
	info_vbox.add_child(construction_progress_bar)
	info_charges = _make_label(17)
	info_charges.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info_charges.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_charges.add_theme_color_override("font_color", Color.BLACK)
	info_charges.visible = false
	info_vbox.add_child(info_charges)
	upgrade_button = _make_tool_button("Améliorer", 18)
	upgrade_button.custom_minimum_size = Vector2(0, 48)
	upgrade_button.pressed.connect(_on_upgrade_pressed)
	info_vbox.add_child(upgrade_button)
	services_box = VBoxContainer.new()
	services_box.visible = false
	info_vbox.add_child(services_box)
	info_rotate_button = _make_tool_button("Tourner 90°", 18)
	info_rotate_button.custom_minimum_size = Vector2(0, 48)
	info_rotate_button.pressed.connect(_on_info_rotate_pressed)
	info_vbox.add_child(info_rotate_button)
	info_move_button = _make_tool_button("Déplacer", 18)
	info_move_button.custom_minimum_size = Vector2(0, 48)
	info_move_button.pressed.connect(_on_info_move_pressed)
	info_vbox.add_child(info_move_button)
	var info_close := _make_tool_button("Fermer", 18)
	info_close.custom_minimum_size = Vector2(0, 48)
	info_close.pressed.connect(_close_info)
	info_vbox.add_child(info_close)

	settings_panel = PanelContainer.new()
	settings_panel.anchor_left = 0.25
	settings_panel.anchor_top = 0.3
	settings_panel.anchor_right = 0.75
	settings_panel.anchor_bottom = 0.7
	settings_panel.visible = false
	layer.add_child(settings_panel)
	var settings_scroll := ScrollContainer.new()
	settings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_panel.add_child(settings_scroll)
	var settings_vbox := VBoxContainer.new()
	settings_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_vbox.add_theme_constant_override("separation", 10)
	settings_scroll.add_child(settings_vbox)
	var settings_title := _make_label(24)
	settings_title.text = "Paramètres"
	settings_vbox.add_child(settings_title)
	var grid_check := CheckBox.new()
	grid_check.theme = ui_theme
	grid_check.text = "Afficher la grille"
	grid_check.button_pressed = false
	grid_check.toggled.connect(_toggle_grid)
	settings_vbox.add_child(grid_check)
	var utilities_button := _make_tool_button("Gestion des services publics", 18)
	utilities_button.pressed.connect(_show_utility_panel)
	settings_vbox.add_child(utilities_button)
	var history_button := _make_tool_button("Historique financier", 18)
	history_button.pressed.connect(_show_financial_history)
	settings_vbox.add_child(history_button)
	var animation_check := CheckBox.new()
	animation_check.theme = ui_theme
	animation_check.text = "Animer les éoliennes"
	animation_check.button_pressed = utilities_animation_enabled
	animation_check.toggled.connect(_set_utilities_animation)
	settings_vbox.add_child(animation_check)
	performance_profile_option = OptionButton.new()
	performance_profile_option.theme = ui_theme
	for key in PerformanceConfig.PROFILE_ORDER:
		var profile := PerformanceConfig.get_profile(str(key))
		var profile_index := performance_profile_option.item_count
		performance_profile_option.add_item(str(profile["label"]))
		performance_profile_option.set_item_metadata(profile_index, str(key))
		if str(key) == performance_profile:
			performance_profile_option.select(profile_index)
	performance_profile_option.item_selected.connect(_on_performance_profile_selected)
	settings_vbox.add_child(performance_profile_option)
	performance_fps_option = OptionButton.new()
	performance_fps_option.theme = ui_theme
	for entry in [["Automatique", "auto"], ["30 FPS", "30"], ["60 FPS", "60"], ["Sans limite", "none"]]:
		var fps_index := performance_fps_option.item_count
		performance_fps_option.add_item(str(entry[0]))
		performance_fps_option.set_item_metadata(fps_index, str(entry[1]))
		if str(entry[1]) == performance_fps_mode:
			performance_fps_option.select(fps_index)
	performance_fps_option.item_selected.connect(_on_performance_fps_selected)
	settings_vbox.add_child(performance_fps_option)
	var tutorial_button := _make_tool_button("Recommencer le didacticiel", 18)
	tutorial_button.pressed.connect(_restart_tutorial)
	settings_vbox.add_child(tutorial_button)
	var reset_button := _make_tool_button("Refaire une partie", 18)
	reset_button.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	reset_button.pressed.connect(_confirm_reset)
	settings_vbox.add_child(reset_button)
	var settings_close := _make_tool_button("Fermer", 18)
	settings_close.pressed.connect(_hide_settings)
	settings_vbox.add_child(settings_close)

	message_label = _make_label(22)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	message_label.offset_top = -288
	message_label.offset_bottom = -252
	message_label.visible = false
	layer.add_child(message_label)

	notification_label = _make_label(20)
	notification_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	notification_label.offset_top = -320
	notification_label.offset_bottom = -288
	notification_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	notification_label.visible = false
	layer.add_child(notification_label)

	selected_label = _make_label(24)
	selected_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	selected_label.offset_top = -248
	selected_label.offset_bottom = -210
	selected_label.visible = false
	layer.add_child(selected_label)

	rotation_button = _make_tool_button("Rotation : 0°", 18)
	rotation_button.anchor_left = 0.0
	rotation_button.anchor_top = 1.0
	rotation_button.anchor_right = 0.0
	rotation_button.anchor_bottom = 1.0
	rotation_button.offset_left = 20.0
	rotation_button.offset_top = -84.0
	rotation_button.offset_right = 190.0
	rotation_button.offset_bottom = -20.0
	rotation_button.tooltip_text = "Tourner la route de 90 degres (ou touche R)"
	rotation_button.icon = _make_rotation_icon()
	rotation_button.expand_icon = true
	rotation_button.visible = false
	rotation_button.pressed.connect(_rotate_build_item)
	layer.add_child(rotation_button)

	cancel_road_button = _make_tool_button("X", 24)
	cancel_road_button.anchor_left = 0.0
	cancel_road_button.anchor_top = 1.0
	cancel_road_button.anchor_right = 0.0
	cancel_road_button.anchor_bottom = 1.0
	cancel_road_button.offset_left = 20.0
	cancel_road_button.offset_top = -84.0
	cancel_road_button.offset_right = 84.0
	cancel_road_button.offset_bottom = -20.0
	cancel_road_button.add_theme_color_override("font_color", Color(1.0, 0.15, 0.15))
	cancel_road_button.add_theme_color_override("font_hover_color", Color(1.0, 0.35, 0.35))
	cancel_road_button.tooltip_text = "Arreter la pose d'objets"
	cancel_road_button.visible = false
	cancel_road_button.pressed.connect(_cancel_road_mode)
	layer.add_child(cancel_road_button)

	sell_item_button = _make_tool_button("X", 24)
	sell_item_button.anchor_left = 0.0
	sell_item_button.anchor_top = 1.0
	sell_item_button.anchor_right = 0.0
	sell_item_button.anchor_bottom = 1.0
	sell_item_button.offset_left = 20.0
	sell_item_button.offset_top = -84.0
	sell_item_button.offset_right = 84.0
	sell_item_button.offset_bottom = -20.0
	sell_item_button.add_theme_color_override("font_color", Color(1.0, 0.15, 0.15))
	sell_item_button.tooltip_text = "Annuler la selection ou le deplacement"
	sell_item_button.visible = false
	sell_item_button.pressed.connect(_sell_action_item)
	layer.add_child(sell_item_button)

	rotate_item_button = _make_tool_button("", 18)
	rotate_item_button.anchor_left = 0.0
	rotate_item_button.anchor_top = 1.0
	rotate_item_button.anchor_right = 0.0
	rotate_item_button.anchor_bottom = 1.0
	rotate_item_button.offset_left = 94.0
	rotate_item_button.offset_top = -84.0
	rotate_item_button.offset_right = 164.0
	rotate_item_button.offset_bottom = -20.0
	rotate_item_button.icon = _make_rotation_icon()
	rotate_item_button.expand_icon = true
	rotate_item_button.tooltip_text = "Tourner l'objet selectionne de 90 degres"
	rotate_item_button.visible = false
	rotate_item_button.pressed.connect(_rotate_action_item)
	layer.add_child(rotate_item_button)

	move_item_button = _make_tool_button("", 18)
	move_item_button.anchor_left = 0.0
	move_item_button.anchor_top = 1.0
	move_item_button.anchor_right = 0.0
	move_item_button.anchor_bottom = 1.0
	move_item_button.offset_left = 174.0
	move_item_button.offset_top = -84.0
	move_item_button.offset_right = 244.0
	move_item_button.offset_bottom = -20.0
	move_item_button.icon = _make_move_icon()
	move_item_button.expand_icon = true
	move_item_button.tooltip_text = "Valider la nouvelle position du fantome"
	move_item_button.visible = false
	move_item_button.pressed.connect(_on_move_action_pressed)
	layer.add_child(move_item_button)

	menu_panel = PanelContainer.new()
	menu_panel.anchor_left = 0.05
	menu_panel.anchor_top = 0.15
	menu_panel.anchor_right = 0.95
	menu_panel.anchor_bottom = 0.95
	menu_panel.visible = false
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.07, 0.07, 0.07)
	frame_style.border_color = Color.BLACK
	frame_style.set_border_width_all(3)
	frame_style.content_margin_left = 10.0
	frame_style.content_margin_right = 10.0
	frame_style.content_margin_top = 10.0
	frame_style.content_margin_bottom = 10.0
	menu_panel.add_theme_stylebox_override("panel", frame_style)
	layer.add_child(menu_panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	menu_panel.add_child(vbox)
	var title_row := HBoxContainer.new()
	vbox.add_child(title_row)
	var title := _make_label(26)
	title.text = "Menu de construction"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.WHITE)
	title_row.add_child(title)
	var close_button := _make_tool_button("Fermer", 18)
	_style_menu_button(close_button)
	close_button.icon = _make_menu_symbol_icon("back")
	close_button.pressed.connect(_toggle_menu.bind(false))
	title_row.add_child(close_button)
	category_band = PanelContainer.new()
	var band_style := StyleBoxFlat.new()
	band_style.bg_color = Color.WHITE
	band_style.border_color = Color(0.82, 0.84, 0.86)
	band_style.set_border_width_all(1)
	band_style.set_corner_radius_all(5)
	band_style.content_margin_left = 6.0
	band_style.content_margin_right = 6.0
	band_style.content_margin_top = 6.0
	band_style.content_margin_bottom = 6.0
	category_band.add_theme_stylebox_override("panel", band_style)
	vbox.add_child(category_band)
	var cat_grid := GridContainer.new()
	cat_grid.columns = 4
	cat_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_grid.add_theme_constant_override("h_separation", 6)
	cat_grid.add_theme_constant_override("v_separation", 6)
	category_band.add_child(cat_grid)
	category_buttons.clear()
	var sell_button := _make_menu_tab("Vendre")
	sell_button.icon = _make_menu_symbol_icon("sell")
	sell_button.pressed.connect(_select_tool.bind("demolish"))
	cat_grid.add_child(sell_button)
	for cat in CATEGORIES.keys():
		if cat == "utilities":
			continue
		var button := _make_menu_tab(CAT_NAMES[cat])
		button.icon = _icon_for(_category_icon_kind(cat))
		button.pressed.connect(_select_category.bind(cat))
		cat_grid.add_child(button)
		category_buttons[cat] = button
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	building_grid = GridContainer.new()
	building_grid.columns = 4
	building_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	building_grid.add_theme_constant_override("h_separation", 8)
	building_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(building_grid)
	var settings_button := _make_tool_button("Paramètres", 18)
	_style_menu_button(settings_button)
	settings_button.icon = _make_menu_symbol_icon("settings")
	settings_button.pressed.connect(_show_settings)
	vbox.add_child(settings_button)
	book_button = Button.new()
	book_button.theme = ui_theme
	book_button.icon = _make_book_icon()
	book_button.expand_icon = true
	book_button.tooltip_text = "Ouvrir le menu de construction"
	book_button.anchor_left = 1.0
	book_button.anchor_top = 1.0
	book_button.anchor_right = 1.0
	book_button.anchor_bottom = 1.0
	book_button.offset_left = -84.0
	book_button.offset_top = -84.0
	book_button.offset_right = -20.0
	book_button.offset_bottom = -20.0
	book_button.pressed.connect(_toggle_menu.bind(true))
	layer.add_child(book_button)
	var transport_button := _make_tool_button("TRANSPORTS", 18)
	transport_button.anchor_left = 1.0
	transport_button.anchor_top = 1.0
	transport_button.anchor_right = 1.0
	transport_button.anchor_bottom = 1.0
	transport_button.offset_left = -260.0
	transport_button.offset_top = -84.0
	transport_button.offset_right = -100.0
	transport_button.offset_bottom = -20.0
	transport_button.pressed.connect(_show_transport_panel)
	layer.add_child(transport_button)

	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	hover_panel = PanelContainer.new()
	hover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_panel.visible = false
	hover_panel.add_theme_constant_override("margin_left", 24)
	hover_panel.add_theme_constant_override("margin_right", 24)
	hover_panel.add_theme_constant_override("margin_top", 12)
	hover_panel.add_theme_constant_override("margin_bottom", 12)
	layer.add_child(hover_panel)
	hover_label = _make_label(40)
	hover_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	hover_panel.add_child(hover_label)
	notification_stack = VBoxContainer.new()
	notification_stack.anchor_left = 1.0
	notification_stack.anchor_right = 1.0
	notification_stack.anchor_top = 0.0
	notification_stack.anchor_bottom = 1.0
	notification_stack.offset_left = -360.0
	notification_stack.offset_right = -12.0
	notification_stack.offset_top = 220.0
	notification_stack.offset_bottom = -20.0
	notification_stack.alignment = BoxContainer.ALIGNMENT_BEGIN
	notification_stack.add_theme_constant_override("separation", 4)
	notification_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(notification_stack)
	_create_build_info_panel(layer)
	_create_transport_interface(layer)
	_create_utility_interfaces(layer)
	_create_exchange_interface(layer)
	_create_tutorial_ui(layer)
	_select_category("service")


func _create_exchange_interface(layer: CanvasLayer) -> void:
	exchange_panel = PanelContainer.new()
	exchange_panel.anchor_left = 0.18
	exchange_panel.anchor_top = 0.10
	exchange_panel.anchor_right = 0.82
	exchange_panel.anchor_bottom = 0.90
	exchange_panel.visible = false
	exchange_panel.add_theme_stylebox_override("panel", _utility_panel_style())
	layer.add_child(exchange_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	exchange_panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := _make_label(23)
	title.text = "CENTRE DES ÉCHANGES INTERURBAINS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.BLACK)
	header.add_child(title)
	var close_button := _make_tool_button("Fermer", 17)
	close_button.pressed.connect(_hide_exchange_panel)
	header.add_child(close_button)
	var tabs := HBoxContainer.new()
	root.add_child(tabs)
	for resource in ExchangeContent.RESOURCES:
		var tab_button := _make_tool_button(ExchangeContent.resource_label(str(resource)), 16)
		tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_button.pressed.connect(_set_exchange_tab.bind(str(resource)))
		tabs.add_child(tab_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	exchange_body = VBoxContainer.new()
	exchange_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exchange_body.add_theme_constant_override("separation", 7)
	scroll.add_child(exchange_body)


func _show_exchange_panel() -> void:
	for panel in [menu_panel, transport_panel, utility_panel, population_panel, history_panel, settings_panel, mail_panel, build_info_panel, info_panel]:
		if panel != null:
			panel.visible = false
	exchange_tab = "electricity"
	exchange_panel.visible = true
	_refresh_exchange_panel()


func _hide_exchange_panel() -> void:
	exchange_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = true


func _set_exchange_tab(resource: String) -> void:
	if not ExchangeContent.RESOURCES.has(resource):
		return
	exchange_tab = resource
	_refresh_exchange_panel()


func _exchange_label(text: String, color: Color = Color.BLACK) -> void:
	var label := _make_label(16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	label.text = text
	exchange_body.add_child(label)


func _refresh_exchange_panel() -> void:
	if exchange_body == null:
		return
	for child in exchange_body.get_children():
		exchange_body.remove_child(child)
		child.queue_free()
	var resource := exchange_tab
	var contract: Dictionary = exchange_system.contracts[resource]
	var report := current_utility_report
	if report.is_empty():
		report = utility_services.calculate_report(buildings, DEFS, population, level)
	var available := float(utility_services.available.get(resource, 0.0))
	var imported := float(utility_services.imported_available.get(resource, 0.0))
	var storage := float(report["storage"].get(resource, 0.0))
	var consumption := float(report["consumption"].get(resource, 0.0))
	var local_supply := float(report["production"].get(resource, 0.0)) + float(report["supply"].get(resource, 0.0))
	var gas_locked := resource == "gas" and level < Utilities.GAS_LEVEL
	_exchange_label("Fournisseur : %s - %s" % [ExchangeContent.SUPPLIER_NAME, ExchangeContent.SUPPLIER_DESCRIPTION])
	_exchange_label("Capacité fournisseur : %.0f unités/jour - Reste aujourd'hui : %.0f" % [ExchangeContent.SUPPLIER_CAPACITY_PER_DAY, exchange_system.supplier_remaining(utility_services.day)])
	_exchange_label("%s - Disponible : %.2f - Dont importé : %.2f - Stockage : %.2f" % [ExchangeContent.resource_label(resource), available, imported, storage])
	_exchange_label("Consommation : %.2f/jour - Production locale : %.2f/jour" % [consumption, local_supply])
	_exchange_label("Prix unitaire : %s - Coût aujourd'hui : %s" % [Economy.format_exact(ExchangeContent.unit_price(resource)), Economy.format_exact(exchange_system.daily_cost(utility_services.day, resource))])
	if gas_locked:
		_exchange_label("Gaz débloqué au niveau %d." % Utilities.GAS_LEVEL, Color(0.75, 0.35, 0.10))
	else:
		var enabled_button := _make_tool_button("SUSPENDRE LES ACHATS" if bool(contract["enabled"]) else "ACTIVER LES ACHATS", 17)
		enabled_button.pressed.connect(_toggle_exchange_enabled.bind(resource))
		exchange_body.add_child(enabled_button)
		var automatic_button := _make_tool_button("AUTOMATIQUE : %s" % ("ACTIVÉ" if bool(contract["automatic"]) else "DÉSACTIVÉ"), 17)
		automatic_button.pressed.connect(_toggle_exchange_automatic.bind(resource))
		exchange_body.add_child(automatic_button)
		var quantity_option := OptionButton.new()
		quantity_option.theme = ui_theme
		for quantity in ExchangeContent.MANUAL_QUANTITIES[resource]:
			var quantity_index := quantity_option.item_count
			quantity_option.add_item("%s %s" % [str(quantity), Utilities.RESOURCE_UNITS[resource]])
			quantity_option.set_item_metadata(quantity_index, float(quantity))
			if is_equal_approx(float(contract["quantity"]), float(quantity)):
				quantity_option.select(quantity_index)
		quantity_option.item_selected.connect(_on_exchange_quantity_selected.bind(resource, quantity_option))
		exchange_body.add_child(quantity_option)
		var buy_button := _make_tool_button("ACHETER : %s" % Economy.format_exact(float(contract["quantity"]) * ExchangeContent.unit_price(resource)), 17)
		buy_button.pressed.connect(_purchase_exchange.bind(resource, float(contract["quantity"]), "manual"))
		exchange_body.add_child(buy_button)
		var automatic_quantity := exchange_system.auto_quantity(resource, report, available, storage, not gas_locked)
		_exchange_label("Achat automatique estimé : %.2f %s" % [automatic_quantity, Utilities.RESOURCE_UNITS[resource]])
	_exchange_label("Coût total des imports aujourd'hui : %s" % Economy.format_exact(exchange_system.daily_cost(utility_services.day)))
	if not exchange_system.history.is_empty():
		_exchange_label("DERNIERS ACHATS")
		for index in range(maxi(0, exchange_system.history.size() - 5), exchange_system.history.size()):
			var entry: Dictionary = exchange_system.history[index]
			_exchange_label("Jour %d - %s : %.2f %s - %s (%s)" % [int(entry["day"]), ExchangeContent.resource_label(str(entry["resource"])), float(entry["quantity"]), Utilities.RESOURCE_UNITS[str(entry["resource"])], Economy.format_exact(float(entry["total"])), str(entry["mode"])])


func _toggle_exchange_enabled(resource: String) -> void:
	if not exchange_system.contracts.has(resource):
		return
	var enabled := not bool(exchange_system.contracts[resource]["enabled"])
	exchange_system.set_enabled(resource, enabled)
	if not enabled:
		exchange_system.set_automatic(resource, false)
	_refresh_exchange_panel()


func _toggle_exchange_automatic(resource: String) -> void:
	if resource == "gas" and level < Utilities.GAS_LEVEL:
		_message("Le gaz sera disponible au niveau %d." % Utilities.GAS_LEVEL)
		return
	var automatic := not bool(exchange_system.contracts[resource]["automatic"])
	exchange_system.set_automatic(resource, automatic)
	if automatic:
		exchange_system.set_enabled(resource, true)
	_refresh_exchange_panel()


func _on_exchange_quantity_selected(index: int, resource: String, option: OptionButton) -> void:
	exchange_system.set_quantity(resource, float(option.get_item_metadata(index)))
	_refresh_exchange_panel()


func _purchase_exchange(resource: String, quantity: float, mode: String) -> void:
	if resource == "gas" and level < Utilities.GAS_LEVEL:
		_message("Le gaz sera disponible au niveau %d." % Utilities.GAS_LEVEL)
		return
	var report := utility_services.calculate_report(buildings, DEFS, population, level)
	var available := float(utility_services.available.get(resource, 0.0))
	var storage_available := maxf(0.0, float(report["storage"].get(resource, 0.0)) - available)
	var result := exchange_system.purchase(resource, quantity, argent, storage_available, exchange_system.supplier_remaining(utility_services.day), utility_services.day, utility_services.minute, mode)
	if not bool(result.get("ok", false)):
		_message(str(result.get("error", "Achat impossible")))
		return
	argent = int(result["argent"])
	utility_services.add_imported_stock(resource, float(result["quantity"]))
	utility_services.record_exchange_purchase(result["purchase"])
	current_utility_report = utility_services.calculate_report(buildings, DEFS, population, level)
	if bool(result.get("adjusted", false)):
		_message("Achat ajusté à %.2f %s pour %s selon le budget ou le stockage" % [float(result["quantity"]), Utilities.RESOURCE_UNITS[resource], Economy.format_exact(float(result["cost"]))])
	else:
		_message("%s : %.2f %s achetés pour %s" % [ExchangeContent.resource_label(resource), float(result["quantity"]), Utilities.RESOURCE_UNITS[resource], Economy.format_exact(float(result["cost"]))])
	_update_stats()
	_refresh_exchange_panel()


func _update_exchange_automatic(delta: float) -> void:
	if not exchange_system.advance_automatic(delta * Construction.GAME_MINUTES_PER_REAL_SECOND):
		return
	var report := utility_services.calculate_report(buildings, DEFS, population, level)
	for resource in ExchangeContent.RESOURCES:
		var gas_allowed := str(resource) != "gas" or level >= Utilities.GAS_LEVEL
		var available := float(utility_services.available.get(resource, 0.0))
		var quantity := exchange_system.auto_quantity(str(resource), report, available, float(report["storage"].get(resource, 0.0)), gas_allowed)
		if quantity > 0.0:
			_purchase_exchange(str(resource), quantity, "auto")


func _create_transport_interface(layer: CanvasLayer) -> void:
	transport_panel = PanelContainer.new()
	transport_panel.anchor_left = 0.16
	transport_panel.anchor_top = 0.12
	transport_panel.anchor_right = 0.84
	transport_panel.anchor_bottom = 0.90
	transport_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.98)
	style.border_color = Color(0.72, 0.76, 0.80)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	transport_panel.add_theme_stylebox_override("panel", style)
	layer.add_child(transport_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	transport_panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := _make_label(24)
	title.text = "TRANSPORTS EN COMMUN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.BLACK)
	header.add_child(title)
	var close_button := _make_tool_button("FERMER", 16)
	close_button.pressed.connect(_hide_transport_panel)
	header.add_child(close_button)
	var tabs := GridContainer.new()
	tabs.columns = 3
	root.add_child(tabs)
	for tab in [["overview", "Vue générale"], ["fleet", "Flotte"], ["lines", "Lignes"], ["demand", "Demande"], ["finance", "Finances"]]:
		var button := _make_tool_button(str(tab[1]), 15)
		button.pressed.connect(_set_transport_tab.bind(str(tab[0])))
		tabs.add_child(button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	transport_body = VBoxContainer.new()
	transport_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	transport_body.add_theme_constant_override("separation", 6)
	scroll.add_child(transport_body)


func _show_transport_panel() -> void:
	if menu_panel != null:
		menu_panel.visible = false
	if settings_panel != null:
		settings_panel.visible = false
	_transport_sync(true)
	transport_panel.visible = true
	_refresh_transport_panel()


func _hide_transport_panel() -> void:
	transport_panel.visible = false


func _set_transport_tab(tab: String) -> void:
	transport_tab = tab
	_refresh_transport_panel()


func _transport_label(text: String, font_size: int = 17) -> Label:
	var label := _make_label(font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color.BLACK)
	transport_body.add_child(label)
	return label


func _transport_button(text: String, callback: Callable) -> Button:
	var button := _make_tool_button(text, 15)
	button.pressed.connect(callback)
	transport_body.add_child(button)
	return button


func _transport_option(items: Array, selected: String) -> OptionButton:
	var option := OptionButton.new()
	if ui_theme != null:
		option.theme = ui_theme
	var selected_index := 0
	for index in range(items.size()):
		var item: Dictionary = items[index]
		option.add_item(str(item["label"]))
		option.set_item_metadata(index, item["id"])
		if str(item["id"]) == selected:
			selected_index = index
	if items.is_empty():
		option.add_item("Aucun")
		option.set_item_metadata(0, "")
	option.select(selected_index)
	transport_body.add_child(option)
	return option


func _refresh_transport_panel() -> void:
	if transport_body == null:
		return
	for child in transport_body.get_children():
		transport_body.remove_child(child)
		child.queue_free()
	match transport_tab:
		"fleet":
			_refresh_transport_fleet()
		"lines":
			_refresh_transport_lines()
		"demand":
			_refresh_transport_demand()
		"finance":
			_refresh_transport_finance()
		_:
			_refresh_transport_overview()


func _refresh_transport_overview() -> void:
	var active_lines := 0
	var frequency_total := 0.0
	for line in transport_system.lines.values():
		if bool(line.get("active", false)):
			active_lines += 1
			frequency_total += float(line.get("frequency", 10.0))
	var average_frequency := frequency_total / maxf(1.0, float(active_lines))
	var coverage: Dictionary = transport_system.coverage(population, _transport_stop_population())
	_transport_label("Bus : %d / %d places de dépôt" % [transport_system.fleet_count(), transport_system.depot_capacity()])
	_transport_label("Lignes actives : %d / %d - Arrêts : %d" % [active_lines, transport_system.lines.size(), transport_system.stops.size()])
	_transport_label("Passagers transportés aujourd'hui : %d" % int(transport_system.stats.get("passengers_today", 0)))
	_transport_label("Population couverte : %.0f %% - Fréquence moyenne : %.0f min" % [float(coverage["ratio"]) * 100.0, average_frequency])
	_transport_label("Temps moyen d'attente : %.1f min" % (average_frequency * 0.5))
	_transport_label("État : %s" % ("réseau opérationnel" if active_lines > 0 else "aucune ligne active"))


func _refresh_transport_fleet() -> void:
	_transport_label("Disponibles : %d - En circulation : %d - Maintenance : %d" % [transport_system.available_bus_count(), transport_system.circulating_bus_count(), transport_system.maintenance_bus_count()])
	_transport_label("Places de dépôt libres : %d - Places passagers : %d" % [maxi(0, transport_system.depot_capacity() - transport_system.fleet_count()), transport_system.total_passenger_capacity()])
	for model in TransportContent.BUS_MODELS:
		var data: Dictionary = TransportContent.BUS_MODELS[model]
		_transport_button("ACHETER %s - %s" % [str(data["name"]).to_upper(), Economy.format_money(int(data["cost"]))], _transport_buy_bus.bind(str(model)))
	for bus in transport_system.buses.values():
		var line_name := "non affecté"
		if transport_system.lines.has(str(bus.get("line_id", ""))):
			line_name = str(transport_system.lines[bus["line_id"]]["name"])
		_transport_label("%s - %s - %s - %d/%d passagers" % [bus["id"], bus["name"], str(bus["status"]).to_upper(), int(bus["passengers"]), int(bus["capacity"])])
		_transport_label("Ligne : %s - Rotations : %d - Distance : %.1f" % [line_name, int(bus.get("rotations", 0)), float(bus.get("distance", 0.0))])
		var maintenance := str(bus.get("status", "")) == "maintenance"
		_transport_button("REMETTRE EN SERVICE" if maintenance else "ENVOYER EN MAINTENANCE", _transport_toggle_maintenance.bind(str(bus["id"])))


func _refresh_transport_lines() -> void:
	_transport_button("NOUVELLE LIGNE", _transport_create_line)
	if transport_system.lines.is_empty():
		_transport_label("Crée une ligne puis ajoute ses arrêts dans l'ordre souhaité.")
		return
	if not transport_system.lines.has(transport_selected_line):
		transport_selected_line = str(transport_system.lines.keys()[0])
	var line_items: Array = []
	for line in transport_system.lines.values():
		line_items.append({"id": str(line["id"]), "label": "%s - %s" % [line["name"], "active" if bool(line["active"]) else "suspendue"]})
	var line_option := _transport_option(line_items, transport_selected_line)
	line_option.item_selected.connect(_transport_select_line.bind(line_option))
	var line: Dictionary = transport_system.lines[transport_selected_line]
	_transport_label("%s - Fréquence : %.0f min - Bus affectés : %d" % [line["name"], float(line["frequency"]), line["bus_ids"].size()])
	_transport_label("Itinéraire : %s - Durée : %.1f min - Bus nécessaires : %d" % ["valide" if bool(line["route_valid"]) else str(line.get("alert", "invalide")), float(line.get("route_duration", 0.0)), int(line.get("required_buses", 0))])
	_transport_label("Temps moyen d'attente : %.1f min" % (float(line["frequency"]) * 0.5))
	_transport_label("Rotations : %d - Passagers : %d - Distance : %.2f km" % [int(line.get("rotations", 0)), int(line.get("passengers", 0)), float(line.get("distance", 0.0)) * TransportContent.KM_PER_WORLD_UNIT])
	var stop_items: Array = []
	for stop in transport_system.stops.values():
		stop_items.append({"id": str(stop["id"]), "label": "%s - %s" % [stop["name"], stop["id"]]})
	if not transport_system.stops.has(transport_selected_stop):
		transport_selected_stop = "" if stop_items.is_empty() else str(stop_items[0]["id"])
	var stop_option := _transport_option(stop_items, transport_selected_stop)
	stop_option.item_selected.connect(_transport_select_stop.bind(stop_option))
	_transport_button("AJOUTER L'ARRÊT SÉLECTIONNÉ", _transport_add_stop)
	for index in range(line["stops"].size()):
		var stop_id := str(line["stops"][index])
		var stop_name := str(transport_system.stops[stop_id]["name"]) if transport_system.stops.has(stop_id) else stop_id
		_transport_label("%d. %s" % [index + 1, stop_name])
		_transport_button("MONTER", _transport_move_stop.bind(str(line["id"]), stop_id, -1))
		_transport_button("DESCENDRE", _transport_move_stop.bind(str(line["id"]), stop_id, 1))
		_transport_button("RETIRER", _transport_remove_stop.bind(str(line["id"]), stop_id))
	var frequency_items: Array = []
	for frequency in TransportContent.FREQUENCIES:
		frequency_items.append({"id": frequency, "label": "Toutes les %d min" % int(frequency)})
	var frequency_option := _transport_option(frequency_items, str(float(line["frequency"])))
	frequency_option.item_selected.connect(_transport_select_frequency.bind(frequency_option))
	_transport_button("SUSPENDRE LA LIGNE" if bool(line["active"]) else "ACTIVER LA LIGNE", _transport_toggle_line.bind(str(line["id"])))
	var bus_items: Array = []
	for bus in transport_system.buses.values():
		if str(bus.get("status", "")) == "maintenance":
			continue
		if not str(bus.get("line_id", "")).is_empty() and str(bus["line_id"]) != str(line["id"]):
			continue
		bus_items.append({"id": str(bus["id"]), "label": "%s - %s" % [bus["id"], bus["name"]]})
	if not transport_system.buses.has(transport_selected_bus):
		transport_selected_bus = "" if bus_items.is_empty() else str(bus_items[0]["id"])
	var bus_option := _transport_option(bus_items, transport_selected_bus)
	bus_option.item_selected.connect(_transport_select_bus.bind(bus_option))
	_transport_button("AFFECTER LE BUS SÉLECTIONNÉ", _transport_assign_bus)
	for bus_id in line["bus_ids"]:
		if transport_system.buses.has(bus_id):
			_transport_label("Bus affecté : %s" % bus_id)
			_transport_button("RETIRER LE BUS", _transport_unassign_bus.bind(str(bus_id)))


func _refresh_transport_demand() -> void:
	var coverage: Dictionary = transport_system.coverage(population, _transport_stop_population())
	var recommendation: Dictionary = transport_system.recommendation(population, _transport_activity_count())
	_transport_label("Population proche des arrêts actifs : %.0f - Non desservie : %.0f" % [float(coverage["covered"]), float(coverage["uncovered"])])
	_transport_label("Demande estimée : %.0f passagers - Capacité transportable : %d" % [float(recommendation["demand"]), int(recommendation["capacity"])])
	_transport_label("Bus disponibles : %d - Recommandés : %d - Manquants : %d" % [int(recommendation["available"]), int(recommendation["recommended"]), int(recommendation["missing"])])
	for stop in transport_system.stops.values():
		_transport_label("%s - Attente : %d - Aujourd'hui : %d" % [stop["name"], int(stop.get("waiting", 0)), int(stop.get("daily_passengers", 0))])


func _refresh_transport_finance() -> void:
	var finance: Dictionary = transport_system.finance()
	_transport_label("Revenus des tickets : %s" % Economy.format_exact(float(finance["revenue"])))
	_transport_label("Fonctionnement : %s - Entretien : %s" % [Economy.format_exact(float(finance["operating"])), Economy.format_exact(float(finance["maintenance"]))])
	_transport_label("Personnel : %s - Énergie : %s" % [Economy.format_exact(float(finance["personnel"])), Economy.format_exact(float(finance["energy"]))])
	_transport_label("Résultat journalier : %s" % Economy.format_exact(float(finance["result"])))
	_transport_label("Rotations aujourd'hui : %d - Distance : %.2f km - Charges intégrées à la facture globale." % [int(transport_system.stats.get("rotations_today", 0)), float(transport_system.stats.get("distance_today", 0.0)) * TransportContent.KM_PER_WORLD_UNIT])


func _transport_select_line(index: int, option: OptionButton) -> void:
	transport_selected_line = str(option.get_item_metadata(index))
	_refresh_transport_panel()


func _transport_select_stop(index: int, option: OptionButton) -> void:
	transport_selected_stop = str(option.get_item_metadata(index))


func _transport_select_bus(index: int, option: OptionButton) -> void:
	transport_selected_bus = str(option.get_item_metadata(index))


func _transport_select_frequency(index: int, option: OptionButton) -> void:
	if not transport_system.lines.has(transport_selected_line):
		return
	transport_system.set_line_frequency(transport_selected_line, float(option.get_item_metadata(index)))
	_transport_changed()


func _transport_changed() -> void:
	transport_routes_dirty = true
	_transport_sync(true)


func _transport_buy_bus(model: String) -> void:
	var data: Dictionary = TransportContent.bus_model(model)
	if argent < int(data["cost"]):
		_message("Pas assez d'argent pour acheter ce bus.")
		return
	var result: Dictionary = transport_system.add_bus(model)
	if not bool(result.get("ok", false)):
		_message(str(result.get("error", "Achat impossible.")))
		return
	argent -= int(data["cost"])
	_transport_changed()
	_message("%s ajouté à la flotte." % str(data["name"]))


func _transport_create_line() -> void:
	var line: Dictionary = transport_system.create_line()
	transport_selected_line = str(line["id"])
	_transport_changed()


func _transport_add_stop() -> void:
	if transport_system.add_stop_to_line(transport_selected_line, transport_selected_stop):
		_transport_changed()


func _transport_remove_stop(line_id: String, stop_id: String) -> void:
	transport_system.remove_stop_from_line(line_id, stop_id)
	_transport_changed()


func _transport_move_stop(line_id: String, stop_id: String, direction: int) -> void:
	transport_system.move_stop_in_line(line_id, stop_id, direction)
	_transport_changed()


func _transport_toggle_line(line_id: String) -> void:
	var line: Dictionary = transport_system.lines[line_id]
	transport_system.set_line_active(line_id, not bool(line["active"]))
	_transport_changed()


func _transport_assign_bus() -> void:
	if transport_system.assign_bus(transport_selected_line, transport_selected_bus):
		_transport_changed()


func _transport_unassign_bus(bus_id: String) -> void:
	transport_system.unassign_bus(bus_id)
	_transport_changed()


func _transport_toggle_maintenance(bus_id: String) -> void:
	if not transport_system.buses.has(bus_id):
		return
	transport_system.set_bus_maintenance(bus_id, str(transport_system.buses[bus_id]["status"]) != "maintenance")
	_transport_changed()


func _transport_stop_population() -> Dictionary:
	var capacities: Dictionary = {}
	var total_capacity := 0.0
	for stop_id in transport_system.stops:
		capacities[stop_id] = 0.0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var def: Dictionary = DEFS[b["type"]]
		if str(def.get("cat", "")) != "habitation" or not Construction.is_operational(b, _current_game_minute()):
			continue
		var capacity := float(def.get("capacity", _housing_population(int(b.get("level", 1)))))
		total_capacity += capacity
		var center := _building_center(cell, def, int(b.get("rotation", 0)))
		for stop_id in transport_system.stops:
			var stop: Dictionary = transport_system.stops[stop_id]
			var stop_cell: Vector2i = stop["cell"]
			if not buildings.has(stop_cell):
				continue
			var stop_center := _building_center(stop_cell, DEFS[buildings[stop_cell]["type"]], int(buildings[stop_cell].get("rotation", 0)))
			if center.distance_to(stop_center) <= float(TransportContent.STOP_POPULATION_RADIUS) * BUILD_CELL:
				capacities[stop_id] = float(capacities[stop_id]) + capacity
	if total_capacity <= 0.0:
		return capacities
	var ratio := minf(1.0, float(population) / total_capacity)
	for stop_id in capacities:
		capacities[stop_id] = float(capacities[stop_id]) * ratio
	return capacities


func _create_utility_interfaces(layer: CanvasLayer) -> void:
	mail_button = _make_tool_button("", 18)
	mail_button.icon = _make_mail_icon()
	mail_button.expand_icon = true
	mail_button.add_theme_constant_override("icon_max_width", 36)
	mail_button.anchor_left = 1.0
	mail_button.anchor_top = 1.0
	mail_button.anchor_right = 1.0
	mail_button.anchor_bottom = 1.0
	mail_button.offset_left = -84.0
	mail_button.offset_top = -174.0
	mail_button.offset_right = -20.0
	mail_button.offset_bottom = -110.0
	mail_button.tooltip_text = "Ouvrir la boîte mail"
	mail_button.pressed.connect(_show_mail_panel)
	layer.add_child(mail_button)
	mail_badge = _make_label(16)
	mail_badge.anchor_left = 1.0
	mail_badge.anchor_top = 1.0
	mail_badge.anchor_right = 1.0
	mail_badge.anchor_bottom = 1.0
	mail_badge.offset_left = -34.0
	mail_badge.offset_top = -184.0
	mail_badge.offset_right = -12.0
	mail_badge.offset_bottom = -154.0
	mail_badge.add_theme_color_override("font_color", Color(0.85, 0.15, 0.15))
	layer.add_child(mail_badge)
	mail_panel = PanelContainer.new()
	mail_panel.anchor_left = 0.16
	mail_panel.anchor_top = 0.10
	mail_panel.anchor_right = 0.84
	mail_panel.anchor_bottom = 0.90
	mail_panel.visible = false
	mail_panel.add_theme_stylebox_override("panel", _utility_panel_style())
	layer.add_child(mail_panel)
	var mail_box := VBoxContainer.new()
	mail_box.add_theme_constant_override("separation", 8)
	mail_panel.add_child(mail_box)
	var mail_header := HBoxContainer.new()
	mail_box.add_child(mail_header)
	var mail_title := _make_label(24)
	mail_title.text = "Boîte mail"
	mail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		mail_title.add_theme_font_override("font", rubik_bold)
	mail_header.add_child(mail_title)
	var mail_close := _make_tool_button("Fermer", 18)
	mail_close.pressed.connect(_hide_mail_panel)
	mail_header.add_child(mail_close)
	var mail_content := HBoxContainer.new()
	mail_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mail_content.add_theme_constant_override("separation", 10)
	mail_box.add_child(mail_content)
	var mail_scroll := ScrollContainer.new()
	mail_scroll.custom_minimum_size = Vector2(300, 0)
	mail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_content.add_child(mail_scroll)
	mail_list = VBoxContainer.new()
	mail_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_list.add_theme_constant_override("separation", 5)
	mail_scroll.add_child(mail_list)
	var mail_detail_box := VBoxContainer.new()
	mail_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_detail_box.add_theme_constant_override("separation", 8)
	mail_content.add_child(mail_detail_box)
	mail_detail = RichTextLabel.new()
	mail_detail.bbcode_enabled = true
	mail_detail.scroll_active = true
	mail_detail.custom_minimum_size = Vector2(360, 300)
	mail_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if rubik_regular != null:
		mail_detail.add_theme_font_override("normal_font", rubik_regular)
		mail_detail.add_theme_font_override("bold_font", rubik_bold)
	mail_detail.add_theme_font_size_override("normal_font_size", 18)
	mail_detail.text = "Sélectionne un message pour lire son contenu."
	mail_detail_box.add_child(mail_detail)
	mail_pay_button = _make_tool_button("PAYER LA FACTURE", 18)
	mail_pay_button.custom_minimum_size = Vector2(0, 52)
	mail_pay_button.visible = false
	mail_pay_button.pressed.connect(_pay_selected_invoice)
	mail_detail_box.add_child(mail_pay_button)
	utility_panel = PanelContainer.new()
	utility_panel.anchor_left = 0.20
	utility_panel.anchor_top = 0.12
	utility_panel.anchor_right = 0.80
	utility_panel.anchor_bottom = 0.88
	utility_panel.visible = false
	utility_panel.add_theme_stylebox_override("panel", _utility_panel_style())
	layer.add_child(utility_panel)
	var utility_box := VBoxContainer.new()
	utility_box.add_theme_constant_override("separation", 8)
	utility_panel.add_child(utility_box)
	var utility_header := HBoxContainer.new()
	utility_box.add_child(utility_header)
	var utility_title := _make_label(24)
	utility_title.text = "Gestion des services urbains"
	utility_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	utility_title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		utility_title.add_theme_font_override("font", rubik_bold)
	utility_header.add_child(utility_title)
	var utility_close := _make_tool_button("Fermer", 18)
	utility_close.pressed.connect(_hide_utility_panel)
	utility_header.add_child(utility_close)
	utility_text = RichTextLabel.new()
	utility_text.bbcode_enabled = true
	utility_text.scroll_active = true
	utility_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if rubik_regular != null:
		utility_text.add_theme_font_override("normal_font", rubik_regular)
		utility_text.add_theme_font_override("bold_font", rubik_bold)
	utility_text.add_theme_font_size_override("normal_font_size", 17)
	utility_box.add_child(utility_text)
	_create_financial_history_interface(layer)
	_create_population_interface(layer)
	_update_mail_badge()


func _create_financial_history_interface(layer: CanvasLayer) -> void:
	history_panel = PanelContainer.new()
	history_panel.anchor_left = 0.22
	history_panel.anchor_top = 0.16
	history_panel.anchor_right = 0.78
	history_panel.anchor_bottom = 0.84
	history_panel.visible = false
	history_panel.add_theme_stylebox_override("panel", _utility_panel_style())
	layer.add_child(history_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	history_panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := _make_label(24)
	title.text = "Historique financier"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		title.add_theme_font_override("font", rubik_bold)
	header.add_child(title)
	var close_button := _make_tool_button("Fermer", 18)
	close_button.pressed.connect(_hide_financial_history)
	header.add_child(close_button)
	history_text = RichTextLabel.new()
	history_text.bbcode_enabled = true
	history_text.scroll_active = true
	history_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if rubik_regular != null:
		history_text.add_theme_font_override("normal_font", rubik_regular)
		history_text.add_theme_font_override("bold_font", rubik_bold)
	history_text.add_theme_font_size_override("normal_font_size", 17)
	box.add_child(history_text)


func _create_population_interface(layer: CanvasLayer) -> void:
	population_panel = PanelContainer.new()
	population_panel.anchor_left = 0.20
	population_panel.anchor_top = 0.12
	population_panel.anchor_right = 0.80
	population_panel.anchor_bottom = 0.88
	population_panel.visible = false
	population_panel.add_theme_stylebox_override("panel", _utility_panel_style())
	layer.add_child(population_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	population_panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := _make_label(24)
	title.text = "Habitants et services publics"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		title.add_theme_font_override("font", rubik_bold)
	header.add_child(title)
	var close_button := _make_tool_button("X", 18)
	close_button.tooltip_text = "Fermer"
	close_button.pressed.connect(_hide_population_panel)
	header.add_child(close_button)
	population_header = _make_label(20)
	population_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	population_header.add_theme_color_override("font_color", Color.BLACK)
	box.add_child(population_header)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	population_gauges = VBoxContainer.new()
	population_gauges.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	population_gauges.add_theme_constant_override("separation", 10)
	scroll.add_child(population_gauges)


func _utility_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.97)
	style.border_color = Color(0.72, 0.76, 0.80)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _make_mail_icon() -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var blue := Color(0.20, 0.38, 0.62)
	_icon_rect(img, 5, 11, 38, 28, blue)
	_icon_rect(img, 8, 14, 32, 22, Color(0.95, 0.97, 1.0))
	_icon_rect(img, 8, 14, 32, 3, blue)
	for index in range(13):
		_icon_rect(img, 10 + index, 17 + index, 2, 2, blue)
		_icon_rect(img, 36 - index, 17 + index, 2, 2, blue)
	return ImageTexture.create_from_image(img)


func _show_mail_panel() -> void:
	if menu_panel != null:
		menu_panel.visible = false
	if settings_panel != null:
		settings_panel.visible = false
	if utility_panel != null:
		utility_panel.visible = false
	if population_panel != null:
		population_panel.visible = false
	if history_panel != null:
		history_panel.visible = false
	mail_panel.visible = true
	_refresh_mail_list()


func _hide_mail_panel() -> void:
	mail_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = true


func _refresh_mail_list() -> void:
	if mail_list == null:
		return
	for child in mail_list.get_children():
		mail_list.remove_child(child)
		child.queue_free()
	var active_messages: Array = utility_services.active_messages()
	if active_messages.is_empty():
		var empty := _make_label(17)
		empty.text = "Aucun message pour le moment."
		empty.add_theme_color_override("font_color", Color.BLACK)
		mail_list.add_child(empty)
	for message in active_messages:
		var button := _make_tool_button("", 15)
		var prefix := "" if bool(message.get("read", false)) else "• "
		button.text = "%s%s\n%s\nJour %d - %s\n%s" % [prefix, message["subject"], message["sender"], int(message["day"]), Utilities.format_game_time(float(message["minute"])), message.get("preview", "")]
		button.pressed.connect(_select_mail_message.bind(str(message["id"])))
		mail_list.add_child(button)
	_update_mail_badge()


func _select_mail_message(id: String) -> void:
	selected_mail_id = id
	utility_services.mark_message_read(id)
	var invoice = utility_services.invoice_by_id(id)
	if invoice != null:
		_show_invoice_details(invoice)
	else:
		var message = utility_services.message_by_id(id)
		if message != null:
			mail_detail.text = "[b]%s[/b]\n\n%s\n\n%s" % [message["subject"], message["sender"], message.get("preview", "")]
		mail_pay_button.visible = false
	_refresh_mail_list()


func _show_invoice_details(invoice: Dictionary) -> void:
	if str(invoice.get("resource", "")) == "global":
		_show_global_invoice_details(invoice)
		return
	var resource: String = invoice["resource"]
	var details: Dictionary = invoice["details"]
	var lines: Array[String] = []
	lines.append("[b]FACTURE %s[/b]" % Utilities.RESOURCE_NAMES[resource].to_upper())
	lines.append("Expéditeur : %s" % invoice["sender"])
	lines.append("Période : Jour %d à 16:00" % int(invoice["day"]))
	lines.append("")
	for key in Utilities.RESOURCE_KEYS:
		lines.append("%s : %.2f %s" % [Utilities.RESOURCE_NAMES[key], float(details.get(key, 0.0)), Utilities.RESOURCE_UNITS[key]])
	lines.append("")
	lines.append("Consommation facturée : %.2f %s" % [float(invoice["consumption"]), Utilities.RESOURCE_UNITS[resource]])
	lines.append("Prix unitaire : %s/%s" % [Economy.format_exact(float(invoice["unit_price"])), Utilities.RESOURCE_UNITS[resource]])
	lines.append("Coût d'entretien : %s" % Economy.format_exact(float(invoice["maintenance"])))
	lines.append("[b]Total : %s (%s à payer)[/b]" % [Economy.format_exact(float(invoice["total"])), Economy.format_money(int(invoice["payment_amount"]))])
	if str(invoice["status"]) == "paid":
		lines.append("Statut : PAYÉE")
	else:
		lines.append("Statut : EN ATTENTE DE PAIEMENT")
	mail_detail.text = "\n".join(lines)
	mail_pay_button.visible = str(invoice["status"]) != "paid"
	mail_pay_button.text = "PAYER : %s" % Economy.format_money(int(invoice["payment_amount"]))


func _show_global_invoice_details(invoice: Dictionary) -> void:
	var lines: Array[String] = []
	lines.append("[b]FACTURE GLOBALE DES SERVICES PUBLICS[/b]")
	lines.append("Expéditeur : %s" % invoice["sender"])
	lines.append("Période : %s" % invoice.get("period", "Jour %d - 16:00" % int(invoice["day"])))
	lines.append("")
	var sections: Dictionary = invoice["sections"]
	for category in Utilities.SERVICE_CATEGORIES:
		var section: Dictionary = sections[category]
		lines.append("[b]%s[/b] - %d bâtiment(s)" % [Utilities.SERVICE_NAMES[category], int(section["count"])])
		lines.append("Fonctionnement : %s - Entretien : %s - Personnel : %s - Équipements : %s" % [Economy.format_exact(float(section["operating"])), Economy.format_exact(float(section["maintenance"])), Economy.format_exact(float(section["personnel"])), Economy.format_exact(float(section["equipment"]))])
		if category in Utilities.RESOURCE_KEYS:
			lines.append("Consommation : %.2f %s - Coût facturé : %s" % [float(invoice["details"].get(category, 0.0)), Utilities.RESOURCE_UNITS[category], Economy.format_exact(float(section["consumption_cost"]))])
			if float(invoice.get("imported_consumption", {}).get(category, 0.0)) > 0.01:
				lines.append("Dont importé déjà payé : %.2f %s" % [float(invoice["imported_consumption"].get(category, 0.0)), Utilities.RESOURCE_UNITS[category]])
		lines.append("Total de la catégorie : %s" % Economy.format_exact(float(section["total"])))
		lines.append("")
	if float(invoice.get("other_daily_cost", 0.0)) > 0.01:
		lines.append("Aménagement, résidences et commerces : %s" % Economy.format_exact(float(invoice["other_daily_cost"])))
	if float(invoice.get("commercial_goods_cost", 0.0)) > 0.01:
		lines.append("Coût des marchandises vendues : %s" % Economy.format_exact(float(invoice["commercial_goods_cost"])))
	lines.append("Frais fixes : %s" % Economy.format_exact(Utilities.FIXED_INVOICE_FEE))
	lines.append("[b]TOTAL DES CHARGES QUOTIDIENNES : %s (%s à payer)[/b]" % [Economy.format_exact(float(invoice["total"])), Economy.format_money(int(invoice["payment_amount"]))])
	if str(invoice["status"]) == "paid":
		lines.append("Statut : PAYÉE")
	else:
		lines.append("Statut : EN ATTENTE DE PAIEMENT")
	mail_detail.text = "\n".join(lines)
	mail_pay_button.visible = str(invoice["status"]) != "paid"
	mail_pay_button.text = "PAYER : %s" % Economy.format_money(int(invoice["payment_amount"]))


func _pay_selected_invoice() -> void:
	if selected_mail_id.is_empty():
		return
	var result: Dictionary = utility_services.pay_invoice(selected_mail_id, argent, utility_services.day, utility_services.minute)
	match str(result.get("reason", "")):
		"already_paid":
			_message("Cette facture est déjà payée.")
			return
		"insufficient":
			_message("Solde insuffisant : il manque %s. La facture reste dans la boîte mail." % Economy.format_money(maxi(0, int(result.get("amount", 0)) - argent)))
			return
		"missing":
			_message("Facture introuvable.")
			return
	argent = int(result["argent"])
	_message("Facture payée : -%s." % Economy.format_money(int(result["amount"])))
	var invoice = utility_services.invoice_by_id(selected_mail_id)
	if invoice != null:
		_show_invoice_details(invoice)
	_update_stats()
	_refresh_mail_list()


func _update_mail_badge() -> void:
	if mail_badge == null:
		return
	var count := utility_services.unread_count()
	mail_badge.text = str(count) if count > 0 else ""
	mail_badge.visible = count > 0
	if mail_button != null:
		mail_button.tooltip_text = "Boîte mail - %d message(s) non lu(s)" % count


func _show_financial_history() -> void:
	if menu_panel != null:
		menu_panel.visible = false
	if settings_panel != null:
		settings_panel.visible = false
	if mail_panel != null:
		mail_panel.visible = false
	if utility_panel != null:
		utility_panel.visible = false
	if population_panel != null:
		population_panel.visible = false
	history_panel.visible = true
	_refresh_financial_history()


func _hide_financial_history() -> void:
	history_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = true


func _refresh_financial_history() -> void:
	if history_text == null:
		return
	if utility_services.payment_history.is_empty():
		history_text.text = "Aucun paiement enregistré pour le moment."
		return
	var lines: Array[String] = []
	for index in range(utility_services.payment_history.size() - 1, -1, -1):
		var entry: Dictionary = utility_services.payment_history[index]
		lines.append("[b]%s[/b] - %s" % [entry["service"], Economy.format_money(int(entry["amount"]))])
		lines.append("Facturation : Jour %d à %s" % [int(entry["invoice_day"]), Utilities.format_game_time(float(entry["invoice_minute"]))])
		lines.append("Paiement : Jour %d à %s" % [int(entry["payment_day"]), Utilities.format_game_time(float(entry["payment_minute"]))])
		lines.append("Période : %s" % entry["period"])
		var sections: Dictionary = entry.get("sections", {})
		for category in Utilities.SERVICE_CATEGORIES:
			if sections.has(category):
				lines.append("• %s : %s" % [Utilities.SERVICE_NAMES[category], Economy.format_exact(float(sections[category].get("total", 0.0)))])
		if float(entry.get("commercial_goods_cost", 0.0)) > 0.01:
			lines.append("• Coût des marchandises : %s" % Economy.format_exact(float(entry["commercial_goods_cost"])))
		lines.append("")
	history_text.text = "\n".join(lines)


func _show_population_panel() -> void:
	if menu_panel != null:
		menu_panel.visible = false
	if settings_panel != null:
		settings_panel.visible = false
	if mail_panel != null:
		mail_panel.visible = false
	if utility_panel != null:
		utility_panel.visible = false
	if history_panel != null:
		history_panel.visible = false
	population_panel.visible = true
	_refresh_population_panel()


func _hide_population_panel() -> void:
	population_panel.visible = false


func _population_service_icon(category: String) -> String:
	match category:
		"electricity":
			return "centrale_electrique"
		"water":
			return "chateau_eau"
		"gas":
			return "station_compression_gaz"
		"pompiers":
			return "caserne_pompiers"
		"police":
			return "commissariat_police"
		"sante":
			return "clinique"
		"education":
			return "ecole_primaire"
	return "services_publics"


func _happiness_state() -> String:
	if bonheur >= 80:
		return "Très joyeux"
	if bonheur >= 60:
		return "Moyennement joyeux"
	return "Mécontents"


func _format_service_quantity(value: float) -> String:
	if is_equal_approx(value, round(value)):
		return str(int(round(value)))
	return "%.2f" % value


func _refresh_population_panel() -> void:
	if population_gauges == null:
		return
	for child in population_gauges.get_children():
		population_gauges.remove_child(child)
		child.queue_free()
	var report: Dictionary = utility_services.calculate_report(buildings, DEFS, population, level)
	var state := _happiness_state()
	population_header.text = "Bonheur des habitants : %d %% - %s" % [bonheur, state]
	var header_color := Color(0.20, 0.65, 0.25)
	if bonheur < 80:
		header_color = Color(0.90, 0.55, 0.10)
	if bonheur < 60:
		header_color = Color(0.85, 0.15, 0.15)
	population_header.add_theme_color_override("font_color", header_color)
	var residential_capacity := _residential_capacity()
	var free_places := maxi(0, residential_capacity - population)
	var occupancy := 0.0 if residential_capacity <= 0 else float(population) / float(residential_capacity) * 100.0
	var service_coverage := _growth_service_coverage(report)
	var growth_preview := Population.calculate_growth(population_change_progress, 0.0, free_places, bonheur, service_coverage, _residential_building_count(), population)
	var next_arrival := float(growth_preview["next_arrival_minutes"])
	var diagnostic_lines := [
		"DIAGNOSTIC DE CROISSANCE",
		"Population : %d - Capacité résidentielle : %d - Places libres : %d - Occupation : %.0f %%" % [population, residential_capacity, free_places, occupancy],
		"Bonheur : %d %% - Couverture des services : %.0f %%" % [bonheur, service_coverage * 100.0],
		"Croissance théorique : %.2f arrivées/heure de jeu - Progression : %.0f %%" % [float(growth_preview["rate"]) * 60.0, float(growth_preview["progress"]) * 100.0],
		"Croissance réelle : %d arrivée(s) récente(s)" % population_arrivals_recent,
		"Prochaine arrivée : %s" % (Construction.format_minutes(next_arrival) if next_arrival >= 0.0 else "non planifiée"),
		"État : %s - %s" % [growth_preview["state"], growth_preview["reason"]]
	]
	for line in diagnostic_lines:
		var diagnostic_label := _make_label(16)
		diagnostic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		diagnostic_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		diagnostic_label.add_theme_color_override("font_color", Color.BLACK)
		diagnostic_label.text = line
		population_gauges.add_child(diagnostic_label)
	var active_count := 0
	for category in Utilities.SERVICE_CATEGORIES:
		var coverage: Dictionary = report["coverage"][category]
		if not bool(coverage["active"]):
			continue
		active_count += 1
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		row.add_child(top)
		var icon := TextureRect.new()
		icon.texture = _icon_for(_population_service_icon(category))
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		top.add_child(icon)
		var name_label := _make_label(18)
		name_label.text = Utilities.SERVICE_NAMES[category]
		name_label.add_theme_color_override("font_color", Color.BLACK)
		top.add_child(name_label)
		var gauge := ProgressBar.new()
		gauge.max_value = 100.0
		gauge.value = float(coverage["ratio"]) * 100.0
		gauge.show_percentage = false
		gauge.custom_minimum_size = Vector2(150, 20)
		gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.20, 0.65, 0.25) if float(coverage["ratio"]) >= 1.0 else Color(0.85, 0.15, 0.15)
		fill.set_corner_radius_all(4)
		gauge.add_theme_stylebox_override("fill", fill)
		top.add_child(gauge)
		row.add_child(top)
		var values := _make_label(16)
		values.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		values.add_theme_color_override("font_color", Color.BLACK)
		values.text = "%s / %s %s" % [_format_service_quantity(float(coverage["capacity"])), _format_service_quantity(float(coverage["need"])), coverage["unit"]]
		row.add_child(values)
		if float(coverage["deficit"]) > 0.01:
			var recommendation := _make_label(16)
			recommendation.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			recommendation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			recommendation.add_theme_color_override("font_color", Color(0.85, 0.15, 0.15))
			recommendation.text = Utilities.recommendation_for_service(report, category, level, DEFS)
			row.add_child(recommendation)
		population_gauges.add_child(row)
	if not transport_system.stops.is_empty():
		active_count += 1
		var transport_coverage: Dictionary = transport_system.coverage(population, _transport_stop_population())
		var recommendation: Dictionary = transport_system.recommendation(population, _transport_activity_count())
		var transport_row := VBoxContainer.new()
		transport_row.add_theme_constant_override("separation", 3)
		var transport_top := HBoxContainer.new()
		transport_top.add_theme_constant_override("separation", 6)
		transport_row.add_child(transport_top)
		var transport_icon := TextureRect.new()
		transport_icon.texture = _icon_for("bus_stop_shelter")
		transport_icon.custom_minimum_size = Vector2(32, 32)
		transport_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		transport_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		transport_top.add_child(transport_icon)
		var transport_name := _make_label(18)
		transport_name.text = "Transports en commun"
		transport_name.add_theme_color_override("font_color", Color.BLACK)
		transport_top.add_child(transport_name)
		var transport_gauge := ProgressBar.new()
		transport_gauge.max_value = 100.0
		transport_gauge.value = float(transport_coverage["ratio"]) * 100.0
		transport_gauge.show_percentage = false
		transport_gauge.custom_minimum_size = Vector2(150, 20)
		transport_gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var transport_fill := StyleBoxFlat.new()
		transport_fill.bg_color = Color(0.20, 0.65, 0.25) if float(transport_coverage["ratio"]) >= 1.0 else Color(0.85, 0.15, 0.15)
		transport_fill.set_corner_radius_all(4)
		transport_gauge.add_theme_stylebox_override("fill", transport_fill)
		transport_top.add_child(transport_gauge)
		transport_row.add_child(transport_top)
		var transport_values := _make_label(16)
		transport_values.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		transport_values.add_theme_color_override("font_color", Color.BLACK)
		transport_values.text = "%d bus - %d recommandés - %d manquants" % [int(recommendation["available"]), int(recommendation["recommended"]), int(recommendation["missing"])]
		transport_row.add_child(transport_values)
		population_gauges.add_child(transport_row)
	if active_count == 0:
		var empty := _make_label(17)
		empty.text = "Aucun service n'est nécessaire pour le moment."
		empty.add_theme_color_override("font_color", Color.BLACK)
		population_gauges.add_child(empty)


func _show_utility_panel() -> void:
	if menu_panel != null:
		menu_panel.visible = false
	if settings_panel != null:
		settings_panel.visible = false
	if mail_panel != null:
		mail_panel.visible = false
	if population_panel != null:
		population_panel.visible = false
	if history_panel != null:
		history_panel.visible = false
	utility_panel.visible = true
	_refresh_utility_panel()


func _hide_utility_panel() -> void:
	utility_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = true


func _refresh_utility_panel() -> void:
	if utility_text == null:
		return
	var report: Dictionary = utility_services.calculate_report(buildings, DEFS, population, level)
	var lines: Array[String] = []
	lines.append("[b]Jour %d - %s[/b]" % [utility_services.day, Utilities.format_game_time(utility_services.minute)])
	lines.append("")
	for category in Utilities.SERVICE_CATEGORIES:
		var bucket: Dictionary = report["costs"][category]
		var coverage: Dictionary = report["coverage"][category]
		var color := "#35a853"
		if float(coverage["ratio"]) < 1.0:
			color = "#e69500" if float(coverage["ratio"]) >= 0.75 else "#d83535"
		lines.append("[color=%s][b]%s : %s - %d bâtiment(s)[/b][/color]" % [color, Utilities.SERVICE_NAMES[category], "SUFFISANT" if float(coverage["ratio"]) >= 1.0 else "INSUFFISANT", int(bucket["count"])])
		lines.append("Fonctionnement : %s - Entretien : %s - Personnel : %s - Équipements : %s" % [Economy.format_exact(float(bucket["operating"])), Economy.format_exact(float(bucket["maintenance"])), Economy.format_exact(float(bucket["personnel"])), Economy.format_exact(float(bucket["equipment"]))])
		if category in Utilities.RESOURCE_KEYS:
			lines.append("Production : %.2f %s/jour - Approvisionnement : %.2f %s/jour" % [float(report["production"][category]), Utilities.RESOURCE_UNITS[category], float(report["supply"][category]), Utilities.RESOURCE_UNITS[category]])
			lines.append("Consommation : %.2f %s/jour - Disponible : %.2f %s - Stock : %.2f %s" % [float(report["consumption"][category]), Utilities.RESOURCE_UNITS[category], float(utility_services.available[category]), Utilities.RESOURCE_UNITS[category], float(report["storage"][category]), Utilities.RESOURCE_UNITS[category]])
			lines.append("Capacité disponible : %.2f %s/jour - Manquant : %.2f %s/jour" % [utility_services.effective_supply(report, category), Utilities.RESOURCE_UNITS[category], float(coverage["deficit"]), Utilities.RESOURCE_UNITS[category]])
		else:
			lines.append("Couverture : %s / %s %s - Déficit : %s %s" % [_format_service_quantity(float(coverage["capacity"])), _format_service_quantity(float(coverage["need"])), coverage["unit"], _format_service_quantity(float(coverage["deficit"])), coverage["unit"]])
		lines.append("Coût quotidien estimé : %s" % Economy.format_exact(float(bucket["total"])))
		var infrastructure_count := 0
		for item in report["infrastructures"]:
			if item["category"] != category:
				continue
			infrastructure_count += 1
			var state := "en service" if float(coverage["ratio"]) >= 1.0 else "capacité limitée"
			lines.append("• %s - %s, charges %s/jour" % [item["name"], state, Economy.format_exact(float(item["cost_total"]))])
		if infrastructure_count == 0:
			lines.append("• Aucune infrastructure")
		lines.append("")
	utility_text.text = "\n".join(lines)


func _update_utility_services(delta: float) -> void:
	var report: Dictionary = utility_services.calculate_report(buildings, DEFS, population, level)
	current_utility_report = report
	var events: Array = utility_services.advance_time(delta, report)
	_update_exchange_automatic(delta)
	_update_constructions()
	utility_services.update_shortage(report)
	for invoice in events:
		var invoice_name := "globale des services publics" if str(invoice["resource"]) == "global" else str(Utilities.RESOURCE_NAMES[invoice["resource"]])
		_push_notification("Nouvelle facture %s dans la boîte mail." % invoice_name, 5.0)
	if not events.is_empty() and mail_panel != null and mail_panel.visible:
		_refresh_mail_list()
	for category in Utilities.SERVICE_CATEGORIES:
		var cooldown := maxf(0.0, float(utility_alert_cooldown.get(category, 0.0)) - delta)
		var coverage: Dictionary = report["coverage"][category]
		if bool(coverage["active"]) and float(coverage["ratio"]) < 0.75 and cooldown <= 0.0:
			_push_notification("Service %s insuffisant : construis une capacité supplémentaire." % Utilities.SERVICE_NAMES[category], 5.0)
			cooldown = 30.0
		utility_alert_cooldown[category] = cooldown
	_update_utility_happiness(delta, report)
	_animate_utilities(delta)
	utility_refresh_timer += delta
	if utility_refresh_timer >= 0.5:
		utility_refresh_timer = 0.0
		if utility_panel != null and utility_panel.visible:
			_refresh_utility_panel()
		if population_panel != null and population_panel.visible:
			_refresh_population_panel()
		if info_panel != null and info_panel.visible and buildings.has(info_cell):
			if buildings[info_cell]["type"] == "mairie":
				_open_public_services_info()
			else:
				_update_building_charges_info(buildings[info_cell], DEFS[buildings[info_cell]["type"]])
		if build_info_panel != null and build_info_panel.visible and build_info_placed_mode and (buildings.has(build_info_placed_cell) or rivers.has(build_info_placed_cell)):
			_refresh_placed_info(report)
	if clock_label != null:
		clock_label.text = Utilities.format_game_time(utility_services.minute)
	_update_mail_badge()
	_update_stats()


func _update_utility_happiness(delta: float, report: Dictionary) -> void:
	var target := clampf(float(report["happiness"]) + fiscal_system.happiness_modifier(), 0.0, 100.0)
	var difference := target - float(bonheur)
	var max_change := maxf(0.5, delta * 4.0)
	if absf(difference) <= max_change:
		bonheur = int(round(target))
	elif difference > 0.0:
		bonheur += int(maxf(1.0, ceil(max_change)))
	else:
		bonheur -= int(maxf(1.0, ceil(max_change)))
	bonheur = clampi(bonheur, 0, 100)


func _animate_utilities(delta: float) -> void:
	if not utilities_animation_enabled or not performance_effects_enabled:
		return
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind: String = b["type"]
		if not DEFS.has(kind) or not bool(DEFS[kind].get("animated", false)):
			continue
		var node: Node3D = b["node"]
		if node == null or not is_instance_valid(node) or not node.has_meta("wind_rotor"):
			continue
		var rotor := node.get_meta("wind_rotor") as Node3D
		if rotor != null and is_instance_valid(rotor):
			rotor.rotation.z += delta * 0.45 * float(DEFS[kind].get("efficiency", 1.0))


func _set_utilities_animation(enabled: bool) -> void:
	utilities_animation_enabled = enabled


func _layout_top_bar() -> void:
	if top_bar == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var bar_height := clampf(viewport_size.y * 0.105, 64.0, 76.0)
	top_bar.offset_left = 8.0
	top_bar.offset_right = -8.0
	top_bar.offset_top = 8.0
	top_bar.offset_bottom = 8.0 + bar_height


func _make_cadre(title: String, with_small: bool, icon: Texture2D = null) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.border_color = Color(0.82, 0.84, 0.88)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	if icon != null:
		var icon_rect := TextureRect.new()
		icon_rect.texture = icon
		icon_rect.custom_minimum_size = Vector2(28, 28)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon_rect)
	var text_container: Container = VBoxContainer.new()
	if not title.is_empty() and not with_small:
		text_container = HBoxContainer.new()
	text_container.add_theme_constant_override("separation", 4 if text_container is HBoxContainer else 1)
	text_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text_container)
	if not title.is_empty():
		var title_label := _make_label(16)
		title_label.text = title
		title_label.add_theme_color_override("font_color", Color.BLACK)
		if rubik_bold != null:
			title_label.add_theme_font_override("font", rubik_bold)
		text_container.add_child(title_label)
	var value_label := _make_label(22)
	value_label.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		value_label.add_theme_font_override("font", rubik_bold)
	text_container.add_child(value_label)
	var small_label: Label = null
	if with_small:
		small_label = _make_label(16)
		small_label.add_theme_color_override("font_color", Color.BLACK)
		if rubik_bold != null:
			small_label.add_theme_font_override("font", rubik_bold)
		text_container.add_child(small_label)
	return {"panel": panel, "value": value_label, "small": small_label}


func _make_tool_button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	if rubik_medium != null:
		button.add_theme_font_override("font", rubik_medium)
	return button


func _make_menu_tab(text: String) -> Button:
	var button := _make_tool_button(text, 20)
	if rubik_semibold != null:
		button.add_theme_font_override("font", rubik_semibold)
	button.custom_minimum_size = Vector2(180, 88)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_menu_button(button)
	return button


func _style_menu_button(button: Button, selected: bool = false) -> void:
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 28)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, Color.BLACK)
	button.add_theme_color_override("font_disabled_color", Color(0.45, 0.45, 0.45))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.90, 0.95, 1.0) if selected else Color.WHITE
	normal.border_color = Color(0.25, 0.45, 0.75) if selected else Color(0.82, 0.84, 0.86)
	normal.set_border_width_all(1)
	normal.border_width_left = 4 if selected else 1
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 8.0
	normal.content_margin_right = 8.0
	normal.content_margin_top = 5.0
	normal.content_margin_bottom = 5.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.84, 0.91, 1.0) if selected else Color(0.94, 0.96, 0.98)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.78, 0.87, 1.0) if selected else Color(0.88, 0.92, 0.96)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", pressed)


func _refresh_category_buttons() -> void:
	for key in category_buttons:
		_style_menu_button(category_buttons[key], str(key) == current_category)


func _category_icon_kind(category: String) -> String:
	match category:
		"voirie":
			return "route"
		"service":
			return "parc"
		"services_publics":
			return "services_publics"
		"habitation":
			return "petite_maison_classique"
		"commodites":
			return "commodites"
		"proximite":
			return "epicerie"
		"commercial":
			return "centre_commercial"
		"entreprise":
			return "bureau"
		"usine":
			return "usine"
		"gouvernement":
			return "mairie"
		"residences":
			return "residence_traditionnelle"
		"amenagement":
			return "urban_000"
		"cote":
			return "peche_petit"
	return "commodites"


func _urban_group_icon_kind(group: String) -> String:
	if group == "transport":
		return "bus_stop_shelter"
	for row in UrbanContent.def_urban():
		if str(row["group"]) == group:
			return str(row["key"])
	return "urban_000"


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	if rubik_regular != null:
		label.add_theme_font_override("font", rubik_regular)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _create_build_info_panel(layer: CanvasLayer) -> void:
	build_info_panel = PanelContainer.new()
	build_info_panel.anchor_left = 0.22
	build_info_panel.anchor_top = 0.18
	build_info_panel.anchor_right = 0.78
	build_info_panel.anchor_bottom = 0.82
	build_info_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(1.0, 1.0, 1.0, 0.97)
	panel_style.border_color = Color(0.75, 0.78, 0.82)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(7)
	panel_style.content_margin_left = 14.0
	panel_style.content_margin_right = 14.0
	panel_style.content_margin_top = 12.0
	panel_style.content_margin_bottom = 12.0
	build_info_panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(build_info_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	build_info_panel.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	build_info_icon = TextureRect.new()
	build_info_icon.custom_minimum_size = Vector2(96, 96)
	build_info_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	build_info_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(build_info_icon)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 4)
	header.add_child(title_box)
	build_info_title = _make_label(26)
	build_info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	build_info_title.add_theme_color_override("font_color", Color.BLACK)
	if rubik_bold != null:
		build_info_title.add_theme_font_override("font", rubik_bold)
	title_box.add_child(build_info_title)
	build_info_details = _make_label(18)
	build_info_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	build_info_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_info_details.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	build_info_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	build_info_details.add_theme_color_override("font_color", Color.BLACK)
	if rubik_medium != null:
		build_info_details.add_theme_font_override("font", rubik_medium)
	var details_scroll := ScrollContainer.new()
	details_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	title_box.add_child(details_scroll)
	details_scroll.add_child(build_info_details)
	var actions := HBoxContainer.new()
	actions.size_flags_vertical = Control.SIZE_SHRINK_END
	actions.add_theme_constant_override("separation", 10)
	box.add_child(actions)
	var place_button := _make_tool_button("PLACER", 20)
	build_info_action_button = place_button
	place_button.custom_minimum_size = Vector2(0, 56)
	place_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var green := StyleBoxFlat.new()
	green.bg_color = Color(0.12, 0.55, 0.25)
	green.set_corner_radius_all(5)
	var green_hover := green.duplicate() as StyleBoxFlat
	green_hover.bg_color = Color(0.18, 0.68, 0.32)
	var green_pressed := green.duplicate() as StyleBoxFlat
	green_pressed.bg_color = Color(0.08, 0.42, 0.18)
	place_button.add_theme_stylebox_override("normal", green)
	place_button.add_theme_stylebox_override("hover", green_hover)
	place_button.add_theme_stylebox_override("pressed", green_pressed)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		place_button.add_theme_color_override(color_name, Color.WHITE)
	if rubik_bold != null:
		place_button.add_theme_font_override("font", rubik_bold)
	place_button.pressed.connect(_on_build_info_action_pressed)
	actions.add_child(place_button)
	var return_button := _make_tool_button("RETOUR", 18)
	build_info_return_button = return_button
	return_button.custom_minimum_size = Vector2(0, 56)
	return_button.flat = true
	return_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	return_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	return_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	return_button.add_theme_color_override("font_color", Color.BLACK)
	return_button.add_theme_color_override("font_hover_color", Color.BLACK)
	return_button.add_theme_color_override("font_pressed_color", Color.BLACK)
	return_button.pressed.connect(_close_build_info)
	actions.add_child(return_button)


func _show_build_info(kind: String) -> void:
	if not DEFS.has(kind) or level < int(DEFS[kind]["unlock"]):
		return
	if DEFS[kind]["cat"] == "habitation" and not DEFS[kind].get("collective_residence", false):
		_tutorial_action("house")
	build_info_kind = kind
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	if build_info_action_button != null:
		build_info_action_button.visible = true
		build_info_action_button.text = "PLACER"
	if build_info_return_button != null:
		build_info_return_button.text = "RETOUR"
	if info_panel != null:
		info_panel.visible = false
	mode = "explorer"
	_clear_ghost()
	_clear_demolish_hover()
	build_info_title.text = DEFS[kind]["name"]
	build_info_icon.texture = _icon_for(kind)
	build_info_details.text = _build_info_text(kind)
	if menu_panel != null:
		menu_panel.visible = true
	build_info_panel.visible = true
	_update_road_controls()


func _on_build_info_action_pressed() -> void:
	if not build_info_bus_id.is_empty():
		_close_build_info()
		_show_transport_panel()
		return
	if not build_info_placed_mode:
		_confirm_build_placement()
		return
	if rivers.has(build_info_placed_cell) or not buildings.has(build_info_placed_cell):
		return
	var cell := build_info_placed_cell
	var kind := str(buildings[cell]["type"])
	_close_build_info()
	info_cell = cell
	if _is_road_type(kind):
		_enter_road_edit_mode(cell)
	elif kind == "mairie":
		_open_public_services_info()
	else:
		_open_building_info(cell)


func _open_bus_info(bus_id: String) -> void:
	if not transport_system.buses.has(bus_id):
		return
	build_info_placed_mode = true
	build_info_bus_id = bus_id
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_kind = ""
	info_cell = Vector2i(-1, -1)
	mode = "explorer"
	_clear_ghost()
	_clear_demolish_hover()
	if info_panel != null:
		info_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = false
	build_info_title.text = str(transport_system.buses[bus_id]["name"])
	build_info_icon.texture = _icon_for("bus_stop_shelter")
	if build_info_action_button != null:
		build_info_action_button.visible = true
		build_info_action_button.text = "GESTION"
	if build_info_return_button != null:
		build_info_return_button.text = "FERMER"
	_refresh_placed_info()
	build_info_panel.visible = true
	_update_road_controls()


func _open_placed_info(cell: Vector2i, report_override: Dictionary = {}) -> void:
	var river_mode := rivers.has(cell)
	if not river_mode and not buildings.has(cell):
		return
	if not river_mode:
		var selected_kind := str(buildings[cell]["type"])
		if DEFS.has(selected_kind) and bool(DEFS[selected_kind].get("exchange_center", false)):
			build_info_placed_mode = false
			_show_exchange_panel()
			return
	build_info_placed_mode = true
	build_info_placed_cell = cell
	build_info_kind = ""
	info_cell = cell
	mode = "explorer"
	_clear_ghost()
	_clear_demolish_hover()
	if info_panel != null:
		info_panel.visible = false
	if menu_panel != null:
		menu_panel.visible = false
	if river_mode:
		build_info_title.text = "Rivière"
		build_info_icon.texture = _icon_for("riviere")
		if build_info_action_button != null:
			build_info_action_button.visible = false
	else:
		var b: Dictionary = buildings[cell]
		var kind := str(b["type"])
		build_info_title.text = building_display_name(kind, int(b.get("level", 1)))
		build_info_icon.texture = _icon_for(kind)
		if build_info_action_button != null:
			build_info_action_button.visible = true
			if _is_road_type(kind):
				build_info_action_button.text = "MODIFIER LA VOIRIE"
			elif kind == "mairie":
				build_info_action_button.text = "TABLEAU DE BORD"
			else:
				build_info_action_button.text = "GESTION"
	if build_info_return_button != null:
		build_info_return_button.text = "FERMER"
	_refresh_placed_info(report_override)
	build_info_panel.visible = true
	_update_road_controls()


func _refresh_placed_info(report_override: Dictionary = {}) -> void:
	if not build_info_placed_mode:
		return
	if not build_info_bus_id.is_empty():
		if transport_system.buses.has(build_info_bus_id):
			build_info_details.text = _bus_info_text(build_info_bus_id)
		return
	if not buildings.has(build_info_placed_cell) and not rivers.has(build_info_placed_cell):
		return
	build_info_details.text = _placed_info_text(build_info_placed_cell, report_override)


func _placed_info_text(cell: Vector2i, report_override: Dictionary = {}) -> String:
	if rivers.has(cell):
		return _river_info_text(cell, report_override)
	if not buildings.has(cell):
		return ""
	var b: Dictionary = buildings[cell]
	var kind := str(b["type"])
	if not DEFS.has(kind):
		return ""
	var def: Dictionary = DEFS[kind]
	if def.get("transport_model", false):
		return _transport_building_info_text(cell, b)
	var category_key := str(def.get("menu_cat", def.get("cat", "")))
	var category_name := str(CAT_NAMES.get(category_key, category_key))
	return BuildingInfo.text_for_building(cell, b, buildings, DEFS, utility_services, population, bonheur, level, _current_game_minute(), category_name, report_override, fiscal_system)


func _transport_building_info_text(cell: Vector2i, b: Dictionary) -> String:
	var kind := str(b["type"])
	var def: Dictionary = DEFS[kind]
	var id := str(b.get("transport_id", ""))
	var role := str(def.get("transport_role", ""))
	var lines: Array[String] = []
	lines.append("Catégorie : Transports en commun")
	lines.append("Emprise : %d × %d cases" % [_size_x(def), _size_z(def)])
	if role == "stop":
		if not transport_system.stops.has(id):
			transport_system.sync_buildings(buildings, DEFS)
		var stop: Dictionary = transport_system.stops.get(id, {})
		var serving: Array = []
		var bus_count := 0
		var frequency_total := 0.0
		for line in transport_system.lines.values():
			if not line["stops"].has(id):
				continue
			serving.append(str(line["name"]))
			if bool(line.get("active", false)) and bool(line.get("route_valid", false)):
				bus_count += line["bus_ids"].size()
				frequency_total += float(line.get("frequency", 10.0))
		lines.append("Nom : %s" % str(stop.get("name", def["name"])))
		lines.append("Numéro d'arrêt : %d" % int(stop.get("number", 0)))
		lines.append("Lignes : %s" % (", ".join(serving) if not serving.is_empty() else "pas encore relié au réseau"))
		lines.append("Bus qui passent : %d" % bus_count)
		var average_frequency := frequency_total / maxf(1.0, float(serving.size()))
		lines.append("Fréquence moyenne : %s" % ("%.1f min" % average_frequency if frequency_total > 0.0 else "non applicable"))
		lines.append("Prochain passage estimé : %s" % ("%.1f min" % (average_frequency * 0.5) if frequency_total > 0.0 else "non applicable"))
		lines.append("Passagers en attente : %d" % int(stop.get("waiting", 0)))
		lines.append("Passagers transportés aujourd'hui : %d" % int(stop.get("daily_passengers", 0)))
		lines.append("Fréquentation : %s" % ("élevée" if int(stop.get("daily_passengers", 0)) > 20 else "modérée" if int(stop.get("daily_passengers", 0)) > 5 else "faible"))
		lines.append("État : %s" % ("en service" if frequency_total > 0.0 else "non relié"))
	else:
		if not transport_system.depots.has(id):
			transport_system.sync_buildings(buildings, DEFS)
		var depot: Dictionary = transport_system.depots.get(id, {})
		var stored := 0
		for bus in transport_system.buses.values():
			if str(bus.get("status", "")) == "depot":
				stored += 1
		var finance: Dictionary = transport_system.finance()
		lines.append("Nom : %s" % str(depot.get("name", def["name"])))
		lines.append("Capacité maximale du dépôt : %d bus" % int(depot.get("capacity", 0)))
		lines.append("Bus stockés : %d - En circulation : %d - En maintenance : %d" % [stored, transport_system.circulating_bus_count(), transport_system.maintenance_bus_count()])
		lines.append("Places de stationnement disponibles : %d" % maxi(0, int(depot.get("capacity", 0)) - transport_system.fleet_count()))
		lines.append("Capacité totale de la flotte : %d bus" % transport_system.depot_capacity())
		lines.append("Charges journalières : %s" % Economy.format_exact(float(finance["total_cost"])))
		lines.append("Coûts d'entretien : %s" % Economy.format_exact(float(finance["maintenance"])))
		lines.append("État général : %s" % ("opérationnel" if not transport_system.depots.is_empty() else "indisponible"))
	return "\n".join(lines)


func _bus_info_text(bus_id: String) -> String:
	if not transport_system.buses.has(bus_id):
		return ""
	var bus: Dictionary = transport_system.buses[bus_id]
	var model: Dictionary = TransportContent.bus_model(str(bus["model"]))
	var line_name := "non affecté"
	if transport_system.lines.has(str(bus.get("line_id", ""))):
		line_name = str(transport_system.lines[bus["line_id"]]["name"])
	var status := str(bus.get("status", "depot"))
	var status_text := "au dépôt" if status == "depot" else "en maintenance" if status == "maintenance" else "en circulation"
	var next_stop := "aucun - véhicule au dépôt"
	var eta := 0.0
	var agent := _transport_bus_agent(bus_id)
	if not agent.is_empty() and not agent.get("route", []).is_empty():
		var route: Array = agent["route"]
		var segment_seconds := _traffic_segment_length(agent["from"], agent["to"]) / maxf(0.2, float(agent["cruise_speed"]))
		for offset in range(1, route.size() + 1):
			var route_index := (int(agent["route_index"]) + offset) % route.size()
			for stop_id in agent.get("route_stop_indices", {}):
				if int(agent["route_stop_indices"][stop_id]) == route_index and transport_system.stops.has(stop_id):
					next_stop = str(transport_system.stops[stop_id]["name"])
					eta = maxf(0.0, (float(offset) - float(agent["progress"])) * segment_seconds * Construction.GAME_MINUTES_PER_REAL_SECOND)
					break
			if next_stop != "aucun - véhicule au dépôt":
				break
	var daily_cost := float(model["operating_cost"]) + float(model["maintenance_cost"]) + float(model["personnel_cost"])
	if status == "circulation":
		daily_cost += float(model["energy_cost"])
	var lines: Array[String] = []
	lines.append("Identification : %s" % bus_id)
	lines.append("Modèle : %s" % str(model["name"]))
	lines.append("Ligne affectée : %s" % line_name)
	lines.append("État : %s" % status_text.to_upper())
	lines.append("Capacité maximale : %d passagers" % int(bus["capacity"]))
	lines.append("Passagers à bord : %d - Places disponibles : %d" % [int(bus["passengers"]), maxi(0, int(bus["capacity"]) - int(bus["passengers"]))])
	lines.append("Prochain arrêt : %s" % next_stop)
	lines.append("Temps estimé avant le prochain arrêt : %.1f min" % eta)
	lines.append("Rotations effectuées : %d - Distance parcourue : %.1f" % [int(bus.get("rotations", 0)), float(bus.get("distance", 0.0))])
	lines.append("Maintenance : %d %%" % int(bus.get("maintenance", 100.0)))
	lines.append("Charges journalières associées : %s" % Economy.format_exact(daily_cost))
	return "\n".join(lines)


func _river_info_text(cell: Vector2i, report_override: Dictionary = {}) -> String:
	if not rivers.has(cell):
		return ""
	var river: Dictionary = rivers[cell]
	var pseudo_building := {
		"type": "riviere", "level": 1, "progress": 0.0, "pending": 0, "coin": null,
		"construction_start": _current_game_minute(), "construction_duration": 0.0,
		"construction_complete": true, "construction_notified": true, "bridge": false
	}
	var report: Dictionary = report_override
	if report.is_empty():
		report = utility_services.calculate_report(buildings, DEFS, population, level)
	var text := BuildingInfo.text_for_building(cell, pseudo_building, buildings, DEFS, utility_services, population, bonheur, level, _current_game_minute(), "Voirie", report)
	var occupied_cells: Array = river.get("cells", [])
	return text + "\n\nRivière tracée : %d cases occupées." % occupied_cells.size()


func _format_payback_hours(hours: float) -> String:
	if hours < 0.0:
		return "non rentable avec les charges actuelles"
	var total_minutes := int(round(hours * 60.0))
	return "%d h %02d min" % [total_minutes / 60, total_minutes % 60]


func _commercial_profitability_lines(kind: String, def: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if not Commercial.is_commercial(def):
		return lines
	var pseudo_building := {"type": kind, "level": 1}
	var values := Commercial.evaluate_building(kind, def, pseudo_building, Vector2i(-1, -1), buildings, DEFS, population, bonheur, level, utility_services, false, _current_game_minute())
	var fixed: Dictionary = values["fixed_costs"]
	var private_account := bool(values.get("private_account", true))
	var chargeable_resource_daily := float(values["local_resource_daily"]) if private_account else float(values["resource_daily"])
	lines.append("RENTABILITÉ DU COMMERCE")
	lines.append("Prix de construction : %s" % Economy.format_money(int(def["cost"])))
	lines.append("Clients estimés : %.1f / cycle" % float(values["customers"]))
	lines.append("Panier moyen : %s" % Economy.format_exact(float(values["profile"]["basket"])))
	lines.append("Chiffre d'affaires : %s / cycle" % Economy.format_exact(float(values["revenue"])))
	lines.append("Coût des marchandises : %s / cycle" % Economy.format_exact(float(values["goods_cost"])))
	lines.append("Marge brute : %s / cycle" % Economy.format_exact(float(values["gross_margin_cycle"])))
	lines.append("Marge d'exploitation : %s / cycle" % Economy.format_exact(float(values["operating_margin_cycle"])))
	lines.append("Compte : PRIVÉ - hors trésorerie municipale")
	lines.append("Salaires : %s/jour - Fonctionnement : %s/jour" % [Economy.format_exact(float(fixed.get("personnel", 0.0))), Economy.format_exact(float(fixed.get("operating", 0.0)))])
	lines.append("Entretien : %s/jour - Équipements : %s/jour" % [Economy.format_exact(float(fixed.get("maintenance", 0.0))), Economy.format_exact(float(fixed.get("equipment", 0.0)))])
	lines.append("Charges de ressources : %s/jour" % Economy.format_exact(float(values["resource_daily"])))
	lines.append("Dont ressources locales facturées : %s/jour" % Economy.format_exact(float(values["local_resource_daily"])))
	lines.append("Dont importations déjà payées, exclues du net privé : %s/jour" % Economy.format_exact(float(values["imported_resource_daily"])))
	for resource in Utilities.RESOURCE_KEYS:
		var resource_cost: Dictionary = values["resource_costs"][resource]
		if float(resource_cost["quantity"]) <= 0.0:
			continue
		lines.append("• %s : %.2f %s/jour - %s%s" % [Utilities.RESOURCE_NAMES[resource], float(resource_cost["quantity"]), Utilities.RESOURCE_UNITS[resource], Economy.format_exact(float(resource_cost["total"])), " dont importé déjà payé" if float(resource_cost["imported"]) > 0.01 else ""])
	lines.append("Recette actuelle : %s / cycle" % Economy.format_money(int(values["revenue"])))
	lines.append("Fréquence : toutes les %s de jeu" % Construction.format_minutes(float(values["cycle_minutes"])))
	lines.append("Charges journalières : %s" % Economy.format_exact(float(values["fixed_daily"]) + chargeable_resource_daily))
	lines.append("Bénéfice net estimé (avant impôt) : %s / cycle" % Economy.format_exact(float(values["net_cycle"])))
	lines.append("Bénéfice net par jour (avant impôt) : %s" % Economy.format_exact(float(values["daily_net"])))
	lines.append("Bénéfice net par heure de jeu (avant impôt) : %s" % Economy.format_exact(float(values["net_hourly"])))
	lines.append("Rentabilisation brute : %s" % _format_payback_hours(float(values["payback_hours_gross"])))
	lines.append("Temps de rentabilisation nette estimé (avant impôt) : %s" % _format_payback_hours(float(values["payback_hours_net"])))
	return lines


func _build_info_text(kind: String) -> String:
	var def: Dictionary = DEFS[kind]
	var lines: Array[String] = []
	lines.append("Catégorie : %s" % CAT_NAMES.get(def.get("menu_cat", def["cat"]), def["cat"]))
	lines.append("Coût : %s" % ("gratuit" if int(def["cost"]) == 0 else Economy.format_money(int(def["cost"]))))
	lines.append("XP à la construction : %d" % (0 if _is_voirie_type(kind) else int(def["xp"])))
	lines.append("Emprise : %d × %d cases" % [_size_x(def), _size_z(def)])
	if def.get("public_service", false):
		lines.append("Service : %s" % PUBLIC_SERVICE_GROUPS.get(def["public_group"], def["public_group"]))
		lines.append("Charges journalières : %s/jour" % Economy.format_exact(float(Utilities.cost_for_building(kind, def)["total"])))
	if def.get("utility", false):
		lines.append("Ressource : %s" % Utilities.RESOURCE_NAMES[def["group"]])
		lines.append("Charges journalières : %s/jour" % Economy.format_exact(float(Utilities.cost_for_building(kind, def)["total"])))
		lines.append("Production / approvisionnement : %.1f %s/jour" % [float(def.get("production", 0.0)) + float(def.get("supply", 0.0)), Utilities.RESOURCE_UNITS[def["group"]]])
		lines.append("Stock : %.1f %s - Entretien : %s/jour" % [float(def.get("storage", 0.0)), Utilities.RESOURCE_UNITS[def["group"]], Economy.format_exact(float(Utilities.cost_for_building(kind, def)["maintenance"]))])
	if def["cat"] == "habitation":
		if def.get("collective_residence", false):
			lines.append("Architecture : %d étages - %d appartements" % [int(def.get("floors", 0)), int(def.get("apartments", 0))])
		lines.append("Capacité : %d habitants" % Population.residential_capacity_for_display(def, 1))
		lines.append("Revenus : %s par cycle" % Economy.format_money(int(def["income"])))
	if SHOP_TYPES.has(kind):
		lines.append("Commerces construits : %d / %d" % [_shop_count(kind), MAX_SHOPS_PER_CATEGORY])
	if _is_voirie_type(kind):
		lines.append("Maintiens le clic ou le doigt et glisse pour tracer.")
	if not _is_voirie_type(kind):
		lines.append("TEMPS DE CONSTRUCTION : %s" % Construction.format_minutes(float(def.get("construction_minutes", Construction.duration_for_def(kind, def)))))
	lines.append_array(_commercial_profitability_lines(kind, def))
	if level < int(def["unlock"]):
		lines.append("Disponible au niveau %d." % int(def["unlock"]))
	return "\n".join(lines)


func _confirm_build_placement() -> void:
	if build_info_kind.is_empty():
		return
	var kind := build_info_kind
	build_info_panel.visible = false
	build_info_kind = ""
	_select_tool(kind)


func _close_build_info() -> void:
	var was_placed := build_info_placed_mode
	if build_info_panel != null:
		build_info_panel.visible = false
	build_info_kind = ""
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	if menu_panel != null:
		menu_panel.visible = not was_placed


func _create_xp_popup(layer: CanvasLayer) -> void:
	xp_popup = PanelContainer.new()
	xp_popup.anchor_left = 1.0
	xp_popup.anchor_right = 1.0
	xp_popup.offset_left = -310.0
	xp_popup.offset_right = -12.0
	xp_popup.offset_top = 140.0
	xp_popup.offset_bottom = 214.0
	xp_popup.visible = false
	xp_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.95)
	style.border_color = Color(0.82, 0.84, 0.88)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	xp_popup.add_theme_stylebox_override("panel", style)
	layer.add_child(xp_popup)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_popup.add_child(box)
	xp_current_label = _make_label(16)
	xp_current_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	xp_needed_label = _make_label(16)
	xp_needed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for label in [xp_current_label, xp_needed_label]:
		label.add_theme_color_override("font_color", Color.BLACK)
		if rubik_medium != null:
			label.add_theme_font_override("font", rubik_medium)
		box.add_child(label)


func _on_habitants_frame_gui_input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventScreenTouch:
		pressed = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
	if pressed:
		_show_population_panel()
		get_viewport().set_input_as_handled()


func _on_niveau_frame_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_show_xp_popup()
		else:
			_hide_xp_popup()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_show_xp_popup()
		else:
			_hide_xp_popup()
		get_viewport().set_input_as_handled()


func _show_xp_popup() -> void:
	if xp_popup == null:
		return
	_update_xp_popup()
	xp_popup.visible = true
	xp_hold_active = true


func _hide_xp_popup() -> void:
	if xp_popup != null:
		xp_popup.visible = false
	xp_hold_active = false


func _update_xp_popup() -> void:
	if xp_current_label == null or xp_needed_label == null:
		return
	if level >= MAX_LEVEL:
		xp_current_label.text = "XP : niveau maximum"
		xp_needed_label.text = ""
	else:
		xp_current_label.text = "XP actuels : %d" % xp
		xp_needed_label.text = "Niveau %d : %d XP (%d restants)" % [level + 1, xp_needed(), maxi(xp_needed() - xp, 0)]


func _hide_fallback_labels() -> void:
	for label in [message_label, selected_label, notification_label]:
		if label != null:
			label.visible = false


func _show_fallback_label(label: Label, text: String) -> void:
	_hide_fallback_labels()
	if label == null:
		return
	label.text = text
	label.visible = not text.strip_edges().is_empty()


func _push_notification(text: String, duration: float = 3.5) -> void:
	if notification_stack != null:
		_hide_fallback_labels()
	if text.strip_edges().is_empty():
		return
	if notification_stack == null:
		_show_fallback_label(message_label, text)
		message_timer = 0.0
		return
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.92)
	style.border_color = Color(0.82, 0.84, 0.88, 0.8)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	panel.add_theme_stylebox_override("panel", style)
	var label := _make_label(16)
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color.BLACK)
	if rubik_medium != null:
		label.add_theme_font_override("font", rubik_medium)
	panel.add_child(label)
	notification_stack.add_child(panel)
	notification_entries.append({"panel": panel, "elapsed": 0.0, "duration": duration})
	while notification_entries.size() > MAX_VISIBLE_NOTIFICATIONS:
		var removed: Dictionary = notification_entries.pop_front()
		if is_instance_valid(removed["panel"]):
			removed["panel"].queue_free()


func _update_notification_entries(delta: float) -> void:
	for index in range(notification_entries.size() - 1, -1, -1):
		var entry: Dictionary = notification_entries[index]
		var panel := entry["panel"] as PanelContainer
		if panel == null or not is_instance_valid(panel):
			notification_entries.remove_at(index)
			continue
		entry["elapsed"] = float(entry["elapsed"]) + delta
		var elapsed := float(entry["elapsed"])
		var duration := float(entry["duration"])
		var alpha := 1.0
		if elapsed < 0.15:
			alpha = elapsed / 0.15
		elif elapsed > duration - 0.35:
			alpha = maxf(0.0, (duration - elapsed) / 0.35)
		panel.modulate = Color(1.0, 1.0, 1.0, alpha)
		if elapsed >= duration:
			panel.queue_free()
			notification_entries.remove_at(index)


func _update_hand_cursor_position(screen_pos: Vector2) -> void:
	hover_position = screen_pos


func _update_hand_cursor(screen_pos: Vector2) -> void:
	_update_hand_cursor_position(screen_pos)
	hover_timer = 0.0
	if mode == "demolish":
		hover_cell = Vector2i(-1, -1)
		if hover_panel != null:
			hover_panel.visible = false
		_update_demolish_hover(screen_pos)
		return
	if mode != "explorer":
		hover_cell = Vector2i(-1, -1)
		if hover_panel != null:
			hover_panel.visible = false
		return
	# Throttle la detection de batiment : max 10 fois/seconde
	cursor_check_timer += get_process_delta_time()
	if cursor_check_timer < 0.1:
		return
	cursor_check_timer = 0.0
	var cell = _building_at_screen(screen_pos, 120.0, false)
	if cell == null:
		cell = Vector2i(-1, -1)
	if cell != hover_cell:
		hover_cell = cell
		hover_notified_cell = Vector2i(-1, -1)
		if hover_panel != null:
			hover_panel.visible = false


func _update_hover(delta: float) -> void:
	if hover_panel != null:
		hover_panel.visible = false
	if hover_cell.x >= 0 and mode == "explorer":
		if mouse_down or not touches.is_empty() or long_press_done:
			hover_timer = 0.0
			return
		hover_timer += delta
		if hover_timer >= 0.25 and buildings.has(hover_cell):
			var b: Dictionary = buildings[hover_cell]
			if not _is_road_type(b["type"]) and b["type"] != "trottoir" and b["type"] != "trottoir_2":
				if hover_notified_cell != hover_cell:
					hover_notified_cell = hover_cell
					_push_notification(building_display_name(b["type"], int(b["level"])), 2.5)
	else:
		hover_timer = 0.0
		hover_notified_cell = Vector2i(-1, -1)


func _select_category(cat: String) -> void:
	if build_info_panel != null:
		build_info_panel.visible = false
	build_info_kind = ""
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	if cat == "utilities":
		cat = "services_publics"
	if cat != "explorer" and not CATEGORIES.has(cat):
		return
	current_category = cat
	_refresh_category_buttons()
	if cat != "services_publics":
		current_public_subcategory = ""
		current_public_main_subcategory = ""
	if cat != "utilities":
		current_utility_subcategory = ""
	_clear_building_grid()
	if cat == "explorer":
		_select_tool("explorer")
		_toggle_menu(false)
		return
	if cat == "services_publics":
		_show_public_service_groups()
		_set_selected("Services publics - choisis une catégorie")
		return
	if cat == "residences":
		_show_residence_groups()
		_set_selected("Résidences - choisis une catégorie")
		return
	if cat == "amenagement":
		_show_urban_groups()
		_set_selected("Aménagement urbain - choisis une catégorie")
		return
	if cat == "cote":
		_show_coastal_groups()
		_set_selected("Aménagement côtier - choisis une catégorie")
		return
	if cat == "utilities":
		_show_utility_groups()
		_set_selected("Services urbains - choisis une ressource")
		return
	for kind in CATEGORIES[cat]:
		_add_building_menu_button(kind)
	_set_selected("Catégorie : %s - choisis un bâtiment" % CAT_NAMES[cat])


func _clear_building_grid() -> void:
	if building_grid == null:
		return
	for child in building_grid.get_children():
		building_grid.remove_child(child)
		child.queue_free()


func _show_residence_groups() -> void:
	current_residence_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	for group in [["small", "Petites résidences"], ["intermediate", "Résidences intermédiaires"], ["large", "Grandes résidences"]]:
		var button := _make_tool_button(str(group[1]), 18)
		_style_menu_button(button)
		button.icon = _icon_for("residence_traditionnelle" if str(group[0]) == "small" else "residence_urbaine" if str(group[0]) == "intermediate" else "grand_ensemble_residentiel")
		button.custom_minimum_size = Vector2(144, 96)
		button.pressed.connect(_select_residence_group.bind(str(group[0])))
		building_grid.add_child(button)


func _select_residence_group(group: String) -> void:
	current_residence_subcategory = group
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.pressed.connect(_show_residence_groups)
	building_grid.add_child(back_button)
	for kind in CATEGORIES["residences"]:
		var variant := int(DEFS[kind].get("variant", 0))
		var kind_group := "small" if variant < 5 else "intermediate" if variant < 10 else "large"
		if kind_group == group:
			_add_building_menu_button(kind)


func _show_urban_groups() -> void:
	current_urban_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	for group in UrbanContent.URBAN_GROUPS + TransportContent.URBAN_GROUPS:
		var button := _make_tool_button(str(group[1]), 17)
		_style_menu_button(button)
		button.icon = _icon_for(_urban_group_icon_kind(str(group[0])))
		button.custom_minimum_size = Vector2(144, 80)
		button.pressed.connect(_select_urban_group.bind(str(group[0])))
		building_grid.add_child(button)


func _select_urban_group(group: String) -> void:
	current_urban_subcategory = group
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.pressed.connect(_show_urban_groups)
	building_grid.add_child(back_button)
	for kind in CATEGORIES["amenagement"]:
		if str(DEFS[kind].get("urban_group", "")) == group:
			_add_building_menu_button(kind)


func _show_coastal_groups() -> void:
	current_coastal_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	for group in [["maison", "Maisons de plage"], ["commerce", "Commerces de plage"], ["loisir", "Loisirs et équipements"]]:
		var button := _make_tool_button(str(group[1]), 18)
		_style_menu_button(button)
		button.icon = _icon_for("peche_petit" if str(group[0]) == "maison" else "bar_plage" if str(group[0]) == "commerce" else "club_surf_sauvetage")
		button.custom_minimum_size = Vector2(144, 96)
		button.pressed.connect(_select_coastal_group.bind(str(group[0])))
		building_grid.add_child(button)


func _select_coastal_group(group: String) -> void:
	current_coastal_subcategory = group
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.pressed.connect(_show_coastal_groups)
	building_grid.add_child(back_button)
	for kind in CATEGORIES["cote"][group]:
		_add_building_menu_button(kind)


func _show_public_service_groups() -> void:
	current_public_main_subcategory = ""
	current_public_subcategory = ""
	current_utility_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	for entry in [["energy", "ÉNERGIE", "eolienne"], ["population", "SERVICES À LA POPULATION", "caserne_pompiers"], ["transport", "TRANSPORT", "bus_stop_shelter"]]:
		var button := _make_tool_button(str(entry[1]), 18)
		_style_menu_button(button)
		button.icon = _icon_for(str(entry[2]))
		button.custom_minimum_size = Vector2(144, 96)
		button.pressed.connect(_show_utility_groups if str(entry[0]) == "energy" else _show_population_service_groups if str(entry[0]) == "population" else _show_public_transport)
		building_grid.add_child(button)


func _show_population_service_groups() -> void:
	current_public_main_subcategory = "population"
	current_public_subcategory = ""
	current_utility_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.pressed.connect(_show_public_service_groups)
	building_grid.add_child(back_button)
	for group in ["pompiers", "police", "sante", "education"]:
		var button := _make_tool_button(PUBLIC_SERVICE_GROUPS[group], 18)
		_style_menu_button(button)
		button.custom_minimum_size = Vector2(144, 96)
		var group_keys: Array = CATEGORIES["services_publics"][group]
		button.icon = _icon_for(group_keys[0] if not group_keys.is_empty() else "services_publics")
		button.pressed.connect(_select_public_service_group.bind(group))
		building_grid.add_child(button)


func _show_public_transport() -> void:
	current_public_main_subcategory = "transport"
	current_public_subcategory = ""
	current_utility_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.pressed.connect(_show_public_service_groups)
	building_grid.add_child(back_button)
	var management_button := _make_tool_button("GESTION DES TRANSPORTS", 17)
	_style_menu_button(management_button)
	management_button.icon = _icon_for("bus_stop_shelter")
	management_button.pressed.connect(_show_transport_panel)
	building_grid.add_child(management_button)
	for kind in CATEGORIES["amenagement"]:
		if str(DEFS[kind].get("urban_group", "")) == "transport":
			_add_building_menu_button(kind)


func _select_public_service_group(group: String) -> void:
	if not CATEGORIES.has("services_publics") or not CATEGORIES["services_publics"].has(group):
		return
	current_public_subcategory = group
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.custom_minimum_size = Vector2(144, 72)
	back_button.pressed.connect(_show_population_service_groups)
	building_grid.add_child(back_button)
	var report: Dictionary = utility_services.calculate_report(buildings, DEFS, population, level)
	var bucket: Dictionary = report["costs"][group]
	var coverage: Dictionary = report["coverage"][group]
	var summary := _make_tool_button("", 15)
	_style_menu_button(summary)
	var summary_keys: Array = CATEGORIES["services_publics"][group]
	if not summary_keys.is_empty():
		summary.icon = _icon_for(summary_keys[0])
	summary.custom_minimum_size = Vector2(160, 72)
	summary.text = "%d bât. - %s/jour\nEntretien %s - Couverture %.0f %%" % [int(bucket["count"]), Economy.format_exact(float(bucket["total"])), Economy.format_exact(float(bucket["maintenance"])), float(coverage["ratio"]) * 100.0]
	summary.tooltip_text = "Fonctionnement : %s - Personnel : %s - Équipements : %s" % [Economy.format_exact(float(bucket["operating"])), Economy.format_exact(float(bucket["personnel"])), Economy.format_exact(float(bucket["equipment"]))]
	summary.pressed.connect(_show_utility_panel)
	building_grid.add_child(summary)
	for kind in CATEGORIES["services_publics"][group]:
		_add_building_menu_button(kind)
	_set_selected("%s - choisis un bâtiment" % PUBLIC_SERVICE_GROUPS[group])


func _show_utility_groups() -> void:
	current_public_main_subcategory = "energy"
	current_public_subcategory = ""
	current_utility_subcategory = ""
	_clear_building_grid()
	if building_grid == null:
		return
	for group in Utilities.UTILITY_GROUPS:
		var button := _make_tool_button(Utilities.UTILITY_GROUPS[group], 18)
		_style_menu_button(button)
		button.custom_minimum_size = Vector2(144, 144)
		var group_keys: Array = CATEGORIES["utilities"][group]
		if not group_keys.is_empty():
			button.icon = _icon_for(group_keys[0])
		else:
			button.icon = _icon_for("utilities")
		button.pressed.connect(_select_utility_group.bind(group))
		building_grid.add_child(button)


func _select_utility_group(group: String) -> void:
	if not CATEGORIES.has("utilities") or not CATEGORIES["utilities"].has(group):
		return
	current_utility_subcategory = group
	_clear_building_grid()
	if building_grid == null:
		return
	var back_button := _make_tool_button("RETOUR", 16)
	_style_menu_button(back_button)
	back_button.icon = _make_menu_symbol_icon("back")
	back_button.custom_minimum_size = Vector2(144, 72)
	back_button.pressed.connect(_show_utility_groups)
	building_grid.add_child(back_button)
	for kind in CATEGORIES["utilities"][group]:
		_add_building_menu_button(kind)
	_set_selected("%s - choisis une infrastructure" % Utilities.UTILITY_GROUPS[group])


func _add_building_menu_button(kind: String) -> void:
	var def: Dictionary = DEFS[kind]
	var button := _make_tool_button("", 16)
	var is_public_service: bool = def.get("public_service", false) or def.get("utility", false) or def.get("content_model", false)
	button.custom_minimum_size = Vector2(160, 160) if is_public_service else Vector2(144, 144)
	_style_menu_button(button)
	button.icon = _icon_for(kind)
	var unlocked: bool = level >= def["unlock"]
	button.disabled = not unlocked
	var count_text := ""
	if SHOP_TYPES.has(kind):
		count_text = " | %d/%d" % [_shop_count(kind), MAX_SHOPS_PER_CATEGORY]
	var footprint_text := ""
	if is_public_service:
		footprint_text = "\n%d × %d cases" % [_size_x(def), _size_z(def)]
	if unlocked:
		var cost_text := "gratuit"
		if int(def["cost"]) > 0:
			cost_text = Economy.format_money(int(def["cost"]))
		if def["cat"] == "habitation" and def.has("capacity"):
			button.text = "%s\n%d hab. (%s)%s" % [def["name"], Population.residential_capacity_for_display(def, 1), cost_text, footprint_text]
		else:
			button.text = "%s (%s%s)%s" % [def["name"], cost_text, count_text, footprint_text]
	else:
		button.text = "%s niv.%d%s%s" % [def["name"], def["unlock"], count_text, footprint_text]
	button.pressed.connect(_show_build_info.bind(kind))
	building_grid.add_child(button)


func _refresh_unlocks() -> void:
	if current_category == "services_publics":
		if current_public_main_subcategory == "energy":
			if current_utility_subcategory.is_empty():
				_show_utility_groups()
			else:
				_select_utility_group(current_utility_subcategory)
		elif current_public_main_subcategory == "population":
			if current_public_subcategory.is_empty():
				_show_population_service_groups()
			else:
				_select_public_service_group(current_public_subcategory)
		elif current_public_main_subcategory == "transport":
			_show_public_transport()
		else:
			_show_public_service_groups()
	elif current_category == "utilities" and not current_utility_subcategory.is_empty():
		_select_utility_group(current_utility_subcategory)
	elif current_category == "residences" and not current_residence_subcategory.is_empty():
		_select_residence_group(current_residence_subcategory)
	elif current_category == "amenagement" and not current_urban_subcategory.is_empty():
		_select_urban_group(current_urban_subcategory)
	elif current_category == "cote" and not current_coastal_subcategory.is_empty():
		_select_coastal_group(current_coastal_subcategory)
	elif current_category != "explorer" and CATEGORIES.has(current_category):
		_select_category(current_category)


func _select_tool(kind: String) -> void:
	if build_info_panel != null:
		build_info_panel.visible = false
	build_info_kind = ""
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	_clear_item_actions()
	_clear_ghost()
	_clear_demolish_hover()
	build_rotation_manual = false
	if kind == "explorer":
		mode = "explorer"
		_set_selected("Mode : Explorer - touche un arbre ou une roche")
		_update_road_controls()
		return
	if kind == "demolish":
		if road_edit_mode:
			_exit_road_edit_mode()
		mode = "demolish"
		_set_selected("Mode suppression : survole un objet puis clique pour le vendre")
		_toggle_menu(false)
		_update_road_controls()
		return
	if not DEFS.has(kind):
		return
	if level < DEFS[kind]["unlock"]:
		_update_road_controls()
		return
	build_rotation = 0
	mode = kind
	var cost_text := "gratuit"
	if int(DEFS[kind]["cost"]) > 0:
		cost_text = Economy.format_money(int(DEFS[kind]["cost"]))
	_set_selected("Construction : %s (%s)" % [DEFS[kind]["name"], cost_text])
	if rotation_button != null:
		rotation_button.text = "Rotation : 0°"
	_toggle_menu(false)
	if is_inside_tree() and island != null and camera != null:
		var viewport_size := get_viewport().get_visible_rect().size
		if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
			viewport_size = Vector2(1280, 720)
		var initial_positions := [
			viewport_size * Vector2(0.5, 0.5),
			viewport_size * Vector2(0.5, 0.65),
			viewport_size * Vector2(0.5, 0.35),
			viewport_size * Vector2(0.35, 0.5),
			viewport_size * Vector2(0.65, 0.5)
		]
		for initial_position in initial_positions:
			_update_ghost(initial_position)
			if ghost_node != null and ghost_node.visible:
				break
	_update_road_controls()


func _rotate_build_item() -> void:
	if mode == "explorer" or mode == "demolish":
		return
	build_rotation = (build_rotation + 90) % 360
	build_rotation_manual = true
	if rotation_button != null:
		rotation_button.text = "Rotation : %d°" % build_rotation
	if road_stroke_active:
		for cell in road_stroke_ghosts.keys():
			_update_road_stroke_ghost(cell)
	elif ghost_node != null:
		ghost_node.rotation.y = deg_to_rad(build_rotation)


func _clear_single_ghost() -> void:
	if ghost_node != null:
		if ghost_node.get_parent() == self:
			remove_child(ghost_node)
		ghost_node.queue_free()
		ghost_node = null
	ghost_cell = Vector2i(-1, -1)


func _clear_ghost() -> void:
	_clear_single_ghost()
	_clear_road_stroke()


func _clear_road_stroke() -> void:
	for node in road_stroke_ghosts.values():
		if is_instance_valid(node):
			if node.get_parent() == self:
				remove_child(node)
			node.queue_free()
	road_stroke_ghosts.clear()
	road_stroke_path.clear()
	road_stroke_path_indices.clear()
	road_stroke_order.clear()
	road_stroke_primary.clear()
	road_stroke_footprints.clear()
	road_stroke_invalid_cells.clear()
	road_stroke_active = false
	road_stroke_has_last_point = false
	road_stroke_last_point = Vector3.ZERO
	road_stroke_touch = false
	road_stroke_last_screen = Vector2.ZERO
	road_stroke_start_point = Vector3.ZERO
	road_stroke_lock_axis = "none"
	road_stroke_lock_point = Vector3.ZERO


func _set_ghost_material(node: Node) -> void:
	if node is GeometryInstance3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.35, 0.8, 1.0, 0.35)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_set_ghost_material(child)


func _road_stroke_material(valid: bool) -> StandardMaterial3D:
	if not road_ghost_materials.has(valid):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.35, 0.8, 1.0, 0.35) if valid else Color(1.0, 0.2, 0.2, 0.5)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		road_ghost_materials[valid] = mat
	return road_ghost_materials[valid]


func _set_road_stroke_material(node: Node, valid: bool) -> void:
	if node is GeometryInstance3D:
		node.material_override = _road_stroke_material(valid)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_set_road_stroke_material(child, valid)


func _road_stroke_cell_valid(cell: Vector2i) -> bool:
	if not _is_voirie_type(mode) or not DEFS.has(mode):
		return false
	var def: Dictionary = DEFS[mode]
	var traffic_road := _is_traffic_road_type(mode)
	for c in _building_cells(cell, def, build_rotation):
		if occupied.has(c) and not (traffic_road and river_cells.has(c)):
			return false
	var center := _building_center(cell, def, build_rotation)
	if not _terrain_allows_building(cell, def, build_rotation, mode):
		return false
	if island.nature_near(center, _building_radius(def)):
		return false
	return argent >= int(def["cost"])


func _road_stroke_overlaps_planned(cell: Vector2i) -> bool:
	for c in _building_cells(cell, DEFS[mode], build_rotation):
		if road_stroke_primary.has(c):
			return true
	return false


func _update_road_stroke_ghost(cell: Vector2i) -> void:
	if not road_stroke_active or not _is_voirie_type(mode) or not DEFS.has(mode):
		return
	var valid := not road_stroke_invalid_cells.has(cell)
	var planned: Dictionary = road_stroke_primary
	if not planned.has(cell):
		planned = road_stroke_primary.duplicate()
		for c in _building_cells(cell, DEFS[mode], build_rotation):
			planned[c] = cell
	var shape := "straight"
	var rotation := build_rotation
	if _is_road_type(mode):
		shape = _road_shape_for_cell(cell, planned)
		if not build_rotation_manual:
			rotation = _road_rotation_for_shape(cell, shape, build_rotation, planned)
	var old_node = road_stroke_ghosts.get(cell)
	if old_node != null and is_instance_valid(old_node):
		if str(old_node.get_meta("road_shape", "")) == shape and int(old_node.get_meta("rotation", -999)) == rotation and bool(old_node.get_meta("valid", true)) == valid:
			return
		if old_node.get_parent() == self:
			remove_child(old_node)
		old_node.queue_free()
		road_stroke_ghosts.erase(cell)
	var node: Node3D
	if _is_river_tool(mode):
		node = city_graphics.make_river_segment()
	elif _is_traffic_road_type(mode) and _road_crosses_river(cell, DEFS[mode], rotation):
		node = city_graphics.make_bridge(shape, mode)
	else:
		node = city_graphics.make_route_shape(shape, mode)
	node.set_meta("kind", mode)
	node.set_meta("road_shape", shape)
	node.set_meta("rotation", rotation)
	node.set_meta("valid", valid)
	_set_road_stroke_material(node, valid)
	var def: Dictionary = DEFS[mode]
	var center := _building_center(cell, def, rotation)
	var h: float = island.terrain_height_at(center.x, center.z)
	if h < 1.0:
		h = 1.0
	node.position = Vector3(center.x, h + 0.04, center.z)
	node.rotation.y = deg_to_rad(rotation)
	add_child(node)
	road_stroke_ghosts[cell] = node


func _refresh_road_stroke_neighbors(origin: Vector2i) -> void:
	var def: Dictionary = DEFS[mode]
	var size := maxi(_size_x(def), _size_z(def))
	for dx in range(-size - 1, size + 2):
		for dy in range(-size - 1, size + 2):
			var cell := origin + Vector2i(dx, dy)
			if road_stroke_ghosts.has(cell):
				_update_road_stroke_ghost(cell)


func _remove_road_stroke_ghost(cell: Vector2i) -> void:
	var node = road_stroke_ghosts.get(cell)
	if node != null and is_instance_valid(node):
		if node.get_parent() == self:
			remove_child(node)
		node.queue_free()
	road_stroke_ghosts.erase(cell)


func _remove_road_stroke_cell(cell: Vector2i) -> void:
	_remove_road_stroke_ghost(cell)
	road_stroke_invalid_cells.erase(cell)
	road_stroke_path_indices.erase(cell)
	if not road_stroke_order.is_empty() and road_stroke_order[-1] == cell:
		road_stroke_order.pop_back()
	else:
		road_stroke_order.erase(cell)
	for c in road_stroke_footprints.get(cell, []):
		if road_stroke_primary.get(c) == cell:
			road_stroke_primary.erase(c)
	road_stroke_footprints.erase(cell)
	_refresh_road_stroke_neighbors(cell)


func _truncate_road_stroke(new_size: int) -> void:
	new_size = clampi(new_size, 0, road_stroke_path.size())
	while road_stroke_path.size() > new_size:
		var cell: Vector2i = road_stroke_path.pop_back()
		_remove_road_stroke_cell(cell)
	if not road_stroke_path.is_empty():
		_refresh_road_stroke_neighbors(road_stroke_path[-1])


func _add_road_stroke_cell(cell: Vector2i) -> void:
	if not road_stroke_active or not _is_voirie_type(mode) or not DEFS.has(mode) or road_stroke_path_indices.has(cell):
		return
	road_stroke_path_indices[cell] = road_stroke_path.size()
	road_stroke_path.append(cell)
	if _road_stroke_overlaps_planned(cell):
		return
	var valid := _road_stroke_cell_valid(cell)
	if valid:
		road_stroke_order.append(cell)
		var footprint := _building_cells(cell, DEFS[mode], build_rotation)
		road_stroke_footprints[cell] = footprint
		for c in footprint:
			road_stroke_primary[c] = cell
		road_stroke_invalid_cells.erase(cell)
	else:
		road_stroke_invalid_cells[cell] = true
	_update_road_stroke_ghost(cell)
	if valid:
		_refresh_road_stroke_neighbors(cell)


func _road_stroke_walk_cell(cell: Vector2i) -> void:
	if road_stroke_path_indices.has(cell):
		var existing := int(road_stroke_path_indices[cell])
		if existing < road_stroke_path.size() - 1:
			_truncate_road_stroke(existing + 1)
		return
	_add_road_stroke_cell(cell)


func _road_cells_between(from: Vector3, to: Vector3) -> Array:
	var result: Array = []
	var half := MAP_CELLS * BUILD_CELL / 2.0
	var start := Vector2((from.x + half) / BUILD_CELL, (from.z + half) / BUILD_CELL)
	var end := Vector2((to.x + half) / BUILD_CELL, (to.z + half) / BUILD_CELL)
	var current := Vector2i(floori(start.x), floori(start.y))
	var target := Vector2i(floori(end.x), floori(end.y))
	result.append(current)
	var delta := end - start
	var step := Vector2i.ZERO
	var t_max := Vector2(INF, INF)
	var t_delta := Vector2(INF, INF)
	if absf(delta.x) > 0.00001:
		step.x = 1 if delta.x > 0.0 else -1
		var boundary_x := float(current.x) + (1.0 if step.x > 0 else 0.0)
		t_max.x = (boundary_x - start.x) / delta.x
		t_delta.x = absf(1.0 / delta.x)
	if absf(delta.y) > 0.00001:
		step.y = 1 if delta.y > 0.0 else -1
		var boundary_y := float(current.y) + (1.0 if step.y > 0 else 0.0)
		t_max.y = (boundary_y - start.y) / delta.y
		t_delta.y = absf(1.0 / delta.y)
	var guard := 0
	while current != target and guard < MAP_CELLS * 4:
		if t_max.x < t_max.y:
			current.x += step.x
			t_max.x += t_delta.x
			result.append(current)
		elif t_max.y < t_max.x:
			current.y += step.y
			t_max.y += t_delta.y
			result.append(current)
		else:
			if t_max.x == INF and t_max.y == INF:
				break
			if step.x != 0 and step.y != 0:
				var side_x := current + Vector2i(step.x, 0)
				var side_y := current + Vector2i(0, step.y)
				if not result.has(side_x):
					result.append(side_x)
				if not result.has(side_y):
					result.append(side_y)
			current += Vector2i(step.x, step.y)
			t_max.x += t_delta.x
			t_max.y += t_delta.y
			result.append(current)
		guard += 1
	if result[-1] != target:
		result.append(target)
	return result


func _begin_road_stroke(screen_pos: Vector2) -> void:
	if not _is_voirie_type(mode) or moving_ghost != null:
		return
	_clear_single_ghost()
	_clear_road_stroke()
	road_stroke_active = true
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		_set_selected("Maintiens le clic et glisse sur l'ile pour tracer")
		return
	road_stroke_last_point = hit
	road_stroke_has_last_point = true
	road_stroke_touch = last_input_touch
	road_stroke_last_screen = screen_pos
	road_stroke_start_point = hit
	road_stroke_lock_point = hit
	road_stroke_lock_axis = "none"
	_add_road_stroke_cell(world_to_build_cell(hit))
	_set_selected("Maintiens le clic et glisse pour tracer la voirie")


func _road_stroke_zoom_scale() -> float:
	return clampf(cam_dist / ROAD_STROKE_ZOOM_REFERENCE, ROAD_STROKE_MIN_ZOOM_SCALE, ROAD_STROKE_MAX_ZOOM_SCALE)


func _road_stroke_deadzone() -> float:
	var base := TOUCH_STROKE_DEADZONE_PX if road_stroke_touch else ROAD_STROKE_MOUSE_DEADZONE_PX
	return base * clampf(cam_dist / ROAD_STROKE_ZOOM_REFERENCE, 0.5, 1.5)


func _road_stroke_project_to_axis(hit: Vector3, axis: String, origin: Vector3) -> Vector3:
	var projected := hit
	if axis == "x":
		projected.z = origin.z
	elif axis == "z":
		projected.x = origin.x
	return projected


func _road_stroke_waypoints(screen_pos: Vector2, hit: Vector3) -> Array:
	if screen_pos.distance_to(road_stroke_last_screen) < _road_stroke_deadzone():
		return []
	var zoom_scale := _road_stroke_zoom_scale()
	var delta := hit - road_stroke_start_point
	if road_stroke_lock_axis == "none":
		if delta.length() < TOUCH_STROKE_MIN_MOVE * zoom_scale:
			return []
		var abs_x := absf(delta.x)
		var abs_z := absf(delta.z)
		if maxf(abs_x, abs_z) < TOUCH_STROKE_LOCK_MIN * zoom_scale:
			return []
		road_stroke_lock_axis = "x" if abs_x >= abs_z else "z"
		road_stroke_lock_point = road_stroke_start_point
	var axis := road_stroke_lock_axis
	var origin := road_stroke_lock_point
	var lateral := absf(hit.z - origin.z) if axis == "x" else absf(hit.x - origin.x)
	if lateral > TOUCH_STROKE_TURN_THRESHOLD * zoom_scale:
		var corner := hit
		var next_axis := "z" if axis == "x" else "x"
		if axis == "x":
			corner.z = origin.z
		else:
			corner.x = origin.x
		road_stroke_lock_axis = next_axis
		road_stroke_lock_point = corner
		road_stroke_start_point = corner
		road_stroke_last_screen = screen_pos
		return [corner, _road_stroke_project_to_axis(hit, next_axis, corner)]
	road_stroke_last_screen = screen_pos
	return [_road_stroke_project_to_axis(hit, axis, origin)]


func _extend_road_stroke(screen_pos: Vector2) -> void:
	if not road_stroke_active:
		return
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		road_stroke_has_last_point = false
		return
	if not road_stroke_has_last_point:
		road_stroke_last_point = hit
		road_stroke_last_screen = screen_pos
		road_stroke_start_point = hit
		road_stroke_lock_point = hit
		road_stroke_lock_axis = "none"
		road_stroke_has_last_point = true
		if road_stroke_path.is_empty():
			_add_road_stroke_cell(world_to_build_cell(hit))
		return
	var waypoints := _road_stroke_waypoints(screen_pos, hit)
	for point in waypoints:
		for cell in _road_cells_between(road_stroke_last_point, point):
			_road_stroke_walk_cell(cell)
		road_stroke_last_point = point
		road_stroke_has_last_point = true


func _finish_road_stroke(screen_pos: Vector2) -> void:
	if not road_stroke_active:
		return
	_extend_road_stroke(screen_pos)
	var cells_to_build := road_stroke_order.duplicate()
	var invalid_count := road_stroke_invalid_cells.size()
	_clear_road_stroke()
	var built := 0
	for cell in cells_to_build:
		var placed := _place_river_at_cell(cell) if _is_river_tool(mode) else _place_building_at_cell(cell, true, false)
		if placed:
			built += 1
	if built > 0:
		_refresh_road_network()
		transport_routes_dirty = true
		_transport_sync(true)
	var skipped := invalid_count + cells_to_build.size() - built
	if built > 0:
		_message("%d element(s) de voirie construit(s), %d case(s) ignoree(s)" % [built, skipped])
	elif invalid_count > 0:
		_message("Aucune case constructible : les cases rouges sont ignorees")
	else:
		_message("Touche le sol de l'ile pour tracer")
	_finish_placement()
	_update_stats()


func _update_ghost(screen_pos: Vector2) -> void:
	if mode == "explorer" or mode == "demolish" or not DEFS.has(mode):
		_clear_ghost()
		return
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		if ghost_node != null:
			ghost_node.visible = false
		ghost_cell = Vector2i(-1, -1)
		return
	var cell := world_to_build_cell(hit)
	var ghost_shape := "straight"
	var ghost_rotation := build_rotation
	if DEFS[mode].get("coastal", false) and not build_rotation_manual:
		ghost_rotation = _coastal_rotation_for_cell(cell, DEFS[mode])
	if DEFS[mode].get("transport_role", "") == "stop" and not build_rotation_manual:
		ghost_rotation = _transport_rotation_for_cell(cell, DEFS[mode])
	if _is_road_type(mode):
		ghost_shape = _road_shape_for_cell(cell)
		if build_rotation_manual:
			ghost_rotation = build_rotation
		else:
			ghost_rotation = _road_rotation_for_shape(cell, ghost_shape, build_rotation)
	if ghost_node == null or str(ghost_node.get_meta("kind", "")) != mode or ( _is_voirie_type(mode) and (str(ghost_node.get_meta("road_shape", "")) != ghost_shape or int(ghost_node.get_meta("rotation", -999)) != ghost_rotation)):
		_clear_single_ghost()
		if _is_river_tool(mode):
			ghost_node = city_graphics.make_river_segment()
		elif _is_traffic_road_type(mode) and _road_crosses_river(cell, DEFS[mode], ghost_rotation):
			ghost_node = city_graphics.make_bridge(ghost_shape, mode)
		elif _is_voirie_type(mode):
			ghost_node = city_graphics.make_route_shape(ghost_shape, mode)
		else:
			ghost_node = make_building(mode)
		ghost_node.set_meta("kind", mode)
		if _is_voirie_type(mode):
			ghost_node.set_meta("road_shape", ghost_shape)
			ghost_node.set_meta("rotation", ghost_rotation)
		_set_ghost_material(ghost_node)
		add_child(ghost_node)
	var def: Dictionary = DEFS[mode]
	var cells := _building_cells(cell, def, ghost_rotation)
	var valid := true
	for c in cells:
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			valid = false
			break
		if occupied.has(c) and not (_is_traffic_road_type(mode) and river_cells.has(c)):
			valid = false
			break
	if valid and _shop_limit_reached(mode):
		valid = false
	if valid and not _terrain_allows_building(cell, def, ghost_rotation, mode):
		valid = false
	if valid and def.get("coastal", false) and not _coastal_placement_valid(cell, def, ghost_rotation):
		valid = false
	if valid and def.get("transport_role", "") == "stop" and _transport_stop_road_connection(cell, def, ghost_rotation).is_empty():
		valid = false
	if (_size_x(def) > 1 or _size_z(def) > 1) and not _is_voirie_type(mode):
		_apply_building_scale(ghost_node, mode, def, 1, ghost_rotation)
	if valid != ghost_node.get_meta("valid", true):
		ghost_node.set_meta("valid", valid)
		_set_ghost_material_color(ghost_node, valid)
	var center := _building_center(cell, def, ghost_rotation)
	var h: float = island.terrain_height_at(center.x, center.z)
	ghost_node.position = Vector3(center.x, h + 0.04, center.z)
	ghost_node.rotation.y = deg_to_rad(ghost_rotation)
	ghost_node.visible = true
	ghost_cell = cell


func _set_ghost_material_color(node: Node, valid: bool) -> void:
	var color := Color(0.35, 0.8, 1.0, 0.35) if valid else Color(1.0, 0.2, 0.2, 0.5)
	if node is GeometryInstance3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_set_ghost_material_color(child, valid)


func _size_x(def: Dictionary) -> int:
	return int(def.get("size_x", def.get("size", 1)))


func _size_z(def: Dictionary) -> int:
	return int(def.get("size_z", def.get("size", 1)))


func _rotated_sizes(def: Dictionary, rotation: int) -> Vector2i:
	var sx := _size_x(def)
	var sz := _size_z(def)
	if rotation % 180 != 0:
		return Vector2i(sz, sx)
	return Vector2i(sx, sz)


func _road_crosses_river(cell: Vector2i, def: Dictionary, rotation: int) -> bool:
	for c in _building_cells(cell, def, rotation):
		var point := build_cell_center(c)
		if river_cells.has(c) or island.is_river_at(point.x, point.z):
			return true
	return false


func _transport_stop_road_connection(cell: Vector2i, def: Dictionary, rotation: int) -> Dictionary:
	var footprint := _building_cells(cell, def, rotation)
	var center := _building_center(cell, def, rotation)
	var best: Dictionary = {}
	var best_distance := INF
	for fc in footprint:
		for offset in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			var neighbor: Vector2i = fc + offset
			if footprint.has(neighbor):
				continue
			var primary = cell_to_primary.get(neighbor, null)
			if primary == null or not buildings.has(primary):
				continue
			if not _is_traffic_road_type(str(buildings[primary]["type"])):
				continue
			var distance := center.distance_to(_traffic_road_center(primary))
			if distance < best_distance:
				best_distance = distance
				best = {"cell": primary}
	return best


func _transport_rotation_for_cell(cell: Vector2i, def: Dictionary) -> int:
	var connection := _transport_stop_road_connection(cell, def, 0)
	if connection.is_empty():
		return 0
	var center := _building_center(cell, def, 0)
	var direction := _traffic_road_center(connection["cell"]) - center
	direction.y = 0.0
	if direction.length() < 0.01:
		return 0
	direction = direction.normalized()
	var best_rotation := 0
	var best_score := -INF
	for rotation in [0, 90, 180, 270]:
		var angle := deg_to_rad(float(rotation))
		var facade := Vector3(sin(angle), 0, cos(angle))
		var score := facade.dot(direction)
		if score > best_score:
			best_score = score
			best_rotation = rotation
	return best_rotation


func _coastal_rotation_for_cell(cell: Vector2i, def: Dictionary) -> int:
	var center := _building_center(cell, def, 0)
	var best_rotation := 0
	var best_score := INF
	for rotation in [0, 90, 180, 270]:
		var angle := deg_to_rad(float(rotation))
		var facade := Vector3(sin(angle), 0, cos(angle))
		var score := 0.0
		for distance in [4.0, 8.0, 12.0]:
			var sample := center + facade * float(distance)
			if island.is_sea_at(sample.x, sample.z):
				score -= 100.0
			else:
				score += maxf(0.0, island.terrain_height_at(sample.x, sample.z))
		if score < best_score:
			best_score = score
			best_rotation = int(rotation)
	return best_rotation


func _coastal_placement_valid(cell: Vector2i, def: Dictionary, rotation: int) -> bool:
	var cells := _building_cells(cell, def, rotation)
	var minimum_height := INF
	for c in cells:
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			return false
		var point := build_cell_center(c)
		if not island.is_constructible_at(point.x, point.z):
			return false
		var height: float = island.terrain_height_at(point.x, point.z)
		minimum_height = minf(minimum_height, height)
	if minimum_height > 1.65:
		return false
	var center := _building_center(cell, def, rotation)
	var radius := maxf(5.0, float(maxi(_size_x(def), _size_z(def))) * BUILD_CELL)
	for distance in [radius * 0.55, radius]:
		for index in range(16):
			var angle := float(index) * TAU / 16.0
			var sample := center + Vector3(cos(angle), 0, sin(angle)) * float(distance)
			if island.is_sea_at(sample.x, sample.z):
				return true
	return false


func _terrain_allows_building(cell: Vector2i, def: Dictionary, rotation: int, kind: String = "") -> bool:
	var traffic_road := _is_traffic_road_type(kind)
	for c in _building_cells(cell, def, rotation):
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			return false
		var point := build_cell_center(c)
		if island.is_mountain_at(point.x, point.z):
			return false
		var river: bool = island.is_river_at(point.x, point.z)
		var bank: bool = island.is_river_bank_at(point.x, point.z)
		if traffic_road:
			if not island.is_constructible_at(point.x, point.z) and not river and not bank:
				return false
		elif not island.is_constructible_at(point.x, point.z) or river:
			return false
	if def.get("coastal", false) and not _coastal_placement_valid(cell, def, rotation):
		return false
	return true


func _building_cells(cell: Vector2i, def: Dictionary, rotation: int = 0) -> Array:
	var dimensions := _rotated_sizes(def, rotation)
	var cells: Array = []
	for dx in range(dimensions.x):
		for dz in range(dimensions.y):
			cells.append(cell + Vector2i(dx, dz))
	return cells


func _building_center(cell: Vector2i, def: Dictionary, rotation: int = 0) -> Vector3:
	var dimensions := _rotated_sizes(def, rotation)
	var center := build_cell_center(cell)
	center += Vector3(BUILD_CELL * (dimensions.x - 1) / 2.0, 0, BUILD_CELL * (dimensions.y - 1) / 2.0)
	return center


func _rotated_building_cell(cell: Vector2i, def: Dictionary, old_rotation: int, new_rotation: int) -> Vector2i:
	var old_center := _building_center(cell, def, old_rotation)
	var dimensions := _rotated_sizes(def, new_rotation)
	var base := old_center - Vector3(BUILD_CELL * (dimensions.x - 1) / 2.0, 0, BUILD_CELL * (dimensions.y - 1) / 2.0)
	return world_to_build_cell(base)


func _building_radius(def: Dictionary) -> float:
	return 2.0 + float(maxi(_size_x(def), _size_z(def))) * 0.5


func _building_scale(kind: String, def: Dictionary, level: int, rotation: int, include_growth: bool = true) -> Vector3:
	var visual_level := clampi(level, 1, MAX_BUILDING_LEVEL)
	if _is_road_type(kind) or def.get("transport_model", false):
		return Vector3.ONE
	if kind == "centre_echanges":
		return Vector3.ONE
	if _size_x(def) == 1 and _size_z(def) == 1:
		return Vector3.ONE
	if kind == "mairie":
		return Vector3.ONE * (float(maxi(_size_x(def), _size_z(def))) * 0.5)
	if def.get("content_model", false):
		return Vector3(float(_size_x(def)) * 0.5, float(maxi(_size_x(def), _size_z(def))) * 0.5, float(_size_z(def)) * 0.5)
	if def.get("utility", false):
		return Vector3.ONE * _size_scale(_size_x(def))
	var size := maxi(_size_x(def), _size_z(def))
	var scale_factor := _size_scale(size)
	if include_growth and def["cat"] != "habitation":
		scale_factor *= 1.0 + float(visual_level - 1) * 0.08
	return Vector3.ONE * scale_factor


func _apply_building_scale(node: Node3D, kind: String, def: Dictionary, level: int, rotation: int) -> void:
	if node == null or not is_instance_valid(node):
		return
	var size := maxi(_size_x(def), _size_z(def))
	if size <= 1 or _is_road_type(kind):
		node.scale = Vector3.ONE
	elif def["cat"] == "habitation" and not def.get("content_model", false):
		node.scale = Vector3.ONE * _size_scale(_size_x(def))
	else:
		node.scale = _building_scale(kind, def, level, rotation, true)


func _size_scale(size: int) -> float:
	return float(size) * 0.5


func _update_item_action_controls() -> void:
	var visible := action_cell.x >= 0 and buildings.has(action_cell)
	if sell_item_button != null:
		sell_item_button.visible = visible
		sell_item_button.tooltip_text = "Annuler le deplacement" if moving_ghost != null else "Annuler la selection"
	if rotate_item_button != null:
		rotate_item_button.visible = visible
	if move_item_button != null:
		move_item_button.visible = visible
	if visible:
		if cancel_road_button != null:
			cancel_road_button.visible = false
		if rotation_button != null:
			rotation_button.visible = false
	else:
		_update_road_controls()


func _begin_item_move(cell: Vector2i) -> void:
	if not buildings.has(cell):
		return
	if moving_ghost != null:
		_cancel_item_move()
	action_cell = cell
	var b: Dictionary = buildings[cell]
	var original: Node3D = b["node"]
	moving_original = original
	moving_from_cell = cell
	moving_to_cell = cell
	moving_valid = true
	moving_ghost = make_building(b["type"], int(b["level"]))
	moving_ghost.position = original.position
	moving_ghost.rotation = original.rotation
	moving_ghost.scale = original.scale
	_set_ghost_material(moving_ghost)
	moving_ghost.set_meta("valid", true)
	add_child(moving_ghost)
	original.visible = false
	_invalidate_visibility_cache()
	_set_selected("Glisse pour deplacer - utilise la troisieme icône pour valider")
	_update_item_action_controls()
	touch_roles.clear()
	if touches.size() == 1:
		touch_roles[touches.keys()[0]] = "item"


func _can_move_item(target: Vector2i, from: Vector2i) -> bool:
	if not buildings.has(from):
		return false
	var b: Dictionary = buildings[from]
	var def: Dictionary = DEFS[b["type"]]
	var rotation := int(b.get("rotation", 0))
	var target_cells := _building_cells(target, def, rotation)
	var original_cells := _building_cells(from, def, rotation)
	var traffic_move := _is_traffic_road_type(str(b["type"]))
	for c in target_cells:
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			return false
		if occupied.has(c) and not original_cells.has(c) and not (traffic_move and river_cells.has(c)):
			return false
	var center := _building_center(target, def, rotation)
	if not _terrain_allows_building(target, def, rotation, str(b["type"])):
		return false
	return not island.nature_near(center, _building_radius(def))


func _touch_on_node(node: Node3D, screen_pos: Vector2) -> bool:
	if node == null or camera == null or not is_instance_valid(node) or not node.visible:
		return false
	var ray_origin := camera.project_ray_origin(screen_pos)
	var ray_direction := camera.project_ray_normal(screen_pos).normalized()
	if node.has_meta("pick_aabb"):
		var box: AABB = node.get_meta("pick_aabb")
		var inverse := node.global_transform.affine_inverse()
		var local_origin := inverse * ray_origin
		var local_direction := inverse.basis * ray_direction
		return _ray_aabb_distance(local_origin, local_direction, box) >= 0.0
	if camera.is_position_behind(node.global_position):
		return false
	var center := node.global_position + Vector3(0, node.scale.y, 0)
	return camera.unproject_position(center).distance_to(screen_pos) <= 100.0


func _touch_on_moving_item(screen_pos: Vector2) -> bool:
	return _touch_on_node(moving_ghost, screen_pos)


func _touch_on_placement_ghost(screen_pos: Vector2) -> bool:
	return _touch_on_node(ghost_node, screen_pos)


func _update_moving_ghost(screen_pos: Vector2) -> void:
	if moving_ghost == null or not buildings.has(moving_from_cell):
		return
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		moving_ghost.visible = false
		moving_valid = false
		return
	var cell := world_to_build_cell(hit)
	var b: Dictionary = buildings[moving_from_cell]
	var def: Dictionary = DEFS[b["type"]]
	var rotation := int(b.get("rotation", 0))
	var center := _building_center(cell, def, rotation)
	var h: float = island.terrain_height_at(center.x, center.z)
	var moving_height := maxf(h, 1.0) if bool(b.get("bridge", false)) else h
	moving_ghost.position = Vector3(center.x, moving_height + 0.04, center.z)
	moving_ghost.rotation.y = deg_to_rad(rotation)
	moving_ghost.visible = true
	moving_to_cell = cell
	moving_valid = _can_move_item(cell, moving_from_cell)
	if moving_ghost.get_meta("valid", true) != moving_valid:
		moving_ghost.set_meta("valid", moving_valid)
		_set_ghost_material_color(moving_ghost, moving_valid)


func _commit_item_move() -> void:
	if moving_ghost == null or not buildings.has(moving_from_cell):
		_clear_item_actions()
		return
	var old_cell := moving_from_cell
	var new_cell := moving_to_cell
	if not moving_valid:
		moving_ghost.set_meta("valid", false)
		_set_ghost_material_color(moving_ghost, false)
		_message("Position invalide : choose une case libre et constructive")
		return
	if new_cell == old_cell:
		_message("Deplace l'objet avant de valider sa nouvelle position")
		return
	var b: Dictionary = buildings[old_cell]
	var def: Dictionary = DEFS[b["type"]]
	var rotation := int(b.get("rotation", 0))
	var original: Node3D = b["node"]
	for c in _building_cells(old_cell, def, rotation):
		if bool(b.get("bridge", false)) and river_cells.has(c):
			occupied[c] = true
			cell_to_primary[c] = river_cells[c]
		else:
			occupied.erase(c)
			cell_to_primary.erase(c)
	buildings.erase(old_cell)
	var center := _building_center(new_cell, def, rotation)
	var h: float = island.terrain_height_at(center.x, center.z)
	original.position = Vector3(center.x, maxf(h, 1.0) if bool(b.get("bridge", false)) else h, center.z)
	original.visible = true
	b["node"] = original
	for c in _building_cells(new_cell, def, rotation):
		occupied[c] = true
		cell_to_primary[c] = new_cell
	buildings[new_cell] = b
	_mark_buildings_changed()
	if b["coin"] != null:
		b["coin"].position = original.position + Vector3(0, _coin_height(b["type"], int(b["level"])) * original.scale.y + 1.0, 0)
	moving_ghost.queue_free()
	moving_ghost = null
	moving_original = null
	moving_from_cell = Vector2i(-1, -1)
	moving_to_cell = Vector2i(-1, -1)
	moving_valid = false
	action_cell = new_cell
	if _is_road_type(b["type"]):
		_refresh_road_network()
	_clear_item_actions()
	_update_stats()


func _cancel_item_move() -> void:
	if moving_ghost != null:
		moving_ghost.queue_free()
		moving_ghost = null
	if moving_original != null:
		moving_original.visible = true
		moving_original = null
		_invalidate_visibility_cache()
	moving_from_cell = Vector2i(-1, -1)
	moving_to_cell = Vector2i(-1, -1)
	moving_valid = false
	_set_selected("Objet selectionne")
	_update_item_action_controls()
	touch_roles.clear()
	touch_gesture = "none"
	touch_gesture_start_positions.clear()


func _clear_item_actions() -> void:
	if moving_ghost != null:
		moving_ghost.queue_free()
		moving_ghost = null
	if moving_original != null:
		moving_original.visible = true
		moving_original = null
		_invalidate_visibility_cache()
	action_cell = Vector2i(-1, -1)
	moving_from_cell = Vector2i(-1, -1)
	moving_to_cell = Vector2i(-1, -1)
	moving_valid = false
	if sell_item_button != null:
		sell_item_button.visible = false
	if rotate_item_button != null:
		rotate_item_button.visible = false
	if move_item_button != null:
		move_item_button.visible = false
	_update_road_controls()
	touch_roles.clear()
	touch_gesture = "none"
	touch_gesture_start_positions.clear()


func _sell_action_item() -> void:
	if _is_unified_placement_mode():
		_cancel_road_mode()
		return
	if moving_ghost != null or moving_original != null:
		_cancel_item_move()
		_clear_item_actions()
		mode = "explorer"
		_update_road_controls()
		_set_selected("Mode Explorer")
		return
	if road_edit_mode:
		_sell_selected_roads()
		return
	if action_cell.x < 0 or not buildings.has(action_cell):
		return
	_clear_item_actions()
	mode = "explorer"
	_update_road_controls()
	_set_selected("Mode Explorer")


func _return_to_base() -> void:
	mode = "explorer"
	build_rotation = 0
	build_rotation_manual = false
	_clear_demolish_hover()
	_clear_ghost()
	if info_panel != null:
		info_panel.visible = false
	if build_info_panel != null:
		build_info_panel.visible = false
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	if menu_panel != null:
		menu_panel.visible = false
	_set_selected("Mode Explorer")
	_update_road_controls()
	_update_stats()


func _rotate_action_item() -> void:
	if _is_unified_placement_mode():
		_rotate_build_item()
		return
	if road_edit_mode:
		_rotate_selected_roads()
		return
	if action_cell.x < 0 or not buildings.has(action_cell):
		return
	var b: Dictionary = buildings[action_cell]
	var rotation := (int(b.get("rotation", 0)) + 90) % 360
	b["rotation"] = rotation
	b["node"].rotation.y = deg_to_rad(rotation)
	if moving_ghost != null:
		moving_ghost.rotation.y = deg_to_rad(rotation)
	if _is_road_type(b["type"]):
		b["auto_rotation"] = false
		if moving_ghost == null:
			_refresh_road_network()
	_message("Rotation : %d°" % rotation)


func _is_unified_placement_mode() -> bool:
	return _is_building_placement_mode() and not _is_voirie_type(mode) and moving_ghost == null and action_cell.x < 0


func _on_move_action_pressed() -> void:
	if _is_unified_placement_mode():
		_validate_new_placement()
	else:
		_toggle_move_action()


func _validate_new_placement() -> void:
	if ghost_node == null or not ghost_node.visible or ghost_cell.x < 0:
		_message("Positionne d'abord le fantôme sur la carte.")
		return
	if not bool(ghost_node.get_meta("valid", false)):
		_message("Emplacement invalide : la construction est annulée.")
		return
	var cell := ghost_cell
	if _place_building_at_cell(cell):
		_return_to_base()
	else:
		_message("Emplacement invalide : vérifie les cases et le terrain.")


func _toggle_move_action() -> void:
	if action_cell.x < 0 or not buildings.has(action_cell):
		return
	if moving_ghost != null:
		_commit_item_move()
	else:
		_begin_item_move(action_cell)


func _on_long_press(screen_pos: Vector2) -> void:
	_clear_ghost()
	var cell = _building_at_screen(screen_pos)
	if cell != null:
		var b: Dictionary = buildings[cell]
		var def: Dictionary = DEFS[b["type"]]
		var is_route: bool = _is_road_type(b["type"])
		var is_deco: bool = def["cat"] == "commodites"
		if is_route or is_deco:
			action_cell = Vector2i(-1, -1)
			pan_after_press = true
			_set_selected("Deplacement de la vue")
			_update_item_action_controls()
			return
		action_cell = cell
		_begin_item_move(cell)
	else:
		action_cell = Vector2i(-1, -1)
		pan_after_press = true
		_set_selected("Deplacement de la vue")
		_update_item_action_controls()


func _release_long_press(screen_pos: Vector2) -> void:
	if moving_ghost != null:
		_update_moving_ghost(screen_pos)
		_set_selected("Utilise la troisieme icône pour valider - X pour annuler")
	pan_after_press = false
	long_press_done = false
	press_active = false


func _finish_placement() -> void:
	_clear_ghost()
	build_rotation = 0
	build_rotation_manual = false
	if rotation_button != null:
		rotation_button.text = "Rotation : 0°"
	_set_selected("%s sélectionnée - touche pour en poser une autre" % DEFS[mode]["name"])
	_update_road_controls()


func xp_needed() -> int:
	return Utilities.xp_needed_for_level(level)


func add_xp(amount: int) -> void:
	if level >= MAX_LEVEL:
		return
	xp += amount
	while level < MAX_LEVEL and xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		_on_level_up()
	_update_stats()


func _on_level_up() -> void:
	_refresh_unlocks()
	var unlocked_names := ""
	for kind in DEFS:
		if DEFS[kind]["unlock"] == level:
			if unlocked_names != "":
				unlocked_names += ", "
			unlocked_names += DEFS[kind]["name"]
	if level >= MAX_LEVEL:
		_message("Niveau maximum de 100 atteint ! Bravo !")
	elif unlocked_names != "":
		_message("Niveau %d ! Debloqué : %s !" % [level, unlocked_names])
	else:
		_message("Niveau %d atteint !" % level)


func _invalidate_visibility_cache() -> void:
	visibility_cache_valid = false
	visibility_timer = 1.0


func _mark_buildings_changed() -> void:
	buildings_revision += 1
	_invalidate_visibility_cache()


func _update_visibility() -> void:
	if camera == null:
		return
	var cam_pos := camera.global_position
	var profile := PerformanceConfig.get_profile(performance_profile)
	var max_distance := maxf(120.0, minf(cam_dist * 1.5, float(profile["visibility_distance"])))
	if visibility_cache_valid \
			and visibility_cache_camera_position.is_equal_approx(cam_pos) \
			and is_equal_approx(visibility_cache_cam_dist, cam_dist) \
			and visibility_cache_profile == performance_profile \
			and visibility_cache_buildings_revision == buildings_revision \
			and visibility_cache_building_count == buildings.size():
		return
	var max_dist_sq := max_distance * max_distance
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var node: Node3D = b["node"]
		if node == null or not is_instance_valid(node):
			continue
		var dist_sq := node.global_position.distance_squared_to(cam_pos)
		var should_be_visible := dist_sq <= max_dist_sq
		if node.visible != should_be_visible:
			node.visible = should_be_visible
	visibility_cache_camera_position = cam_pos
	visibility_cache_cam_dist = cam_dist
	visibility_cache_profile = performance_profile
	visibility_cache_buildings_revision = buildings_revision
	visibility_cache_building_count = buildings.size()
	visibility_cache_valid = true
	visibility_rebuild_count += 1


func _process(delta: float) -> void:
	if not application_active:
		return
	clock_timer += delta
	if clock_timer >= _performance_interval(0.25):
		var elapsed := clock_timer
		clock_timer = 0.0
		_update_utility_services(elapsed)
	visibility_timer += delta
	if visibility_timer >= _performance_interval(0.5):
		visibility_timer = 0.0
		_update_visibility()
	if press_active and not long_press_done and moving_ghost == null and not road_stroke_active:
		press_elapsed += delta
		if not press_checked and press_elapsed >= 0.35:
			press_checked = true
			var long_cell = _building_at_screen(press_start)
			if long_cell != null:
				var lb: Dictionary = buildings[long_cell]
				var ldef: Dictionary = DEFS[lb["type"]]
				if _is_road_type(lb["type"]) or ldef["cat"] == "commodites":
					press_target_cell = Vector2i(-1, -1)
				else:
					press_target_cell = long_cell
			else:
				press_target_cell = Vector2i(-1, -1)
			if press_target_cell.x < 0:
				long_press_done = true
				pan_after_press = true
				_clear_ghost()
				_set_selected("Deplacement de la vue")
		var hold_threshold := 3.0
		if hover_cell == press_target_cell and press_target_cell.x >= 0:
			hold_threshold = 0.8
		if press_target_cell.x >= 0 and press_elapsed >= hold_threshold:
			long_press_done = true
			_on_long_press(press_start)
	_update_hover(delta)
	_update_notification_entries(delta)
	_update_traffic(delta)
	_update_transport(delta)
	message_timer += delta
	if message_timer >= 4.0 and message_label != null and message_label.visible:
		message_label.visible = false
	selected_timer += delta
	if selected_timer >= 6.0 and selected_label != null and selected_label.visible:
		selected_label.visible = false
	notification_hide_timer += delta
	if notification_hide_timer >= 5.0 and notification_label != null and notification_label.visible:
		notification_label.visible = false
	objective_timer += delta
	if objective_timer >= _performance_interval(1.0):
		objective_timer = 0.0
		_check_objectives()
	autosave_timer += delta
	if autosave_timer >= 30.0:
		autosave_timer = 0.0
		save_game()
	growth_timer += delta
	if growth_timer >= _performance_interval(2.0):
		growth_timer = 0.0
		_update_population()
	progress_timer += delta
	if progress_timer >= _performance_interval(0.25):
		_update_progress(progress_timer)
		progress_timer = 0.0
	produce_timer += delta
	if produce_timer >= _performance_interval(0.5):
		_produce(produce_timer)
		produce_timer = 0.0
	notification_timer += delta
	if notification_timer >= _performance_interval(2.0):
		notification_timer = 0.0
		_update_notification()
	if info_panel != null and info_panel.visible and info_countdown != null and info_countdown.visible:
		if buildings.has(info_cell):
			_update_countdown_label(buildings[info_cell])

	var fwd := _ground_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var move := Vector3.ZERO
	if Input.is_key_pressed(KEY_UP):
		move += fwd
	if Input.is_key_pressed(KEY_DOWN):
		move -= fwd
	if Input.is_key_pressed(KEY_LEFT):
		move -= right
	if Input.is_key_pressed(KEY_RIGHT):
		move += right
	if move != Vector3.ZERO:
		pivot.position += move.normalized() * PAN_SPEED * delta
		_clamp_pivot()


func _current_game_minute() -> float:
	return Construction.absolute_minute(utility_services.day, utility_services.minute)


func _set_construction_site_visual(b: Dictionary, active: bool) -> void:
	var node: Node3D = b.get("node", null)
	if node == null or not is_instance_valid(node):
		return
	var existing = node.get_meta("construction_site_node") if node.has_meta("construction_site_node") else null
	if not active:
		if existing != null and is_instance_valid(existing):
			existing.queue_free()
		if node.has_meta("construction_site_node"):
			node.remove_meta("construction_site_node")
		return
	if existing != null:
		return
	var site := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(3.6, 0.18, 3.6)
	site.mesh = mesh
	site.position = Vector3(0, 0.12, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.65, 0.12, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	site.material_override = mat
	site.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(site)
	node.set_meta("construction_site_node", site)


func _update_construction_progress(b: Dictionary) -> void:
	if construction_progress_bar == null:
		return
	var active := not Construction.is_operational(b, _current_game_minute())
	construction_progress_bar.visible = active
	if active:
		construction_progress_bar.value = Construction.progress_ratio(b, _current_game_minute()) * 100.0


func _update_constructions(notify: bool = true) -> void:
	var current := _current_game_minute()
	var refresh_info := false
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not b.has("construction_duration") or float(b["construction_duration"]) <= 0.0:
			continue
		if not bool(b.get("construction_complete", false)) and Construction.remaining_minutes(b, current) <= 0.001:
			b["construction_complete"] = true
			refresh_info = refresh_info or cell == info_cell
		var complete := bool(b.get("construction_complete", false))
		_set_construction_site_visual(b, not complete)
		if complete and not bool(b.get("construction_notified", false)):
			b["construction_notified"] = true
			if notify:
				_message("Construction terminée : %s" % building_display_name(str(b["type"]), int(b.get("level", 1))))
	if refresh_info and info_panel != null and info_panel.visible and buildings.has(info_cell):
		_open_building_info(info_cell)
	elif info_panel != null and info_panel.visible and buildings.has(info_cell):
		_update_construction_progress(buildings[info_cell])
		if not Construction.is_operational(buildings[info_cell], current):
			info_next.text = "Avancement : %.0f %%" % (Construction.progress_ratio(buildings[info_cell], current) * 100.0)
			_update_countdown_label(buildings[info_cell])


func _apply_offline_construction_time(parsed: Dictionary) -> void:
	var saved_timestamp := float(parsed.get("saved_at_unix", 0.0))
	if saved_timestamp <= 0.0 or is_equal_approx(saved_timestamp, loaded_save_timestamp):
		return
	loaded_save_timestamp = saved_timestamp
	var offline_seconds := maxf(0.0, Time.get_unix_time_from_system() - saved_timestamp)
	var offline_minutes := offline_seconds * Construction.GAME_MINUTES_PER_REAL_SECOND
	if offline_minutes <= 0.0:
		return
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not b.has("construction_duration") or float(b["construction_duration"]) <= 0.0 or bool(b.get("construction_complete", false)):
			continue
		var remaining := Construction.remaining_minutes(b, current)
		if offline_minutes >= remaining:
			b["construction_complete"] = true
			b["construction_start"] = current - float(b["construction_duration"])
			b["construction_notified"] = false
		else:
			b["construction_start"] = float(b.get("construction_start", current)) - offline_minutes


func _update_progress(delta: float) -> void:
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current):
			continue
		var def: Dictionary = DEFS[b["type"]]
		var time: float = def["time"]
		if time <= 0.0:
			continue
		b["progress"] += delta


func _is_private_commercial(b: Dictionary, def: Dictionary) -> bool:
	return Commercial.is_commercial(def) and str(b.get("revenue_owner", "private")) != "municipal"


func _set_pending_fiscal(b: Dictionary, category: String, amount: int) -> void:
	if amount <= 0 or not FiscalSystem.CATEGORIES.has(category):
		return
	b["pending_fiscal_tax"] = int(b.get("pending_fiscal_tax", 0)) + amount
	b["pending_fiscal_category"] = category


func _fiscal_pending_totals() -> Dictionary:
	var result := {"residential": 0, "commercial": 0, "industrial": 0}
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var category := str(b.get("pending_fiscal_category", ""))
		if result.has(category):
			result[category] += int(b.get("pending_fiscal_tax", 0))
	return result


func _fiscal_tax_bases() -> Dictionary:
	var result := {
		"residential": float(population) * float(Economy.POP_TAX_PER_HABITANT),
		"commercial": 0.0,
		"industrial": 0.0
	}
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current) or not DEFS.has(b["type"]):
			continue
		var def: Dictionary = DEFS[b["type"]]
		var category := FiscalSystem.category_for_def(def)
		if not FiscalSystem.CATEGORIES.has(category) or not result.has(category) or category == "residential":
			continue
		var commercial_result := Commercial.evaluate_building(str(b["type"]), def, b, cell, buildings, DEFS, population, bonheur, level, utility_services, false, current)
		result[category] += float(commercial_result["revenue"])
	return result


func _produce(delta: float) -> void:
	var produced := false
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current):
			continue
		var def: Dictionary = DEFS[b["type"]]
		if not b.has("revenue_owner"):
			b["revenue_owner"] = "private" if Commercial.is_commercial(def) else "municipal"
		var time: float = def["time"]
		if time <= 0.0:
			continue
		while b["progress"] >= time:
			b["progress"] -= time
			var gain: int = int(def["income"]) * b["level"]
			var goods_cost := 0.0
			var private_expenses := 0.0
			if Commercial.is_commercial(def):
				var commercial_result := Commercial.evaluate_building(str(b["type"]), def, b, cell, buildings, DEFS, population, bonheur, level, utility_services, _is_private_commercial(b, def), current)
				gain = int(commercial_result["revenue"])
				goods_cost = float(commercial_result["goods_cost"])
				if def["random"]:
					gain = int(gain * rng.randf_range(0.5, 1.5))
					goods_cost = float(gain) * float(commercial_result["goods_ratio"])
				var fiscal_category := FiscalSystem.category_for_def(def)
				_set_pending_fiscal(b, fiscal_category, fiscal_system.tax_for(fiscal_category, gain))
				b["pending_goods_cost"] = float(b.get("pending_goods_cost", 0.0)) + goods_cost
				if _is_private_commercial(b, def):
					private_expenses = goods_cost + float(commercial_result["fixed_cycle"]) + float(commercial_result["chargeable_resource_cycle"])
					b["pending_private_expenses"] = float(b.get("pending_private_expenses", 0.0)) + private_expenses
					b["resource_supplied"] = {}
					b["resource_imported_supplied"] = {}
				else:
					utility_services.record_commercial_goods_cost(goods_cost)
			else:
				if def.get("collective_residence", false):
					gain = int(Utilities.housing_residents_for_cell(buildings, DEFS, cell, population) * POP_TAX_PER_HABITANT)
				if def.get("population_tax", false):
					gain = fiscal_system.residential_tax(population)
					_set_pending_fiscal(b, "residential", gain)
				if def["random"]:
					gain = int(gain * rng.randf_range(0.5, 1.5))
			if gain > 0:
				b["pending"] += gain
			if def["cat"] != "habitation" and (gain > 0 or private_expenses > 0.0):
				_ensure_coin(b)
				b["coin"].visible = true
				produced = true
	if produced:
		_update_stats()


func _coin_height(kind: String, building_level: int = 1) -> float:
	building_level = clampi(building_level, 1, MAX_BUILDING_LEVEL)
	var def: Dictionary = DEFS[kind]
	if def.get("collective_residence", false):
		return float(def.get("coin_h", 6.0))
	if def["cat"] == "habitation":
		var height := housing_height(def["hcat"], building_level)
		if def["hcat"] == "gratte_ciel":
			return height + 1.8
		return height + 1.2
	if kind == "mairie":
		return 5.0
	if def.has("coin_h"):
		return def["coin_h"]
	var csize: int = def.get("size", 1)
	if csize >= 3:
		return 5.5
	if csize == 2:
		return 4.0
	return 3.0


func _ensure_coin(b: Dictionary) -> void:
	if b["coin"] != null or DEFS[b["type"]]["cat"] == "habitation":
		return
	var coin := Sprite3D.new()
	coin.texture = _indicator_icon("argent")
	coin.pixel_size = 6.0 / float(coin.texture.get_width())
	coin.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	coin.no_depth_test = false
	coin.position = b["node"].position + Vector3(0, _coin_height(b["type"], int(b["level"])) * b["node"].scale.y + 1.0, 0)
	coin.visible = false
	add_child(coin)
	b["coin"] = coin


func _coin_at_screen(screen_pos: Vector2) -> Variant:
	var best := 60.0
	var result = null
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var def: Dictionary = DEFS[b["type"]]
		if def["cat"] == "habitation":
			continue
		var private_due := _is_private_commercial(b, def) and float(b.get("pending_private_expenses", 0.0)) > 0.0
		if (b["pending"] <= 0 and not private_due) or b["coin"] == null or not b["coin"].visible:
			continue
		if camera.is_position_behind(b["coin"].global_position):
			continue
		var d := camera.unproject_position(b["coin"].global_position).distance_to(screen_pos)
		if d < best:
			best = d
			result = cell
	return result


func _collect_building(cell: Vector2i) -> void:
	if not buildings.has(cell):
		return
	var b: Dictionary = buildings[cell]
	var def: Dictionary = DEFS[b["type"]]
	if def["cat"] == "habitation":
		_message("Les revenus des habitations se recuperent a la mairie.")
		return
	var private_commercial := _is_private_commercial(b, def)
	var gain: int = b["pending"]
	var private_expenses := float(b.get("pending_private_expenses", b.get("pending_goods_cost", 0.0)))
	var fiscal_tax := maxi(0, int(b.get("pending_fiscal_tax", 0)))
	var fiscal_category := str(b.get("pending_fiscal_category", ""))
	if not FiscalSystem.CATEGORIES.has(fiscal_category):
		fiscal_tax = 0
		fiscal_category = ""
	if gain <= 0 and not (private_commercial and (private_expenses > 0.0 or fiscal_tax > 0)):
		return
	if private_commercial:
		var net_private := snappedf(float(gain) - private_expenses - float(fiscal_tax), 0.01)
		private_argent = snappedf(private_argent + net_private, 0.01)
		if fiscal_tax > 0 and FiscalSystem.CATEGORIES.has(fiscal_category):
			argent += fiscal_tax
			total_collected += fiscal_tax
			fiscal_system.record_collection(fiscal_category, fiscal_tax)
			_message("Benefice prive net apres impôt : %s - impôt municipal : +%s" % [Economy.format_exact(net_private), Economy.format_money(fiscal_tax)])
		else:
			_message("Benefice prive net : %s (hors tresorerie municipale)" % Economy.format_exact(net_private))
	else:
		argent += gain
		total_collected += gain
		if fiscal_tax > 0 and FiscalSystem.CATEGORIES.has(fiscal_category):
			fiscal_system.record_collection(fiscal_category, mini(fiscal_tax, gain))
		_message("Revenus municipaux collectes : +%s" % Economy.format_money(gain))
	b["pending"] = 0
	b["pending_goods_cost"] = 0.0
	b["pending_private_expenses"] = 0.0
	b["pending_fiscal_tax"] = 0
	b["pending_fiscal_category"] = ""
	if b["coin"] != null:
		b["coin"].visible = false
	_update_notification()


func _housing_pending_total() -> int:
	var total := 0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if DEFS[b["type"]]["cat"] == "habitation":
			total += int(b["pending"])
	return total


func _collect_all_housing_income() -> void:
	var total := 0
	var count := 0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if DEFS[b["type"]]["cat"] != "habitation":
			continue
		var gain := int(b["pending"])
		if gain <= 0:
			continue
		total += gain
		count += 1
		b["pending"] = 0
		if b["coin"] != null:
			b["coin"].visible = false
	if total <= 0:
		_message("Aucun revenu d'habitation a recuperer.")
		return
	argent += total
	total_collected += total
	_message("Revenus municipaux des habitations collectes : +%s (%d logement(s))" % [Economy.format_money(total), count])
	_update_stats()
	_update_notification()
	if info_panel != null and info_panel.visible and info_cell.x >= 0 and buildings.has(info_cell):
		if buildings[info_cell]["type"] == "mairie":
			_open_public_services_info()


func _ground_forward() -> Vector3:
	if camera == null:
		return Vector3.FORWARD
	var fwd := -camera.global_transform.basis.z
	fwd.y = 0
	return fwd.normalized()


func _pan(delta_screen: Vector2) -> void:
	var fwd := _ground_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var k := 0.3 * cam_dist / 184.0
	pivot.position -= right * delta_screen.x * k
	pivot.position += fwd * delta_screen.y * k
	_clamp_pivot()
	_update_camera()


func _clamp_pivot() -> void:
	var half := MAP_CELLS * BUILD_CELL / 2.0
	pivot.position.x = clampf(pivot.position.x, -half, half)
	pivot.position.z = clampf(pivot.position.z, -half, half)


func _rotate_view(delta: Vector2) -> void:
	azimuth -= delta.x * 0.005
	elevation = clampf(elevation + delta.y * 0.003, deg_to_rad(20.0), deg_to_rad(80.0))
	_update_camera()


func _zoom(factor: float) -> void:
	cam_dist = clampf(cam_dist * factor, MIN_CAM_DIST, MAX_CAM_DIST)
	_update_camera()
	visibility_timer = 1.0


func _handle_two_finger_gesture(previous_positions: Dictionary) -> bool:
	if touches.size() < 2:
		return false
	var ids := touches.keys()
	var first_id = ids[0]
	var second_id = ids[1]
	var old_first: Vector2 = previous_positions.get(first_id, touches[first_id])
	var old_second: Vector2 = previous_positions.get(second_id, touches[second_id])
	var new_first: Vector2 = touches[first_id]
	var new_second: Vector2 = touches[second_id]
	var start_first: Vector2 = touch_gesture_start_positions.get(first_id, old_first)
	var start_second: Vector2 = touch_gesture_start_positions.get(second_id, old_second)
	var first_delta := new_first - old_first
	var second_delta := new_second - old_second
	var total_first := new_first - start_first
	var total_second := new_second - start_second
	var vertical_strength := minf(absf(total_first.y), absf(total_second.y))
	var horizontal_strength := minf(absf(total_first.x), absf(total_second.x))
	var vertical_opposed := total_first.y * total_second.y < 0.0 and vertical_strength >= 1.0
	var vertical_same := total_first.y * total_second.y > 0.0 and vertical_strength >= 1.0
	var horizontal_opposed := total_first.x * total_second.x < 0.0 and horizontal_strength >= 1.0
	var horizontal_motion := absf(total_first.x) + absf(total_second.x)
	var vertical_motion := absf(total_first.y) + absf(total_second.y)
	if vertical_opposed and vertical_motion >= TOUCH_GESTURE_MIN_TOTAL and vertical_motion > horizontal_motion * TOUCH_GESTURE_AXIS_RATIO:
		touch_gesture = "rotate"
	elif horizontal_opposed and horizontal_motion >= TOUCH_GESTURE_MIN_TOTAL and horizontal_motion > vertical_motion * TOUCH_GESTURE_AXIS_RATIO:
		touch_gesture = "zoom"
	elif vertical_same and vertical_motion >= TOUCH_GESTURE_MIN_TOTAL and vertical_motion > horizontal_motion * TOUCH_GESTURE_AXIS_RATIO:
		touch_gesture = "tilt"
	else:
		touch_gesture = "pan"
	pinch_dist = new_first.distance_to(new_second)
	match touch_gesture:
		"rotate":
			var rotation_delta := (first_delta.y - second_delta.y) * 0.005
			if absf(rotation_delta) > 0.00001:
				azimuth = wrapf(azimuth + rotation_delta, -PI, PI)
				_update_camera()
		"tilt":
			var tilt_delta := (first_delta.y + second_delta.y) * 0.5 * 0.003
			if absf(tilt_delta) > 0.00001:
				elevation = clampf(elevation + tilt_delta, deg_to_rad(20.0), deg_to_rad(80.0))
				_update_camera()
		"zoom":
			var old_distance := old_first.distance_to(old_second)
			var new_distance := new_first.distance_to(new_second)
			if old_distance > 0.1 and new_distance > 0.1 and absf(new_distance - old_distance) > 0.01:
				_zoom(clampf(old_distance / new_distance, 0.9, 1.1))
		_:
			if first_delta.length() + second_delta.length() < 0.5:
				return false
			_pan((first_delta + second_delta) * 0.5)
	return true


func _has_item_touch() -> bool:
	for role in touch_roles.values():
		if role == "item":
			return true
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		last_input_touch = true
		last_touch_msec = Time.get_ticks_msec()
	if (event is InputEventScreenTouch and not event.pressed) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed):
		_hide_xp_popup()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		last_input_touch = true
		last_touch_msec = Time.get_ticks_msec()
	elif event is InputEventMouseButton or event is InputEventMouseMotion:
		if last_input_touch and Time.get_ticks_msec() - last_touch_msec < TOUCH_MOUSE_GUARD_MS:
			return
		last_input_touch = false
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and (road_stroke_active or mode == "demolish"):
		_cancel_road_mode()
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_rotate_build_item()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		_update_hand_cursor(event.position)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			mouse_down = true
			tap_candidate = true
			moved = 0.0
			if mode == "demolish":
				_update_demolish_hover(event.position, true)
				demolish_click_cell = demolish_hover_cell
			if moving_ghost == null:
				press_active = mode != "demolish" and not _is_voirie_type(mode)
				press_elapsed = 0.0
				press_start = event.position
				press_checked = false
				press_target_cell = Vector2i(-1, -1)
				long_press_done = false
				pan_after_press = false
				if _is_voirie_type(mode):
					_begin_road_stroke(event.position)
				else:
					_update_ghost(event.position)
		else:
			mouse_down = false
			if road_stroke_active:
				_finish_road_stroke(event.position)
			elif moving_ghost != null:
				if tap_candidate and moved <= TAP_MAX_MOVE:
					handle_tap(event.position)
			elif long_press_done:
				_release_long_press(event.position)
			else:
				_update_ghost(event.position)
				if tap_candidate and moved <= TAP_MAX_MOVE:
					handle_tap(event.position)
			tap_candidate = false
			press_active = false
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		right_down = event.pressed
	elif event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(0.9)
		else:
			_zoom(1.1)
	elif event is InputEventMouseMotion:
		if mode == "demolish":
			_update_hand_cursor(event.position)
			return
		var camera_moved := false
		if mouse_down and not long_press_done:
			moved += event.relative.length()
			if moved > TAP_MAX_MOVE:
				tap_candidate = false
				press_active = false
		if road_stroke_active and mouse_down:
			_extend_road_stroke(event.position)
		elif right_down:
			_pan(event.relative)
			camera_moved = true
		elif moving_ghost != null:
			_update_moving_ghost(event.position)
		elif long_press_done:
			if pan_after_press:
				_pan(event.relative)
				camera_moved = true
		elif mouse_down and moved > TAP_MAX_MOVE:
			if cam_dist < 184.0:
				_pan(event.relative)
			else:
				_rotate_view(event.relative)
			camera_moved = true
		else:
			_update_ghost(event.position)
		if camera_moved:
			if ghost_node != null and not last_input_touch:
				ghost_node.visible = false
			_update_hand_cursor_position(event.position)
		else:
			_update_hand_cursor(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
			if moving_ghost != null:
				long_press_done = false
				pan_after_press = false
				if _touch_on_moving_item(event.position):
					touch_roles[event.index] = "item"
				else:
					touch_roles[event.index] = "camera"
			else:
				var placement_role := "camera"
				if not _is_voirie_type(mode) and _touch_on_placement_ghost(event.position):
					placement_role = "item"
				touch_roles[event.index] = placement_role
			if touches.size() == 1:
				tap_candidate = true
				moved = 0.0
				pinch_dist = 0.0
				touch_gesture = "none"
				touch_gesture_start_positions = touches.duplicate()
				if mode == "demolish":
					_update_demolish_hover(event.position, true)
					demolish_click_cell = demolish_hover_cell
				if moving_ghost == null:
					press_active = mode != "demolish" and not _is_voirie_type(mode) and touch_roles.get(event.index, "camera") != "item"
					press_elapsed = 0.0
					press_start = event.position
					press_checked = false
					press_target_cell = Vector2i(-1, -1)
					long_press_done = false
					pan_after_press = false
					if _is_voirie_type(mode):
						_begin_road_stroke(event.position)
					elif touch_roles.get(event.index, "camera") == "item":
						_update_ghost(event.position)
			else:
				tap_candidate = false
				press_active = false
				long_press_done = false
				pan_after_press = false
				touch_gesture = "none"
				touch_gesture_start_positions = touches.duplicate()
				if touches.size() == 2:
					var ids := touches.keys()
					var p1: Vector2 = touches[ids[0]]
					var p2: Vector2 = touches[ids[1]]
					pinch_dist = p1.distance_to(p2)
		else:
			var touch_role: String = touch_roles.get(event.index, "camera")
			if road_stroke_active:
				_finish_road_stroke(event.position)
			elif moving_ghost != null:
				if touch_role == "item" and touches.size() == 1 and tap_candidate and moved <= TAP_MAX_MOVE:
					handle_tap(event.position)
			elif long_press_done and touches.size() == 1:
				_release_long_press(event.position)
			else:
				if touch_role == "item" or (tap_candidate and moved <= TAP_MAX_MOVE):
					_update_ghost(event.position)
					if touches.size() == 1 and tap_candidate and moved <= TAP_MAX_MOVE:
						handle_tap(event.position)
			touch_roles.erase(event.index)
			touches.erase(event.index)
			tap_candidate = false
			if touches.is_empty():
				press_active = false
				touch_roles.clear()
			if touches.size() < 2:
				pinch_dist = 0.0
				touch_gesture = "none"
				touch_gesture_start_positions = touches.duplicate()
	elif event is InputEventScreenDrag:
		var previous_positions := touches.duplicate()
		var delta: Vector2 = event.position - touches.get(event.index, event.position)
		touches[event.index] = event.position
		if touches.size() == 1 and not long_press_done:
			moved += delta.length()
			if moved > TAP_MAX_MOVE:
				tap_candidate = false
				press_active = false
		if mode == "demolish":
			_update_hand_cursor(event.position)
			return
		if road_stroke_active and touches.size() == 1:
			_extend_road_stroke(event.position)
			_update_hand_cursor_position(event.position)
			return
		var camera_moved := false
		if moving_ghost != null:
			if touch_roles.get(event.index, "camera") == "item":
				_update_moving_ghost(event.position)
			elif not _has_item_touch() and touches.size() >= 2:
				if _handle_two_finger_gesture(previous_positions):
					camera_moved = true
			else:
				_pan(delta)
				camera_moved = true
		elif long_press_done:
			if pan_after_press and touches.size() == 1:
				_pan(delta)
				camera_moved = true
			elif touches.size() >= 2:
				if _handle_two_finger_gesture(previous_positions):
					camera_moved = true
		else:
			if touches.size() == 1:
				if touch_roles.get(event.index, "camera") == "item":
					_update_ghost(event.position)
				elif moved <= TAP_MAX_MOVE and not _is_building_placement_mode():
					_update_ghost(event.position)
			if touches.size() >= 2:
				if not _has_item_touch():
					if not _is_building_placement_mode():
						_clear_ghost()
					if _handle_two_finger_gesture(previous_positions):
						camera_moved = true
			elif moved > TAP_MAX_MOVE and touch_roles.get(event.index, "camera") != "item":
				_pan(delta)
				camera_moved = true
		if camera_moved:
			if ghost_node != null and not last_input_touch:
				ghost_node.visible = false
			_update_hand_cursor_position(event.position)
		else:
			_update_hand_cursor(event.position)


func handle_tap(screen_pos: Vector2) -> void:
	if build_info_panel != null and build_info_panel.visible:
		return
	if road_edit_mode:
		var road_cell = _building_at_screen(screen_pos)
		if road_cell != null and _is_road_type(buildings[road_cell]["type"]) and road_edit_cells.has(road_cell):
			if road_edit_selected.has(road_cell):
				road_edit_selected.erase(road_cell)
			else:
				road_edit_selected[road_cell] = true
			_update_road_edit_visuals()
		else:
			_exit_road_edit_mode()
		return
	if moving_ghost != null:
		_update_moving_ghost(screen_pos)
		_message("Utilise la troisieme icône pour valider le deplacement")
		return
	if mode == "demolish":
		_sell_at_screen(screen_pos)
		_update_stats()
		return
	if mode != "explorer":
		if _is_unified_placement_mode():
			_update_ghost(screen_pos)
			_message("Utilise les quatre flèches pour valider la construction.")
		else:
			_place_building(screen_pos)
		_update_stats()
		return
	var bus_id_tapped := _bus_at_screen(screen_pos)
	if not bus_id_tapped.is_empty():
		var bus_tap_now := Time.get_ticks_msec() / 1000.0
		if bus_id_tapped == last_bus_tap_id and bus_tap_now - last_bus_tap_time < 0.5:
			_open_bus_info(bus_id_tapped)
			last_bus_tap_id = ""
			last_bus_tap_time = 0.0
		else:
			last_bus_tap_id = bus_id_tapped
			last_bus_tap_time = bus_tap_now
			_message("Double-clic pour ouvrir la fiche du bus !")
		return
	var coin_cell = _coin_at_screen(screen_pos)
	if coin_cell != null:
		last_tap_cell = coin_cell
		last_tap_time = Time.get_ticks_msec() / 1000.0
		_collect_building(coin_cell)
		_update_stats()
		return
	var info_cell_tapped = _building_at_screen(screen_pos)
	if info_cell_tapped == null:
		var river_tapped = _river_primary_at_screen(screen_pos)
		if river_tapped != null:
			info_cell_tapped = river_tapped
	if info_cell_tapped != null:
		if rivers.has(info_cell_tapped):
			var now_river := Time.get_ticks_msec() / 1000.0
			if info_cell_tapped == last_tap_cell and now_river - last_tap_time < 0.5:
				_open_placed_info(info_cell_tapped)
				last_tap_cell = Vector2i(-1, -1)
				last_tap_time = 0.0
			else:
				last_tap_cell = info_cell_tapped
				last_tap_time = now_river
				_message("Double-clic pour ouvrir la fiche de la rivière !")
			return
		var b: Dictionary = buildings[info_cell_tapped]
		if _is_road_type(b["type"]):
			var now_route := Time.get_ticks_msec() / 1000.0
			if info_cell_tapped == last_tap_cell and now_route - last_tap_time < 0.5:
				_open_placed_info(info_cell_tapped)
				last_tap_cell = Vector2i(-1, -1)
				last_tap_time = 0.0
			else:
				last_tap_cell = info_cell_tapped
				last_tap_time = now_route
				_message("Double-clic pour ouvrir la fiche de la voirie !")
			return
		if DEFS[b["type"]]["cat"] != "habitation" and b["pending"] > 0 and b["coin"] != null and b["coin"].visible:
			last_tap_cell = info_cell_tapped
			last_tap_time = Time.get_ticks_msec() / 1000.0
			_collect_building(info_cell_tapped)
			_update_stats()
			return
		var now := Time.get_ticks_msec() / 1000.0
		if info_cell_tapped == last_tap_cell and now - last_tap_time < 0.5:
			_open_placed_info(info_cell_tapped)
			last_tap_cell = Vector2i(-1, -1)
			last_tap_time = 0.0
		else:
			last_tap_cell = info_cell_tapped
			last_tap_time = now
			if DEFS[b["type"]]["cat"] == "habitation" and b["pending"] > 0:
				_message("Revenus de cette habitation : %d. Récupère-les à la mairie." % b["pending"])
			else:
				_message("Touche une deuxieme fois pour ouvrir le batiment !")
		return
	var removed: String = island.try_remove_at_screen(screen_pos, camera)
	if removed == "":
		_message("Rien a enlever ici. Touche un arbre ou une roche !")
	else:
		_message("Un %s a ete enleve !" % removed)
	_update_stats()


func build_cell_center(cell: Vector2i) -> Vector3:
	return Vector3(
		cell.x * BUILD_CELL + BUILD_CELL / 2.0 - MAP_CELLS * BUILD_CELL / 2.0,
		0,
		cell.y * BUILD_CELL + BUILD_CELL / 2.0 - MAP_CELLS * BUILD_CELL / 2.0
	)


func world_to_build_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori((p.x + MAP_CELLS * BUILD_CELL / 2.0) / BUILD_CELL), floori((p.z + MAP_CELLS * BUILD_CELL / 2.0) / BUILD_CELL))


func _road_neighbors(cell: Vector2i, planned: Dictionary = {}, traffic_only: bool = false) -> Dictionary:
	var result := {}
	var primary = cell_to_primary.get(cell, planned.get(cell, null))
	if primary == null:
		return result
	var def: Dictionary = {}
	var rotation := build_rotation
	if buildings.has(primary):
		var b: Dictionary = buildings[primary]
		if traffic_only:
			if not _is_traffic_road_type(b["type"]):
				return result
		elif not _is_road_type(b["type"]):
			return result
		def = DEFS[b["type"]]
		rotation = int(b.get("rotation", 0))
	elif planned.has(primary):
		if not DEFS.has(mode):
			return result
		if traffic_only and not _is_traffic_road_type(mode):
			return result
		def = DEFS[mode]
	else:
		return result
	var footprint := _building_cells(primary, def, rotation)
	var directions := {"N": Vector2i(0, -1), "E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0)}
	for direction in directions:
		var offset: Vector2i = directions[direction]
		var connected := false
		for fc in footprint:
			var neighbor: Vector2i = fc + offset
			if footprint.has(neighbor):
				continue
			var neighbor_primary = cell_to_primary.get(neighbor, planned.get(neighbor, null))
			if neighbor_primary != null and neighbor_primary != primary:
				var neighbor_is_road := planned.has(neighbor_primary)
				if buildings.has(neighbor_primary):
					if traffic_only:
						neighbor_is_road = _is_traffic_road_type(buildings[neighbor_primary]["type"])
					else:
						neighbor_is_road = _is_road_type(buildings[neighbor_primary]["type"])
				elif traffic_only and not _is_traffic_road_type(mode):
					neighbor_is_road = false
				if neighbor_is_road:
					connected = true
					break
		if connected:
			result[direction] = true
	return result


func _road_shape_for_cell(cell: Vector2i, planned: Dictionary = {}) -> String:
	var neighbors := _road_neighbors(cell, planned)
	var count := neighbors.size()
	var horizontal: bool = neighbors.get("E", false) or neighbors.get("W", false)
	var vertical: bool = neighbors.get("N", false) or neighbors.get("S", false)
	if count >= 4:
		return "intersection"
	if count == 3:
		return "tee"
	if count == 2 and horizontal and vertical:
		return "curve"
	return "straight"


func _rotate_road_direction(direction: String, steps: int) -> String:
	var order := ["N", "W", "S", "E"]
	var index := order.find(direction)
	if index < 0:
		return direction
	return order[(index + steps) % 4]


func _route_ports(shape: String, rotation: int) -> Array:
	var normalized := ((rotation % 360) + 360) % 360
	if shape == "straight":
		if normalized % 180 == 0:
			return ["N", "S"]
		return ["E", "W"]
	var steps := int(normalized / 90.0) % 4
	var base: Array = []
	match shape:
		"straight":
			base = ["N", "S"]
		"curve":
			base = ["N", "W"]
		"tee":
			base = ["N", "E", "W"]
		"intersection":
			base = ["N", "E", "S", "W"]
		_:
			return []
	var result: Array = []
	for direction in base:
		result.append(_rotate_road_direction(direction, steps))
	return result


func _road_rotation_for_shape(cell: Vector2i, shape: String, current: int, planned: Dictionary = {}) -> int:
	if shape == "intersection":
		return current
	var neighbors := _road_neighbors(cell, planned)
	if shape == "curve" or shape == "tee":
		for candidate in [0, 90, 180, 270]:
			var ports := _route_ports(shape, candidate)
			var matches := ports.size() == neighbors.size()
			for direction in neighbors:
				if not ports.has(direction):
					matches = false
			if matches:
				return candidate
		return current
	var horizontal: bool = neighbors.get("E", false) or neighbors.get("W", false)
	var vertical: bool = neighbors.get("N", false) or neighbors.get("S", false)
	if horizontal and not vertical:
		if current % 180 == 90:
			return current
		return 90
	if vertical and not horizontal:
		if current % 180 == 0:
			return current
		return 0
	return current


func _refresh_road_network() -> void:
	var changed := false
	for cell in buildings.keys():
		if not _is_road_type(buildings[cell]["type"]):
			continue
		var b: Dictionary = buildings[cell]
		var shape := _road_shape_for_cell(cell)
		var rotation := int(b.get("rotation", 0))
		if bool(b.get("auto_rotation", true)):
			rotation = _road_rotation_for_shape(cell, shape, rotation)
			b["rotation"] = rotation
		# Ne recrer le node que si la forme ou la rotation a change
		if b.get("shape", "") == shape and int(b.get("_last_rotation", -1)) == rotation:
			continue
		b["shape"] = shape
		b["_last_rotation"] = rotation
		var old_node: Node3D = b["node"]
		var new_node := city_graphics.make_bridge(shape, buildings[cell]["type"]) if bool(b.get("bridge", false)) else city_graphics.make_route_shape(shape, buildings[cell]["type"])
		new_node.position = old_node.position
		new_node.rotation.y = deg_to_rad(rotation)
		new_node.scale = old_node.scale
		new_node.set_meta("road_shape", shape)
		new_node.set_meta("route_rotation", rotation)
		if old_node.get_parent() == self:
			remove_child(old_node)
		old_node.queue_free()
		add_child(new_node)
		b["node"] = new_node
		changed = true
	if changed:
		_mark_buildings_changed()


func _find_connected_roads(start_cell: Vector2i) -> Dictionary:
	var result := {}
	var to_visit: Array = [start_cell]
	while not to_visit.is_empty():
		var cell: Vector2i = to_visit.pop_back()
		if result.has(cell):
			continue
		if not cell_to_primary.has(cell):
			continue
		var primary: Vector2i = cell_to_primary[cell]
		if not buildings.has(primary) or not _is_road_type(buildings[primary]["type"]):
			continue
		if result.has(primary):
			continue
		result[primary] = true
		var def: Dictionary = DEFS[buildings[primary]["type"]]
		var footprint := _building_cells(primary, def, int(buildings[primary].get("rotation", 0)))
		for fc in footprint:
			for dir in ["N", "E", "S", "W"]:
				var offset := Vector2i.ZERO
				match dir:
					"N": offset = Vector2i(0, -1)
					"E": offset = Vector2i(1, 0)
					"S": offset = Vector2i(0, 1)
					"W": offset = Vector2i(-1, 0)
				var neighbor: Vector2i = fc + offset
				if footprint.has(neighbor):
					continue
				if cell_to_primary.has(neighbor):
					var n_primary: Vector2i = cell_to_primary[neighbor]
					if n_primary != primary and buildings.has(n_primary) and _is_road_type(buildings[n_primary]["type"]) and not result.has(n_primary):
						to_visit.append(n_primary)
	return result


func _pedestrian_target() -> int:
	if population <= 0:
		return 0
	return clampi(int(ceil(float(population) / PEDESTRIANS_PER_RESIDENT)), 1, MAX_PEDESTRIANS)


func _traffic_count(is_car: bool, include_buses: bool = true) -> int:
	var count := 0
	for agent in traffic_agents:
		if is_car and bool(agent.get("is_bus", false)) and not include_buses:
			continue
		if bool(agent.get("is_car", false)) == is_car:
			count += 1
	return count


func _road_connection_primaries(cell: Vector2i, traffic_only: bool = true) -> Array:
	var result: Array = []
	if not buildings.has(cell):
		return result
	var b: Dictionary = buildings[cell]
	if traffic_only and not _is_traffic_road_type(b["type"]):
		return result
	if not traffic_only and not _is_road_type(b["type"]):
		return result
	var def: Dictionary = DEFS[b["type"]]
	var footprint := _building_cells(cell, def, int(b.get("rotation", 0)))
	var directions := {"N": Vector2i(0, -1), "E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0)}
	for direction in directions:
		var offset: Vector2i = directions[direction]
		var found := {}
		for fc in footprint:
			var neighbor: Vector2i = fc + offset
			if footprint.has(neighbor):
				continue
			var primary = cell_to_primary.get(neighbor, null)
			if primary == null or primary == cell or not buildings.has(primary):
				continue
			var neighbor_building: Dictionary = buildings[primary]
			if traffic_only and not _is_traffic_road_type(neighbor_building["type"]):
				continue
			if not traffic_only and not _is_road_type(neighbor_building["type"]):
				continue
			found[primary] = true
		for primary in found:
			result.append({"direction": direction, "cell": primary})
	return result


func _opposite_road_direction(direction: String) -> String:
	match direction:
		"N":
			return "S"
		"S":
			return "N"
		"E":
			return "W"
		"W":
			return "E"
	return ""


func _connection_direction_between(from_cell: Vector2i, to_cell: Vector2i) -> String:
	for connection in _road_connection_primaries(from_cell, true):
		if connection["cell"] == to_cell:
			return str(connection["direction"])
	return _direction_between(from_cell, to_cell)


func _traffic_road_center(cell: Vector2i) -> Vector3:
	if not buildings.has(cell):
		return build_cell_center(cell)
	var b: Dictionary = buildings[cell]
	var center := _building_center(cell, DEFS[b["type"]], int(b.get("rotation", 0)))
	var height := 1.0
	if island != null:
		height = island.terrain_height_at(center.x, center.z)
	if bool(b.get("bridge", false)):
		height = maxf(height, 1.0)
	return Vector3(center.x, height + 0.08, center.z)


func _traffic_segment_length(from_cell: Vector2i, to_cell: Vector2i) -> float:
	var delta := _traffic_road_center(to_cell) - _traffic_road_center(from_cell)
	delta.y = 0.0
	return maxf(0.1, delta.length())


func _traffic_segment_position(from_cell: Vector2i, to_cell: Vector2i, t: float) -> Vector3:
	var p0 := _traffic_road_center(from_cell)
	var p1 := _traffic_road_center(to_cell)
	var direction := p1 - p0
	direction.y = 0.0
	if direction.length() > 0.001:
		direction = direction.normalized()
		var right := Vector3(-direction.z, 0, direction.x).normalized()
		return p0.lerp(p1, clampf(t, 0.0, 1.0)) + right * 1.0
	return p0.lerp(p1, clampf(t, 0.0, 1.0))


func _traffic_position(from_cell: Vector2i, to_cell: Vector2i, t: float) -> Vector3:
	return _traffic_segment_position(from_cell, to_cell, t)


func _agent_traffic_position(agent: Dictionary) -> Vector3:
	var progress := clampf(float(agent["progress"]), 0.0, 1.0)
	var current: Vector3
	if agent.has("previous_from") and _road_shape_for_cell(agent["from"]) == "curve":
		var start := _traffic_road_center(agent["from"])
		var end := _traffic_road_center(agent["to"])
		var incoming := start - _traffic_road_center(agent["previous_from"])
		incoming.y = 0.0
		if incoming.length() > 0.001:
			incoming = incoming.normalized()
			var control := start + incoming * start.distance_to(end) * 0.45
			var inverse := 1.0 - progress
			var point := start * inverse * inverse + control * (2.0 * inverse * progress) + end * progress * progress
			var tangent := (control - start) * (2.0 * inverse) + (end - control) * (2.0 * progress)
			tangent.y = 0.0
			if tangent.length() > 0.001:
				tangent = tangent.normalized()
				var right := Vector3(-tangent.z, 0, tangent.x).normalized()
				point += right * 1.0
			current = point
		else:
			current = _traffic_segment_position(agent["from"], agent["to"], progress)
	else:
		current = _traffic_segment_position(agent["from"], agent["to"], progress)
	if agent.has("previous_from") and progress < 0.18:
		var previous := _traffic_segment_position(agent["previous_from"], agent["previous_to"], 1.0)
		var blend := clampf(progress / 0.18, 0.0, 1.0)
		blend = blend * blend * (3.0 - 2.0 * blend)
		return previous.lerp(current, blend)
	return current


func _spawn_traffic_agent() -> void:
	if _traffic_count(false) < _pedestrian_target():
		_spawn_pedestrian()
	elif _traffic_count(true, false) < MAX_CARS:
		_spawn_car()


func _spawn_car() -> void:
	var candidates: Array = []
	for cell in buildings:
		if _is_traffic_road_type(buildings[cell]["type"]) and not _road_connection_primaries(cell, true).is_empty():
			candidates.append(cell)
	if candidates.is_empty():
		return
	var start_cell: Vector2i = candidates[rng.randi_range(0, candidates.size() - 1)]
	var connections := _road_connection_primaries(start_cell, true)
	var connection: Dictionary = connections[rng.randi_range(0, connections.size() - 1)]
	var cruise := rng.randf_range(1.8, 3.2)
	var variant := rng.randi_range(0, 3)
	var agent := {
		"from": start_cell,
		"to": connection["cell"],
		"progress": 0.0,
		"speed": cruise * 0.45,
		"cruise_speed": cruise,
		"is_car": true,
		"free_roam": false,
		"node": null,
		"variant": variant,
		"stop_timer": 0.0,
		"anim_time": 0.0,
		"remove": false
	}
	var node := _make_traffic_node(true, variant)
	agent["node"] = node
	node.position = _agent_traffic_position(agent)
	add_child(node)
	traffic_agents.append(agent)


func _pedestrian_cell_blocked(cell: Vector2i, allow_crossing: bool = false) -> bool:
	if not cell_to_primary.has(cell):
		return false
	var primary = cell_to_primary[cell]
	if primary == null or not buildings.has(primary):
		return false
	var b: Dictionary = buildings[primary]
	if _is_traffic_road_type(b["type"]):
		if allow_crossing:
			var shape := _road_shape_for_cell(primary)
			return shape != "tee" and shape != "intersection"
		return true
	if _is_road_type(b["type"]):
		return false
	return true


func _pedestrian_position_blocked(pos: Vector3, allow_crossing: bool = false) -> bool:
	if island == null:
		return false
	var half := MAP_CELLS * BUILD_CELL / 2.0 - 2.0
	if absf(pos.x) > half or absf(pos.z) > half or island.terrain_height_at(pos.x, pos.z) < 1.0:
		return true
	return _pedestrian_cell_blocked(world_to_build_cell(pos), allow_crossing)


func _spawn_pedestrian() -> void:
	if island == null or population <= 0 or _traffic_count(false) >= _pedestrian_target():
		return
	var half := MAP_CELLS * BUILD_CELL / 2.0 - 10.0
	for attempt in range(20):
		var x := rng.randf_range(-half, half)
		var z := rng.randf_range(-half, half)
		var h: float = island.terrain_height_at(x, z)
		var pos := Vector3(x, h + 0.05, z)
		if h < 1.0 or _pedestrian_position_blocked(pos):
			continue
		var angle := rng.randf_range(0.0, TAU)
		var cruise := rng.randf_range(0.45, 0.85)
		var variant := rng.randi_range(0, 5)
		var agent := {
			"pos": pos,
			"dir": Vector3(cos(angle), 0, sin(angle)),
			"speed": cruise,
			"cruise_speed": cruise,
			"is_car": false,
			"free_roam": true,
			"node": null,
			"variant": variant,
			"state": "walk",
			"wait_timer": 0.0,
			"fall_timer": 0.0,
			"safe_timer": 0.0,
			"anim_time": 0.0,
			"remove": false,
			"destination": pos,
			"has_destination": false
		}
		_choose_pedestrian_destination(agent)
		var node := _make_traffic_node(false, variant)
		agent["node"] = node
		node.position = pos
		add_child(node)
		traffic_agents.append(agent)
		return


func _traffic_material(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if not traffic_material_cache.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.72
		traffic_material_cache[key] = mat
	return traffic_material_cache[key]


func _traffic_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var key := str(size)
	if not traffic_mesh_cache.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		traffic_mesh_cache[key] = mesh
	var body := MeshInstance3D.new()
	body.mesh = traffic_mesh_cache[key]
	body.position = pos
	body.material_override = _traffic_material(color)
	parent.add_child(body)
	return body


func _traffic_cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var wheel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	wheel.mesh = mesh
	wheel.position = pos
	wheel.rotation_degrees = Vector3(0, 0, 90)
	wheel.material_override = _traffic_material(color)
	parent.add_child(wheel)
	return wheel


func _make_traffic_node(is_car: bool, variant: int = -1) -> Node3D:
	var root := Node3D.new()
	if variant < 0:
		variant = rng.randi_range(0, 3 if is_car else 5)
	root.set_meta("traffic_kind", "car" if is_car else "pedestrian")
	root.set_meta("variant", variant)
	if is_car:
		var colors := [Color(0.75, 0.16, 0.12), Color(0.16, 0.35, 0.72), Color(0.90, 0.72, 0.16), Color(0.20, 0.55, 0.35)]
		var body_color: Color = colors[variant % colors.size()]
		var length := 1.20 + 0.10 * float(variant % 2)
		_traffic_box(root, Vector3(0.72, 0.32, length), Vector3(0, 0.30, 0), body_color)
		_traffic_box(root, Vector3(0.58, 0.28, 0.62), Vector3(0, 0.58, -0.10), body_color.darkened(0.12))
		_traffic_box(root, Vector3(0.48, 0.18, 0.03), Vector3(0, 0.60, 0.22), Color(0.25, 0.45, 0.62))
		var wheels: Array = []
		for x in [-0.40, 0.40]:
			for z in [-0.40, 0.40]:
				wheels.append(_traffic_cylinder(root, 0.13, 0.10, Vector3(x, 0.18, z), Color(0.08, 0.08, 0.09)))
		root.set_meta("wheels", wheels)
		_traffic_box(root, Vector3(0.14, 0.10, 0.04), Vector3(-0.23, 0.34, length * 0.5 + 0.02), Color(1.0, 0.92, 0.58))
		_traffic_box(root, Vector3(0.14, 0.10, 0.04), Vector3(0.23, 0.34, length * 0.5 + 0.02), Color(1.0, 0.92, 0.58))
	else:
		var clothes := [Color(0.20, 0.40, 0.65), Color(0.75, 0.25, 0.20), Color(0.20, 0.55, 0.35), Color(0.65, 0.45, 0.20), Color(0.45, 0.25, 0.60), Color(0.15, 0.50, 0.55)]
		var skin := Color(0.95, 0.75, 0.55)
		var hair_colors := [Color(0.12, 0.08, 0.05), Color(0.35, 0.20, 0.08), Color(0.75, 0.60, 0.30), Color(0.08, 0.08, 0.08)]
		var cloth: Color = clothes[variant % clothes.size()]
		var morphology := 0.90 + 0.06 * float(variant % 3)
		var left_leg := _traffic_box(root, Vector3(0.10, 0.28, 0.12), Vector3(-0.09, 0.14, 0), Color(0.16, 0.18, 0.24))
		var right_leg := _traffic_box(root, Vector3(0.10, 0.28, 0.12), Vector3(0.09, 0.14, 0), Color(0.16, 0.18, 0.24))
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.16 * morphology
		capsule.height = 0.46 * morphology
		body.mesh = capsule
		body.position = Vector3(0, 0.48, 0)
		body.material_override = _traffic_material(cloth)
		root.add_child(body)
		var left_arm := _traffic_box(root, Vector3(0.08, 0.30, 0.10), Vector3(-0.22 * morphology, 0.48, 0), cloth.darkened(0.10))
		var right_arm := _traffic_box(root, Vector3(0.08, 0.30, 0.10), Vector3(0.22 * morphology, 0.48, 0), cloth.darkened(0.10))
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.12
		head_mesh.height = 0.24
		head.mesh = head_mesh
		head.position = Vector3(0, 0.82, 0)
		head.material_override = _traffic_material(skin)
		root.add_child(head)
		_traffic_box(root, Vector3(0.22, 0.07, 0.20), Vector3(0, 0.93, -0.01), hair_colors[variant % hair_colors.size()])
		if variant % 2 == 0:
			_traffic_box(root, Vector3(0.25, 0.05, 0.25), Vector3(0, 0.98, 0), cloth.lightened(0.15))
		root.set_meta("left_leg", left_leg)
		root.set_meta("right_leg", right_leg)
		root.set_meta("left_arm", left_arm)
		root.set_meta("right_arm", right_arm)
	return root


func _remove_traffic_agent_at(index: int) -> void:
	if index < 0 or index >= traffic_agents.size():
		return
	var agent: Dictionary = traffic_agents[index]
	if agent.get("node", null) != null and is_instance_valid(agent["node"]):
		agent["node"].queue_free()
	traffic_agents.remove_at(index)


func _reconcile_pedestrians() -> void:
	var excess := _traffic_count(false) - _pedestrian_target()
	for i in range(traffic_agents.size() - 1, -1, -1):
		if excess <= 0:
			break
		var agent: Dictionary = traffic_agents[i]
		if not agent.get("free_roam", false):
			continue
		_remove_traffic_agent_at(i)
		excess -= 1


func _reconcile_traffic_with_roads() -> void:
	for i in range(traffic_agents.size() - 1, -1, -1):
		var agent: Dictionary = traffic_agents[i]
		if not bool(agent.get("is_car", false)):
			continue
		var valid := buildings.has(agent["from"]) and buildings.has(agent["to"])
		if valid:
			valid = _is_traffic_road_type(buildings[agent["from"]]["type"]) and _is_traffic_road_type(buildings[agent["to"]]["type"])
		if not valid:
			_remove_traffic_agent_at(i)


func _clear_traffic_agents() -> void:
	for agent in traffic_agents:
		if agent.get("node", null) != null and is_instance_valid(agent["node"]):
			agent["node"].queue_free()
	traffic_agents.clear()
	traffic_timer = 0.0


func _traffic_cell_from_json(value: Variant) -> Variant:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return null


func _traffic_vector_from_json(value: Variant) -> Variant:
	if value is Array and value.size() >= 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return null


func _traffic_to_dict() -> Array:
	var result: Array = []
	for agent in traffic_agents:
		if bool(agent.get("is_bus", false)):
			continue
		var item := {
			"is_car": bool(agent.get("is_car", false)),
			"variant": int(agent.get("variant", 0)),
			"progress": float(agent.get("progress", 0.0)),
			"speed": float(agent.get("speed", 0.0)),
			"cruise_speed": float(agent.get("cruise_speed", 0.0)),
			"state": str(agent.get("state", "walk")),
			"stop_timer": float(agent.get("stop_timer", 0.0)),
			"fall_timer": float(agent.get("fall_timer", 0.0)),
			"safe_timer": float(agent.get("safe_timer", 0.0)),
			"wait_timer": float(agent.get("wait_timer", 0.0)),
			"anim_time": float(agent.get("anim_time", 0.0))
		}
		if bool(agent.get("is_car", false)):
			item["from"] = [int(agent["from"].x), int(agent["from"].y)]
			item["to"] = [int(agent["to"].x), int(agent["to"].y)]
			if agent.has("previous_from"):
				item["previous_from"] = [int(agent["previous_from"].x), int(agent["previous_from"].y)]
				item["previous_to"] = [int(agent["previous_to"].x), int(agent["previous_to"].y)]
		else:
			item["pos"] = [float(agent["pos"].x), float(agent["pos"].y), float(agent["pos"].z)]
			item["dir"] = [float(agent["dir"].x), float(agent["dir"].y), float(agent["dir"].z)]
			var destination = agent.get("destination", agent["pos"])
			if destination == null:
				destination = agent["pos"]
			item["destination"] = [float(destination.x), float(destination.y), float(destination.z)]
			item["has_destination"] = bool(agent.get("has_destination", false))
			item["transport_stop_id"] = str(agent.get("transport_stop_id", ""))
			item["transport_destination_stop"] = str(agent.get("transport_destination_stop", ""))
		result.append(item)
	return result


func _traffic_from_dict(data: Variant) -> void:
	_clear_traffic_agents()
	if not data is Array:
		return
	for item in data:
		if not item is Dictionary:
			continue
		if bool(item.get("is_bus", false)):
			continue
		var is_car := bool(item.get("is_car", false))
		var agent := {
			"is_car": is_car,
			"free_roam": not is_car,
			"variant": int(item.get("variant", 0)),
			"progress": float(item.get("progress", 0.0)),
			"speed": float(item.get("speed", 1.0)),
			"cruise_speed": float(item.get("cruise_speed", 1.0)),
			"state": str(item.get("state", "walk")),
			"transport_stop_id": str(item.get("transport_stop_id", "")),
			"transport_destination_stop": str(item.get("transport_destination_stop", "")),
			"stop_timer": float(item.get("stop_timer", 0.0)),
			"fall_timer": float(item.get("fall_timer", 0.0)),
			"safe_timer": float(item.get("safe_timer", 0.0)),
			"wait_timer": float(item.get("wait_timer", 0.0)),
			"anim_time": float(item.get("anim_time", 0.0)),
			"remove": false,
			"node": null
		}
		if is_car:
			var from_cell = _traffic_cell_from_json(item.get("from", null))
			var to_cell = _traffic_cell_from_json(item.get("to", null))
			if from_cell == null or to_cell == null or not buildings.has(from_cell) or not buildings.has(to_cell):
				continue
			if not _is_traffic_road_type(buildings[from_cell]["type"]) or not _is_traffic_road_type(buildings[to_cell]["type"]):
				continue
			agent["from"] = from_cell
			agent["to"] = to_cell
			var previous_from = _traffic_cell_from_json(item.get("previous_from", null))
			var previous_to = _traffic_cell_from_json(item.get("previous_to", null))
			if previous_from != null and previous_to != null:
				agent["previous_from"] = previous_from
				agent["previous_to"] = previous_to
		else:
			var pos = _traffic_vector_from_json(item.get("pos", null))
			var direction = _traffic_vector_from_json(item.get("dir", null))
			if pos == null or direction == null:
				continue
			var road_position := false
			var pos_cell := world_to_build_cell(pos)
			var pos_primary = cell_to_primary.get(pos_cell, null)
			if pos_primary != null and buildings.has(pos_primary):
				road_position = _is_road_type(buildings[pos_primary]["type"])
			if island != null and island.terrain_height_at(pos.x, pos.z) < 1.0 and not road_position:
				continue
			agent["pos"] = pos
			agent["dir"] = direction.normalized()
			var destination = _traffic_vector_from_json(item.get("destination", null))
			if destination != null:
				agent["destination"] = destination
			agent["has_destination"] = bool(item.get("has_destination", false)) and destination != null
		var variant := int(agent["variant"])
		variant = clampi(variant, 0, 3 if is_car else 5)
		agent["variant"] = variant
		var node := _make_traffic_node(is_car, variant)
		agent["node"] = node
		if str(agent.get("state", "")) == "on_bus":
			node.visible = false
		add_child(node)
		if is_car:
			node.position = _agent_traffic_position(agent)
		else:
			node.position = agent["pos"]
		traffic_agents.append(agent)


func _choose_pedestrian_destination(agent: Dictionary) -> void:
	var candidates: Array = []
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if _is_road_type(b["type"]):
			continue
		var category := str(DEFS[b["type"]].get("cat", ""))
		if category in ["habitation", "proximite", "commercial", "services_publics", "service", "gouvernement"]:
			candidates.append(cell)
	for attempt in range(10):
		if candidates.is_empty():
			break
		var cell: Vector2i = candidates[rng.randi_range(0, candidates.size() - 1)]
		var b: Dictionary = buildings[cell]
		var def: Dictionary = DEFS[b["type"]]
		var center := _building_center(cell, def, int(b.get("rotation", 0)))
		var angle := rng.randf_range(0.0, TAU)
		var radius := _building_radius(def) + 0.6
		var target := center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		target.y = island.terrain_height_at(target.x, target.z) + 0.05 if island != null else 0.05
		if not _pedestrian_position_blocked(target):
			agent["destination"] = target
			agent["has_destination"] = true
			return
	var half := MAP_CELLS * BUILD_CELL / 2.0 - 10.0
	for attempt in range(10):
		var target := Vector3(rng.randf_range(-half, half), 0, rng.randf_range(-half, half))
		if island != null:
			target.y = island.terrain_height_at(target.x, target.z) + 0.05
		if not _pedestrian_position_blocked(target):
			agent["destination"] = target
			agent["has_destination"] = true
			return
	agent["has_destination"] = false


func _choose_pedestrian_direction(agent: Dictionary) -> void:
	var pos: Vector3 = agent["pos"]
	var cell := world_to_build_cell(pos)
	if cell_to_primary.has(cell):
		var primary = cell_to_primary[cell]
		if primary != null and buildings.has(primary) and _is_traffic_road_type(buildings[primary]["type"]):
			var away := pos - _traffic_road_center(primary)
			away.y = 0.0
			if away.length() > 0.05:
				agent["dir"] = away.normalized()
				return
	var angle := rng.randf_range(0.0, TAU)
	agent["dir"] = Vector3(cos(angle), 0, sin(angle))


func _update_pedestrian(agent: Dictionary, delta: float) -> void:
	if island == null:
		return
	if str(agent.get("state", "walk")) == "fallen":
		agent["fall_timer"] = maxf(0.0, float(agent["fall_timer"]) - delta)
		if float(agent["fall_timer"]) <= 0.0:
			agent["state"] = "walk"
			agent["safe_timer"] = 2.0
		return
	var transport_stop_id := str(agent.get("transport_stop_id", ""))
	if str(agent.get("state", "walk")) == "on_bus":
		return
	if str(agent.get("state", "walk")) == "bus_wait":
		agent["wait_timer"] = maxf(0.0, float(agent.get("wait_timer", 0.0)) - delta)
		return
	if not transport_stop_id.is_empty():
		if not transport_system.stops.has(transport_stop_id):
			agent["transport_stop_id"] = ""
			agent["has_destination"] = false
		else:
			var stop_target := _transport_stop_position(transport_stop_id)
			if agent["pos"].distance_to(stop_target) < 0.65:
				agent["state"] = "bus_wait"
				agent["wait_timer"] = 999.0
				agent["has_destination"] = false
				agent["dir"] = Vector3.ZERO
				return
			agent["destination"] = stop_target
			agent["has_destination"] = true
	agent["safe_timer"] = maxf(0.0, float(agent.get("safe_timer", 0.0)) - delta)
	if str(agent.get("state", "walk")) == "wait" and transport_stop_id.is_empty():
		agent["wait_timer"] = maxf(0.0, float(agent["wait_timer"]) - delta)
		if float(agent["wait_timer"]) <= 0.0:
			agent["state"] = "walk"
			_choose_pedestrian_direction(agent)
		return
	if not bool(agent.get("has_destination", false)):
		_choose_pedestrian_destination(agent)
	if bool(agent.get("has_destination", false)):
		var to_destination: Vector3 = agent["destination"] - agent["pos"]
		to_destination.y = 0.0
		if to_destination.length() < 0.45:
			agent["has_destination"] = false
			agent["state"] = "wait"
			agent["wait_timer"] = rng.randf_range(0.4, 1.2)
			return
		agent["dir"] = to_destination.normalized()
	var direction: Vector3 = agent["dir"]
	var next_pos: Vector3 = agent["pos"] + direction * float(agent["speed"]) * delta
	var cell := world_to_build_cell(next_pos)
	var allow_crossing := false
	if cell_to_primary.has(cell):
		var primary = cell_to_primary[cell]
		if primary != null and buildings.has(primary) and _is_traffic_road_type(buildings[primary]["type"]):
			var shape := _road_shape_for_cell(primary)
			allow_crossing = shape == "tee" or shape == "intersection"
	if _pedestrian_position_blocked(next_pos, allow_crossing):
		agent["has_destination"] = false
		_choose_pedestrian_direction(agent)
		agent["state"] = "wait"
		agent["wait_timer"] = 0.4
		return
	var height: float = island.terrain_height_at(next_pos.x, next_pos.z)
	agent["pos"] = Vector3(next_pos.x, height + 0.05, next_pos.z)
	agent["anim_time"] = float(agent.get("anim_time", 0.0)) + delta * float(agent["speed"]) * 7.0
	if transport_stop_id.is_empty() and rng.randf() < delta * 0.035:
		agent["state"] = "wait"
		agent["wait_timer"] = rng.randf_range(0.5, 1.5)


func _traffic_hazard_near(agent: Dictionary) -> bool:
	var car_pos := _agent_traffic_position(agent)
	for other in traffic_agents:
		if bool(other.get("is_car", false)) or str(other.get("state", "walk")) != "fallen":
			continue
		if car_pos.distance_to(other["pos"]) < 1.20:
			return true
	return false


func _car_blocked_ahead(agent: Dictionary) -> bool:
	for other in traffic_agents:
		if other == agent or not bool(other.get("is_car", false)):
			continue
		if other["from"] != agent["from"] or other["to"] != agent["to"]:
			continue
		var gap := float(other["progress"]) - float(agent["progress"])
		if gap > 0.0 and gap < 0.24:
			return true
	return false


func _check_car_collisions(agent: Dictionary) -> void:
	var car_pos := _agent_traffic_position(agent)
	for pedestrian in traffic_agents:
		if bool(pedestrian.get("is_car", false)) or str(pedestrian.get("state", "walk")) != "walk":
			continue
		if float(pedestrian.get("safe_timer", 0.0)) > 0.0:
			continue
		if car_pos.distance_to(pedestrian["pos"]) < 0.75:
			pedestrian["state"] = "fallen"
			pedestrian["fall_timer"] = 3.0
			pedestrian["safe_timer"] = 0.0
			agent["stop_timer"] = 1.5
			agent["speed"] = 0.0
			return


func _update_car(agent: Dictionary, delta: float) -> void:
	if not buildings.has(agent["from"]) or not buildings.has(agent["to"]):
		agent["remove"] = true
		return
	if not _is_traffic_road_type(buildings[agent["from"]]["type"]) or not _is_traffic_road_type(buildings[agent["to"]]["type"]):
		agent["remove"] = true
		return
	var target := float(agent["cruise_speed"])
	if float(agent.get("stop_timer", 0.0)) > 0.0:
		agent["stop_timer"] = maxf(0.0, float(agent["stop_timer"]) - delta)
		target = 0.0
	if _traffic_hazard_near(agent) or _car_blocked_ahead(agent):
		target = 0.0
	if _road_shape_for_cell(agent["from"]) == "curve":
		target *= 0.65
	agent["speed"] = move_toward(float(agent["speed"]), target, delta * 2.5)
	if float(agent["speed"]) <= 0.02:
		return
	agent["progress"] = float(agent["progress"]) + delta * float(agent["speed"]) / _traffic_segment_length(agent["from"], agent["to"])
	agent["anim_time"] = float(agent.get("anim_time", 0.0)) + delta * float(agent["speed"])
	if float(agent["progress"]) < 1.0:
		return
	var current: Vector2i = agent["to"]
	var incoming := _connection_direction_between(agent["from"], current)
	var blocked_direction := _opposite_road_direction(incoming)
	var candidates: Array = []
	for connection in _road_connection_primaries(current, true):
		if str(connection["direction"]) != blocked_direction:
			candidates.append(connection)
	if candidates.is_empty():
		agent["remove"] = true
		return
	var next: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	agent["previous_from"] = agent["from"]
	agent["previous_to"] = agent["to"]
	agent["from"] = current
	agent["to"] = next["cell"]
	agent["progress"] = 0.0
	agent["speed"] = minf(float(agent["speed"]), float(agent["cruise_speed"]) * 0.60)


func _animate_traffic_node(agent: Dictionary, delta: float) -> void:
	var node: Node3D = agent.get("node", null)
	if node == null or not is_instance_valid(node):
		return
	if bool(agent.get("is_car", false)):
		var wheels: Array = node.get_meta("wheels", [])
		for wheel in wheels:
			if is_instance_valid(wheel):
				wheel.rotation.x += delta * float(agent["speed"]) * 4.0
		return
	if str(agent.get("state", "walk")) == "fallen":
		node.rotation.x = deg_to_rad(82.0)
		node.rotation.z = deg_to_rad(12.0)
		return
	node.rotation.x = 0.0
	node.rotation.z = 0.0
	var moving := str(agent.get("state", "walk")) == "walk" and float(agent["speed"]) > 0.05
	var swing := sin(float(agent.get("anim_time", 0.0))) * 0.42 if moving else 0.0
	for part_name in ["left_leg", "right_leg", "left_arm", "right_arm"]:
		if not node.has_meta(part_name):
			continue
		var part: Node3D = node.get_meta(part_name)
		if not is_instance_valid(part):
			continue
		var direction := 1.0 if part_name in ["left_leg", "right_arm"] else -1.0
		part.rotation.x = swing * direction


func _transport_activity_count() -> int:
	var count := 0
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current):
			continue
		var category := str(DEFS[b["type"]].get("cat", ""))
		if category in ["proximite", "commercial", "entreprise", "usine", "services_publics", "gouvernement"]:
			count += 1
	return count


func _transport_road_graph() -> Dictionary:
	var graph := {"adjacency": {}, "centers": {}, "stop_roads": {}}
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not _is_traffic_road_type(str(b["type"])):
			continue
		graph["centers"][cell] = _traffic_road_center(cell)
		var neighbors: Array = []
		for connection in _road_connection_primaries(cell, true):
			if not neighbors.has(connection["cell"]):
				neighbors.append(connection["cell"])
		graph["adjacency"][cell] = neighbors
	for stop_id in transport_system.stops:
		var stop: Dictionary = transport_system.stops[stop_id]
		var cell: Vector2i = stop["cell"]
		if not buildings.has(cell):
			continue
		var b: Dictionary = buildings[cell]
		var connection := _transport_stop_road_connection(cell, DEFS[b["type"]], int(b.get("rotation", 0)))
		if not connection.is_empty():
			graph["stop_roads"][stop_id] = connection["cell"]
	return graph


func _transport_electricity_use() -> float:
	var total := 0.0
	for bus in transport_system.buses.values():
		if str(bus.get("model", "")) == "electric" and str(bus.get("status", "")) == "circulation":
			total += TransportContent.ELECTRIC_BUS_DAILY_KWH
	return total


func _transport_sync(force_routes: bool = false) -> void:
	transport_system.sync_buildings(buildings, DEFS)
	var graph := _transport_road_graph()
	if force_routes or transport_routes_dirty:
		var alerts: Array = transport_system.build_routes(graph["adjacency"], graph["stop_roads"], graph["centers"])
		transport_routes_dirty = false
		for line_id in alerts:
			if transport_system.lines.has(line_id):
				_push_notification("Ligne %s suspendue : itinéraire routier impossible." % transport_system.lines[line_id]["name"], 5.0)
	utility_services.transport_daily_cost = float(transport_system.finance()["total_cost"])
	utility_services.transport_electricity_use = _transport_electricity_use()
	_transport_sync_fleet()
	if transport_panel != null and transport_panel.visible:
		_refresh_transport_panel()
	if build_info_panel != null and build_info_panel.visible and build_info_placed_mode:
		_refresh_placed_info()


func _transport_bus_agent(bus_id: String) -> Dictionary:
	for agent in traffic_agents:
		if bool(agent.get("is_bus", false)) and str(agent.get("bus_id", "")) == bus_id:
			return agent
	return {}


func _transport_remove_bus_agent(bus_id: String) -> void:
	for index in range(traffic_agents.size() - 1, -1, -1):
		var agent: Dictionary = traffic_agents[index]
		if bool(agent.get("is_bus", false)) and str(agent.get("bus_id", "")) == bus_id:
			_remove_traffic_agent_at(index)


func _transport_clear_parked_nodes() -> void:
	for node in transport_parked_nodes.values():
		if node != null and is_instance_valid(node):
			node.queue_free()
	transport_parked_nodes.clear()


func _transport_update_parked_bus(bus: Dictionary, active: bool) -> void:
	var bus_id := str(bus["id"])
	var parked = transport_parked_nodes.get(bus_id, null)
	if active:
		if parked != null and is_instance_valid(parked):
			parked.queue_free()
		transport_parked_nodes.erase(bus_id)
		return
	if parked != null and is_instance_valid(parked):
		return
	var depot_id := str(bus.get("depot_id", ""))
	if not transport_system.depots.has(depot_id) and not transport_system.depots.is_empty():
		depot_id = str(transport_system.depots.keys()[0])
	if not transport_system.depots.has(depot_id):
		return
	var depot: Dictionary = transport_system.depots[depot_id]
	var depot_cell: Vector2i = depot["cell"]
	if not buildings.has(depot_cell):
		return
	var depot_building: Dictionary = buildings[depot_cell]
	var depot_node: Node3D = depot_building.get("node", null)
	if depot_node == null or not is_instance_valid(depot_node):
		return
	var index: int = transport_system.buses.keys().find(bus_id)
	var offset := Vector3(-4.0 + float(index % 3) * 4.0, 0.25, 7.0 + float(index / 3) * 2.0)
	var node := TransportGraphics.make_bus_model(str(bus["model"]))
	node.set_meta("bus_id", bus_id)
	node.position = depot_node.global_transform * offset
	node.rotation.y = depot_node.rotation.y
	add_child(node)
	transport_parked_nodes[bus_id] = node


func _transport_sync_fleet() -> void:
	for bus_id in transport_system.buses:
		var bus: Dictionary = transport_system.buses[bus_id]
		var line_id := str(bus.get("line_id", ""))
		var line: Dictionary = transport_system.lines.get(line_id, {})
		var agent := _transport_bus_agent(bus_id)
		var active: bool = not line.is_empty() and bool(line.get("active", false)) and bool(line.get("route_valid", false)) and line.get("route", []).size() >= 2 and str(bus.get("status", "")) != "maintenance"
		if active:
			if agent.is_empty():
				_spawn_bus_agent(bus, line)
			elif agent.get("route", []) != line["route"]:
				agent["route"] = line["route"].duplicate()
				agent["route_stop_indices"] = line["route_stop_indices"].duplicate(true)
				agent["route_index"] = 0
				agent["from"] = line["route"][0]
				agent["to"] = line["route"][1]
				agent["progress"] = 0.0
			bus["status"] = "circulation"
		else:
			if not agent.is_empty():
				_transport_remove_bus_agent(bus_id)
			if str(bus.get("status", "")) != "maintenance":
				bus["status"] = "depot"
		_transport_update_parked_bus(bus, active)


func _spawn_bus_agent(bus: Dictionary, line: Dictionary) -> void:
	var route: Array = line["route"]
	if route.size() < 2:
		return
	var model: Dictionary = TransportContent.bus_model(str(bus["model"]))
	var start_index := int(bus.get("rotations", 0)) % route.size()
	var agent := {
		"from": route[start_index], "to": route[(start_index + 1) % route.size()],
		"progress": 0.0, "speed": float(model["speed"]) * 0.45,
		"cruise_speed": float(model["speed"]), "is_car": true, "is_bus": true,
		"free_roam": false, "node": null, "variant": 0, "stop_timer": 0.0,
		"anim_time": 0.0, "remove": false, "bus_id": str(bus["id"]),
		"line_id": str(line["id"]), "route": route.duplicate(),
		"route_stop_indices": line["route_stop_indices"].duplicate(true),
		"route_index": start_index, "state": "driving"
	}
	var node := TransportGraphics.make_bus_model(str(bus["model"]))
	agent["node"] = node
	node.set_meta("bus_id", str(bus["id"]))
	node.position = _agent_traffic_position(agent)
	add_child(node)
	traffic_agents.append(agent)


func _transport_stop_position(stop_id: String) -> Vector3:
	if not transport_system.stops.has(stop_id):
		return Vector3.ZERO
	var stop: Dictionary = transport_system.stops[stop_id]
	var cell: Vector2i = stop["cell"]
	if not buildings.has(cell):
		return Vector3.ZERO
	var b: Dictionary = buildings[cell]
	var def: Dictionary = DEFS[b["type"]]
	var center := _building_center(cell, def, int(b.get("rotation", 0)))
	var rotation := int(b.get("rotation", 0))
	var radius := _building_radius(def) + 0.8
	var target: Vector3 = center
	for direction in [
		Vector3(sin(deg_to_rad(rotation)), 0, cos(deg_to_rad(rotation))),
		Vector3(sin(deg_to_rad(rotation + 90)), 0, cos(deg_to_rad(rotation + 90))),
		Vector3(sin(deg_to_rad(rotation + 180)), 0, cos(deg_to_rad(rotation + 180))),
		Vector3(sin(deg_to_rad(rotation + 270)), 0, cos(deg_to_rad(rotation + 270)))
	]:
		target = center + direction.normalized() * radius
		if island != null:
			target.y = island.terrain_height_at(target.x, target.z) + 0.05
		if not _pedestrian_position_blocked(target):
			return target
	target.y = center.y + 0.05
	return target


func _transport_sync_passenger_visuals() -> void:
	var active_stops := transport_system.active_stop_ids()
	for agent in traffic_agents:
		if bool(agent.get("is_bus", false)) or not bool(agent.get("free_roam", false)):
			continue
		var state := str(agent.get("state", "walk"))
		var stop_id := str(agent.get("transport_stop_id", ""))
		if state == "on_bus":
			continue
		if not stop_id.is_empty() and (not active_stops.has(stop_id) or int(transport_system.stops[stop_id].get("waiting", 0)) <= 0):
			agent["transport_stop_id"] = ""
			agent["has_destination"] = false
			if state == "bus_wait":
				agent["state"] = "walk"
				_choose_pedestrian_direction(agent)
	for stop_id in transport_system.stops:
		if not active_stops.has(stop_id):
			continue
		var desired := mini(2, int(transport_system.stops[stop_id].get("waiting", 0)))
		var assigned := 0
		for agent in traffic_agents:
			if bool(agent.get("is_bus", false)):
				continue
			if str(agent.get("transport_stop_id", "")) == stop_id and str(agent.get("state", "")) in ["walk", "bus_wait"]:
				assigned += 1
		if assigned >= desired:
			continue
		for agent in traffic_agents:
			if assigned >= desired:
				break
			if bool(agent.get("is_bus", false)) or not bool(agent.get("free_roam", false)):
				continue
			if str(agent.get("state", "walk")) != "walk" or not str(agent.get("transport_stop_id", "")).is_empty():
				continue
			if agent.get("node", null) == null or not is_instance_valid(agent["node"]) or not agent["node"].visible:
				continue
			agent["transport_stop_id"] = stop_id
			agent["destination"] = _transport_stop_position(stop_id)
			agent["has_destination"] = true
			agent["state"] = "walk"
			assigned += 1


func _transport_visual_board_alight(stop_id: String, exchange: Dictionary) -> void:
	var destinations: Array = exchange.get("destinations", [])
	var remaining_boarding := mini(int(exchange.get("boarded", 0)), destinations.size())
	var destination_index := 0
	for agent in traffic_agents:
		if remaining_boarding <= 0:
			break
		if bool(agent.get("is_bus", false)) or str(agent.get("transport_stop_id", "")) != stop_id or str(agent.get("state", "")) != "bus_wait":
			continue
		agent["state"] = "on_bus"
		agent["transport_stop_id"] = ""
		agent["transport_destination_stop"] = str(destinations[destination_index])
		destination_index += 1
		remaining_boarding -= 1
		if agent.get("node", null) != null and is_instance_valid(agent["node"]):
			agent["node"].visible = false
	var remaining_alighting := int(exchange.get("alighted", 0))
	for agent in traffic_agents:
		if remaining_alighting <= 0:
			break
		if bool(agent.get("is_bus", false)) or str(agent.get("state", "")) != "on_bus" or str(agent.get("transport_destination_stop", "")) != stop_id:
			continue
		agent["state"] = "walk"
		agent["transport_destination_stop"] = ""
		agent["transport_stop_id"] = ""
		agent["pos"] = _transport_stop_position(stop_id)
		agent["has_destination"] = false
		if agent.get("node", null) != null and is_instance_valid(agent["node"]):
			agent["node"].visible = true
			agent["node"].position = agent["pos"]
		_choose_pedestrian_destination(agent)
		remaining_alighting -= 1


func _transport_bus_stop_at_index(agent: Dictionary, route_index: int) -> void:
	var stop_id := ""
	for candidate in agent.get("route_stop_indices", {}):
		if int(agent["route_stop_indices"][candidate]) == route_index:
			stop_id = str(candidate)
			break
	if stop_id.is_empty():
		return
	var exchange: Dictionary = transport_system.board_and_alight(str(agent["bus_id"]), stop_id)
	_transport_visual_board_alight(stop_id, exchange)
	var revenue := int(exchange.get("revenue", 0.0))
	if revenue > 0:
		argent += revenue
		total_collected += revenue
	agent["stop_timer"] = TransportContent.BUS_STOP_DWELL_SECONDS
	agent["speed"] = 0.0


func _update_bus(agent: Dictionary, delta: float) -> void:
	var bus_id := str(agent.get("bus_id", ""))
	if not transport_system.buses.has(bus_id):
		agent["remove"] = true
		return
	var line: Dictionary = transport_system.lines.get(str(agent.get("line_id", "")), {})
	if line.is_empty() or not bool(line.get("active", false)) or not bool(line.get("route_valid", false)) or line.get("route", []).size() < 2:
		agent["remove"] = true
		transport_routes_dirty = true
		return
	if not buildings.has(agent["from"]) or not buildings.has(agent["to"]):
		agent["remove"] = true
		transport_routes_dirty = true
		return
	if not _is_traffic_road_type(str(buildings[agent["from"]]["type"])) or not _is_traffic_road_type(str(buildings[agent["to"]]["type"])):
		agent["remove"] = true
		transport_routes_dirty = true
		return
	if float(agent.get("stop_timer", 0.0)) > 0.0:
		agent["stop_timer"] = maxf(0.0, float(agent["stop_timer"]) - delta)
		agent["speed"] = move_toward(float(agent["speed"]), 0.0, delta * 4.0)
		return
	var target := float(agent["cruise_speed"])
	if _road_shape_for_cell(agent["from"]) == "curve":
		target *= 0.65
	if _traffic_hazard_near(agent) or _car_blocked_ahead(agent):
		target = 0.0
	agent["speed"] = move_toward(float(agent["speed"]), target, delta * 2.5)
	if float(agent["speed"]) <= 0.02:
		return
	agent["progress"] = float(agent["progress"]) + delta * float(agent["speed"]) / _traffic_segment_length(agent["from"], agent["to"])
	agent["anim_time"] = float(agent.get("anim_time", 0.0)) + delta * float(agent["speed"])
	if float(agent["progress"]) < 1.0:
		return
	var route: Array = agent["route"]
	var next_index := (int(agent["route_index"]) + 1) % route.size()
	agent["previous_from"] = agent["from"]
	agent["previous_to"] = agent["to"]
	agent["route_index"] = next_index
	agent["from"] = route[next_index]
	agent["to"] = route[(next_index + 1) % route.size()]
	agent["progress"] = 0.0
	if next_index == 0:
		transport_system.complete_rotation(bus_id, float(line.get("route_distance", 0.0)))
	_transport_bus_stop_at_index(agent, next_index)
	agent["speed"] = minf(float(agent["speed"]), float(agent["cruise_speed"]) * 0.60)


func _update_transport(delta: float) -> void:
	transport_refresh_timer += delta
	if transport_refresh_timer < _performance_interval(0.5):
		return
	var elapsed := transport_refresh_timer
	transport_refresh_timer = 0.0
	if utility_services.day != transport_last_day:
		transport_system.advance_day(utility_services.day)
		transport_last_day = utility_services.day
	_transport_sync()
	transport_system.update_demand(population, _transport_activity_count(), elapsed * Construction.GAME_MINUTES_PER_REAL_SECOND)
	_transport_sync_passenger_visuals()
	if transport_panel != null and transport_panel.visible:
		_refresh_transport_panel()
	if build_info_panel != null and build_info_panel.visible and not build_info_bus_id.is_empty():
		_refresh_placed_info()


func _update_traffic(delta: float) -> void:
	_reconcile_pedestrians()
	traffic_timer += delta
	if traffic_timer >= 5.0:
		traffic_timer = 0.0
		_spawn_traffic_agent()
	for i in range(traffic_agents.size() - 1, -1, -1):
		var agent: Dictionary = traffic_agents[i]
		if bool(agent.get("is_bus", false)):
			_update_bus(agent, delta)
		elif bool(agent.get("free_roam", false)):
			_update_pedestrian(agent, delta)
		else:
			_update_car(agent, delta)
		var node: Node3D = agent.get("node", null)
		if node != null and is_instance_valid(node):
			if bool(agent.get("free_roam", false)):
				node.position = agent["pos"]
				node.rotation.y = atan2(agent["dir"].x, agent["dir"].z)
			else:
				node.position = _agent_traffic_position(agent)
				var direction := _traffic_road_center(agent["to"]) - _traffic_road_center(agent["from"])
				direction.y = 0.0
				if direction.length() > 0.01:
					node.rotation.y = atan2(direction.x, direction.z)
				if not bool(agent.get("free_roam", false)):
					_check_car_collisions(agent)
			_animate_traffic_node(agent, delta)
		if bool(agent.get("remove", false)):
			_remove_traffic_agent_at(i)


func _direction_between(from_cell: Vector2i, to_cell: Vector2i) -> String:
	var diff := to_cell - from_cell
	if diff == Vector2i(0, -1):
		return "N"
	if diff == Vector2i(1, 0):
		return "E"
	if diff == Vector2i(0, 1):
		return "S"
	if diff == Vector2i(-1, 0):
		return "W"
	return ""


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat


func _enter_road_edit_mode(start_cell: Vector2i) -> void:
	road_edit_mode = true
	road_edit_cells = _find_connected_roads(start_cell)
	road_edit_selected.clear()
	road_edit_selected[start_cell] = true
	sell_item_button.visible = true
	sell_item_button.tooltip_text = "Vendre les routes selectionnees"
	rotate_item_button.visible = true
	move_item_button.visible = false
	if cancel_road_button != null:
		cancel_road_button.visible = false
	if rotation_button != null:
		rotation_button.visible = false
	_set_selected("Mode routes : touche pour selectionner, X pour vendre, fleche pour tourner")
	_update_road_edit_visuals()


func _exit_road_edit_mode() -> void:
	road_edit_mode = false
	for cell in road_edit_cells:
		if buildings.has(cell):
			var b: Dictionary = buildings[cell]
			if b["node"] != null:
				_restore_node_material(b["node"])
	road_edit_cells.clear()
	road_edit_selected.clear()
	sell_item_button.visible = false
	rotate_item_button.visible = false
	if cancel_road_button != null:
		cancel_road_button.visible = false
	_set_selected("Mode Explorer")
	_update_road_controls()


func _restore_node_material(node: Node) -> void:
	if node is GeometryInstance3D:
		if node.has_meta("original_material"):
			node.material_override = node.get_meta("original_material")
			node.remove_meta("original_material")
	for child in node.get_children():
		_restore_node_material(child)


func _update_road_edit_visuals() -> void:
	for cell in road_edit_cells:
		if not buildings.has(cell):
			continue
		var b: Dictionary = buildings[cell]
		if b["node"] == null:
			continue
		if road_edit_selected.has(cell):
			_set_selected_material(b["node"])
		else:
			_restore_node_material(b["node"])


func _set_selected_material(node: Node) -> void:
	if node is GeometryInstance3D:
		if not node.has_meta("original_material") and node.material_override != null:
			node.set_meta("original_material", node.material_override)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.8, 0.2, 0.7)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.6, 0.1)
		node.material_override = mat
	for child in node.get_children():
		_set_selected_material(child)


func _sell_selected_roads() -> void:
	if road_edit_selected.is_empty():
		_exit_road_edit_mode()
		return
	var count := 0
	for cell in road_edit_selected.keys():
		if buildings.has(cell) and _is_road_type(buildings[cell]["type"]):
			_sell_building(cell)
			road_edit_cells.erase(cell)
			count += 1
	road_edit_selected.clear()
	_refresh_road_network()
	_update_stats()
	_message("%d route(s) vendee(s) !" % count)
	if road_edit_cells.is_empty():
		_exit_road_edit_mode()
	else:
		_update_road_edit_visuals()


func _rotate_selected_roads() -> void:
	if road_edit_selected.is_empty():
		_message("Selectionne des routes d'abord !")
		return
	for cell in road_edit_selected.keys():
		if buildings.has(cell) and _is_road_type(buildings[cell]["type"]):
			var b: Dictionary = buildings[cell]
			b["rotation"] = (int(b.get("rotation", 0)) + 90) % 360
			b["auto_rotation"] = false
	_refresh_road_network()
	_message("Routes tournees de 90 degres !")
	_update_road_edit_visuals()


func _cancel_road_mode() -> void:
	if road_edit_mode:
		_exit_road_edit_mode()
		return
	mouse_down = false
	tap_candidate = false
	press_active = false
	long_press_done = false
	pan_after_press = false
	_clear_demolish_hover()
	_clear_ghost()
	mode = "explorer"
	build_rotation = 0
	build_rotation_manual = false
	_set_selected("Mode Explorer - pose annulee")
	_update_road_controls()


func _update_road_controls() -> void:
	if road_edit_mode:
		return
	var placing_mode := mode != "explorer" and mode != "demolish"
	var demolish_mode := mode == "demolish"
	var menu_open := false
	if menu_panel != null:
		menu_open = menu_panel.visible
	var moving_existing := moving_ghost != null or (action_cell.x >= 0 and buildings.has(action_cell))
	var unified_placement := placing_mode and not demolish_mode and not moving_existing and _is_unified_placement_mode()
	if cancel_road_button != null:
		cancel_road_button.visible = (placing_mode or demolish_mode) and not menu_open and not unified_placement and not moving_existing
		cancel_road_button.tooltip_text = "Quitter le mode suppression" if demolish_mode else "Arreter la pose d'objets"
	if rotation_button != null:
		rotation_button.visible = placing_mode and not menu_open and not unified_placement and not moving_existing
		rotation_button.offset_left = 94.0
		rotation_button.offset_right = 264.0
	var item_visible := action_cell.x >= 0 and buildings.has(action_cell)
	if unified_placement:
		item_visible = true
	if sell_item_button != null:
		sell_item_button.visible = item_visible and not menu_open
		if unified_placement:
			sell_item_button.tooltip_text = "Annuler le placement"
	if rotate_item_button != null:
		rotate_item_button.visible = item_visible and not menu_open
	if move_item_button != null:
		move_item_button.visible = item_visible and not menu_open
		if unified_placement:
			move_item_button.tooltip_text = "Valider la construction"


func _place_building(screen_pos: Vector2) -> void:
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		_message("Touche le sol de l'ile !")
		return
	_place_building_at_cell(world_to_build_cell(hit))


func _make_river_network_node(primary: Vector2i) -> Node3D:
	if not rivers.has(primary):
		return null
	var river: Dictionary = rivers[primary]
	var cells: Array = river.get("cells", [])
	if cells.is_empty():
		return null
	var center := _building_center(primary, DEFS["riviere"], int(river.get("rotation", 0)))
	var offsets := {}
	for c in cells:
		offsets[c] = build_cell_center(c) - center
	var node := city_graphics.make_river_network(offsets, river_cells)
	node.position = Vector3(center.x, island.SEA_LEVEL + 0.03, center.z)
	return node


func _refresh_river_visuals() -> void:
	for primary in rivers:
		var river: Dictionary = rivers[primary]
		var old_node: Node3D = river.get("node", null)
		if old_node != null and is_instance_valid(old_node):
			if old_node.get_parent() == self:
				remove_child(old_node)
			old_node.queue_free()
		var node := _make_river_network_node(primary)
		if node != null:
			add_child(node)
			river["node"] = node


func _place_river_at_cell(cell: Vector2i) -> bool:
	if not DEFS.has("riviere"):
		return false
	var def: Dictionary = DEFS["riviere"]
	var cells := _building_cells(cell, def, build_rotation)
	for c in cells:
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS or occupied.has(c):
			return false
		var point := build_cell_center(c)
		if not island.is_constructible_at(point.x, point.z) or island.is_river_at(point.x, point.z) or island.is_mountain_at(point.x, point.z):
			return false
	var center := _building_center(cell, def, build_rotation)
	if island.nature_near(center, _building_radius(def)):
		return false
	var river_points: Array = []
	for c in cells:
		var point := build_cell_center(c)
		river_points.append(point)
		island.set_manual_river(point.x, point.z, true, false)
	island.rebuild_terrain_at_points(river_points)
	rivers[cell] = {"cells": cells, "node": null, "rotation": build_rotation}
	for c in cells:
		river_cells[c] = cell
		occupied[c] = true
		cell_to_primary[c] = cell
	_refresh_river_visuals()
	return true


func _place_building_at_cell(cell: Vector2i, defer_finish: bool = false, announce: bool = true) -> bool:
	if not DEFS.has(mode):
		return false
	var def: Dictionary = DEFS[mode]
	if def.get("coastal", false) and not build_rotation_manual:
		build_rotation = _coastal_rotation_for_cell(cell, def)
	if def.get("transport_role", "") == "stop" and not build_rotation_manual:
		build_rotation = _transport_rotation_for_cell(cell, def)
	if _shop_limit_reached(mode):
		if announce:
			_message("Limite de 5 commerces atteinte pour cette catégorie")
		return false
	var cells := _building_cells(cell, def, build_rotation)
	var crosses_river := _is_traffic_road_type(mode) and _road_crosses_river(cell, def, build_rotation)
	for c in cells:
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			return false
		if occupied.has(c) and not (crosses_river and river_cells.has(c)):
			if announce:
				_message("Case deja occupee !")
			return false
	var center := _building_center(cell, def, build_rotation)
	var h: float = island.terrain_height_at(center.x, center.z)
	if not _terrain_allows_building(cell, def, build_rotation, mode):
		if announce:
			_message("Construis sur une zone plane constructible, hors eau, rivière et montagne !")
		return false
	if def.get("transport_role", "") == "stop" and _transport_stop_road_connection(cell, def, build_rotation).is_empty():
		if announce:
			_message("Installe l'arrêt à proximité immédiate d'une route de transport en commun !")
		return false
	if island.nature_near(center, _building_radius(def)):
		if announce:
			_message("Il y a un arbre ou une roche ici !")
		return false
	if def.get("coastal", false) and not _coastal_placement_valid(cell, def, build_rotation):
		if announce:
			_message("Construction réservée à une emprise constructible directement en bord de mer !")
		return false
	if mode == "usine" and enterprises == 0:
		if announce:
			_message("Construis d'abord une entreprise !")
		return false
	var cost: int = def["cost"]
	if argent < cost:
		if announce:
			_message("Pas assez d'argent !")
		return false
	argent -= cost
	var node := city_graphics.make_bridge("straight", mode) if crosses_river else make_building(mode)
	node.position = Vector3(center.x, maxf(h, 1.0) if crosses_river else h, center.z)
	node.rotation.y = deg_to_rad(build_rotation)
	_apply_building_scale(node, mode, def, 1, build_rotation)
	add_child(node)
	for c in cells:
		occupied[c] = true
		cell_to_primary[c] = cell
	var construction_duration := float(def.get("construction_minutes", Construction.duration_for_def(mode, def)))
	buildings[cell] = {
		"type": mode, "node": node, "progress": 0.0, "pending": 0, "pending_goods_cost": 0.0, "pending_private_expenses": 0.0,
		"pending_fiscal_tax": 0, "pending_fiscal_category": "",
		"resource_supplied": {}, "resource_imported_supplied": {}, "resource_supply_recorded": true,
		"revenue_owner": "private" if Commercial.is_commercial(def) else "municipal",
		"coin": null, "level": 1, "rotation": build_rotation, "bridge": crosses_river,
		"construction_start": _current_game_minute(), "construction_duration": construction_duration,
		"construction_complete": construction_duration <= 0.0, "construction_notified": construction_duration <= 0.0
	}
	_mark_buildings_changed()
	_set_construction_site_visual(buildings[cell], construction_duration > 0.0)
	if def["cat"] == "habitation":
		_sync_population_to_capacity()
	if _is_road_type(mode):
		buildings[cell]["auto_rotation"] = not build_rotation_manual
		buildings[cell]["shape"] = "straight"
		if not defer_finish:
			_refresh_road_network()
	if def["cat"] == "entreprise":
		enterprises += 1
	if mode == "ecole":
		schools += 1
	bonheur = clampi(bonheur, 0, 100)
	if announce:
		_message("%s construite !" % building_display_name(mode, 1))
	if not _is_voirie_type(mode):
		add_xp(def["xp"])
	if def["cat"] == "habitation" and not def.get("collective_residence", false):
		_tutorial_action("placed")
	if def.get("transport_role", "") != "" or _is_traffic_road_type(mode):
		_transport_sync()
	if not defer_finish:
		_finish_placement()
	return true


func _housing_population(building_level: int) -> int:
	return Population.individual_housing_capacity(building_level)


func _residential_capacity() -> int:
	var cap := 0
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if not Construction.is_operational(b, current) or not DEFS.has(b["type"]):
			continue
		if DEFS[b["type"]]["cat"] != "habitation":
			continue
		if DEFS[b["type"]].get("collective_residence", false):
			cap += int(DEFS[b["type"]].get("capacity", 0))
		else:
			cap += _housing_population(int(b["level"]))
	return cap


func _residential_building_count() -> int:
	var count := 0
	var current := _current_game_minute()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if Construction.is_operational(b, current) and DEFS.has(b["type"]) and DEFS[b["type"]]["cat"] == "habitation":
			count += 1
	return count


func _capacity() -> int:
	return _residential_capacity()


func _sync_population_to_capacity() -> void:
	population = clampi(population, 0, _residential_capacity())
	protected_population_floor = mini(protected_population_floor, population)


func _growth_service_coverage(report: Dictionary) -> float:
	var total := 0.0
	var count := 0
	var coverage_map: Dictionary = report.get("coverage", {})
	for category in Utilities.SERVICE_CATEGORIES:
		var coverage: Dictionary = coverage_map.get(category, {})
		if bool(coverage.get("active", false)):
			total += clampf(float(coverage.get("ratio", 0.0)), 0.0, 1.0)
			count += 1
	return total / float(count) if count > 0 else 1.0


func _update_population() -> void:
	var residential_capacity := _residential_capacity()
	population = clampi(population, 0, residential_capacity)
	if bonheur < 60 and not population_departure_active:
		population_departure_active = true
		protected_population_floor = int(floor(population * Construction.MIN_POPULATION_PROTECTED_RATIO))
		population_change_progress = 0.0
	elif bonheur >= 60 and population_departure_active:
		population_departure_active = false
		protected_population_floor = 0
		population_change_progress = 0.0
	protected_population_floor = mini(protected_population_floor, population)
	var current_minute: float = float(utility_services.day - 1) * Utilities.DAY_MINUTES + utility_services.minute
	if last_population_game_minute < 0.0:
		last_population_game_minute = current_minute
		return
	var elapsed: float = current_minute - last_population_game_minute
	if elapsed <= 0.0:
		return
	last_population_game_minute = current_minute
	if bonheur < 60:
		var departure_interval := 30.0 + 210.0 * (float(bonheur) / 60.0)
		population_change_progress += elapsed / departure_interval
		var minimum_population := mini(protected_population_floor, population)
		while population_change_progress >= 1.0 and population > minimum_population:
			population -= 1
			population_change_progress -= 1.0
			if population <= 1 or population % 5 == 0:
				_message("Des habitants sont partis progressivement...")
		if population <= minimum_population:
			population_change_progress = 0.0
		_update_stats()
		return
	var report := current_utility_report
	if report.is_empty():
		report = utility_services.calculate_report(buildings, DEFS, population, level)
	var service_coverage := _growth_service_coverage(report)
	var free_places := maxi(0, residential_capacity - population)
	var result := Population.calculate_growth(population_change_progress, elapsed, free_places, bonheur, service_coverage, _residential_building_count(), population)
	population_change_progress = float(result["progress"])
	var arrivals := mini(int(result["arrivals"]), free_places)
	if arrivals > 0:
		population += arrivals
		population_arrivals_recent += arrivals
		if population >= residential_capacity:
			population_change_progress = 0.0
	_update_stats()


func _update_stats() -> void:
	if habitants_value != null:
		habitants_value.text = "%d / %d" % [population, _residential_capacity()]
	argent_value.text = Economy.format_money(argent)
	if pending_value != null:
		pending_value.visible = false
	var happiness_color := Color(0.20, 0.65, 0.25)
	if bonheur < 80:
		happiness_color = Color(0.90, 0.55, 0.10)
	if bonheur < 60:
		happiness_color = Color(0.85, 0.15, 0.15)
	if bonheur_value != null:
		bonheur_value.text = "%d %%" % bonheur
		bonheur_value.add_theme_color_override("font_color", Color.BLACK)
	if bonheur_panel != null:
		var happiness_style := bonheur_panel.get_theme_stylebox("panel") as StyleBoxFlat
		if happiness_style != null:
			happiness_style.bg_color = Color.WHITE
			happiness_style.border_color = happiness_color
			happiness_style.set_border_width_all(2)
			bonheur_panel.add_theme_stylebox_override("panel", happiness_style)
	niveau_value.text = str(level)
	if xp_value != null:
		xp_value.visible = false
	if xp_popup != null and xp_popup.visible:
		_update_xp_popup()


func _message(text: String) -> void:
	message_timer = 0.0
	if notification_stack == null:
		_show_fallback_label(message_label, text)
		return
	_push_notification(text)


func _set_selected(text: String) -> void:
	selected_timer = 0.0
	if notification_stack == null:
		_show_fallback_label(selected_label, text)
		return
	_push_notification(text)


func _update_notification() -> void:
	if notification_stack != null:
		_hide_fallback_labels()
	var pending_count := 0
	var municipal_total := 0
	var private_total := 0.0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var def: Dictionary = DEFS[b["type"]]
		if def["cat"] == "habitation":
			continue
		var private_commercial := _is_private_commercial(b, def)
		var private_expenses := float(b.get("pending_private_expenses", 0.0))
		var private_due := private_commercial and private_expenses > 0.0
		if b["coin"] == null or not b["coin"].visible:
			continue
		if private_commercial and (b["pending"] > 0 or private_due):
			pending_count += 1
			private_total += float(b["pending"]) - private_expenses - float(b.get("pending_fiscal_tax", 0))
		elif not private_commercial and b["pending"] > 0:
			pending_count += 1
			municipal_total += int(b["pending"])
	if pending_count > 0:
		if pending_count != notification_shown_count or municipal_total != notification_shown_total or not is_equal_approx(private_total, notification_shown_private_total):
			notification_shown_count = pending_count
			notification_shown_total = municipal_total
			notification_shown_private_total = private_total
			var details: Array[String] = []
			if municipal_total > 0:
				details.append("Mairie : %s" % Economy.format_money(municipal_total))
			if not is_zero_approx(private_total):
				details.append("Privé : %s" % Economy.format_exact(private_total))
			var detail_text := " - ".join(details) if not details.is_empty() else "comptes à régulariser"
			var notification_text := "%d batiment(s) à régulariser : %s" % [pending_count, detail_text]
			if notification_stack == null:
				_show_fallback_label(notification_label, notification_text)
				notification_hide_timer = 0.0
			else:
				_push_notification(notification_text, 5.0)
	else:
		notification_shown_count = -1
		notification_shown_total = -1
		notification_shown_private_total = 0.0
		if notification_label != null:
			notification_label.text = ""
			notification_label.visible = false


func _housing_level(value: int) -> int:
	return clampi(value, 1, 10)


func gratte_ciel_floors(building_level: int) -> int:
	var lvl := _housing_level(building_level)
	return roundi(10.0 + float(lvl - 1) * 40.0 / 9.0)


func housing_floor_height(hcat: String) -> float:
	match hcat:
		"petite_maison":
			return 0.9
		"grande_maison":
			return 0.75
		"appart_banlieue":
			return 0.65
		"grand_appart":
			return 0.75
		_:
			return 0.4


func housing_height(hcat: String, building_level: int) -> float:
	var lvl := _housing_level(building_level)
	match hcat:
		"petite_maison":
			return 1.2 + float(lvl - 1) * 0.65
		"grande_maison":
			return 1.8 + float(lvl - 1) * 0.75
		"appart_banlieue":
			return 2.6 + float(lvl - 1) * 0.85
		"grand_appart":
			return 3.6 + float(lvl - 1) * 0.95
		"gratte_ciel":
			return 8.0 + float(gratte_ciel_floors(lvl) - 10) * 0.55
		_:
			return 0.8


func housing_floors(hcat: String, building_level: int) -> int:
	var lvl := _housing_level(building_level)
	if hcat == "gratte_ciel":
		return gratte_ciel_floors(lvl)
	return maxi(1, roundi(housing_height(hcat, lvl) / housing_floor_height(hcat)))


func housing_level_name(hcat: String, building_level: int) -> String:
	var lvl := _housing_level(building_level)
	if hcat == "gratte_ciel":
		return "Gratte-ciel %d étages" % gratte_ciel_floors(lvl)
	return str(HOUSING_LEVEL_NAMES[lvl - 1])


func building_display_name(kind: String, building_level: int = 1) -> String:
	var def: Dictionary = DEFS[kind]
	if def.get("collective_residence", false):
		return str(def["name"])
	if def["cat"] == "habitation":
		return "%s %s" % [housing_level_name(def["hcat"], building_level), def["style"]]
	return str(def["name"])


func housing_dimensions(hcat: String, building_level: int) -> Dictionary:
	var lvl := _housing_level(building_level)
	var floors := housing_floors(hcat, lvl)
	var height := housing_height(hcat, lvl)
	var floor_height := housing_floor_height(hcat)
	if hcat == "gratte_ciel":
		floor_height = height / float(floors)
	var width := 1.0
	var depth := 1.0
	match hcat:
		"petite_maison":
			width = 1.0
			depth = 1.0
		"grande_maison":
			width = 1.4
			depth = 1.3
		"appart_banlieue":
			width = 1.5
			depth = 1.4
		"grand_appart":
			width = 1.6
			depth = 1.5
		"gratte_ciel":
			width = 1.3
			depth = 1.3
	var growth := float(lvl - 1) * 0.02
	width += growth
	depth += growth
	return {"floors": floors, "height": height, "floor_height": floor_height, "width": width, "depth": depth}


func _toggle_menu(open: bool) -> void:
	if build_info_panel != null:
		build_info_panel.visible = false
	build_info_kind = ""
	build_info_placed_mode = false
	build_info_placed_cell = Vector2i(-1, -1)
	build_info_bus_id = ""
	if open:
		_clear_ghost()
		_clear_item_actions()
		if mode == "demolish":
			mode = "explorer"
			_clear_demolish_hover()
		_refresh_unlocks()
	menu_panel.visible = open
	if open:
		_tutorial_action("menu")
	_update_road_controls()


func _toggle_grid(enabled: bool) -> void:
	grid_visible = enabled
	if grid_overlay == null:
		grid_overlay = Node3D.new()
		add_child(grid_overlay)
		_build_grid_mesh()
	grid_overlay.visible = enabled


func _build_grid_mesh() -> void:
	for child in grid_overlay.get_children():
		child.queue_free()
	var half := MAP_CELLS * BUILD_CELL / 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 1.0, 1.0, 0.5)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var step := BUILD_CELL
	var x := -half
	while x <= half:
		var mi := MeshInstance3D.new()
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
		mesh.surface_add_vertex(Vector3(x, 1.55, -half))
		mesh.surface_add_vertex(Vector3(x, 1.55, half))
		mesh.surface_end()
		mi.mesh = mesh
		grid_overlay.add_child(mi)
		x += step
	var z := -half
	while z <= half:
		var mi := MeshInstance3D.new()
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
		mesh.surface_add_vertex(Vector3(-half, 1.55, z))
		mesh.surface_add_vertex(Vector3(half, 1.55, z))
		mesh.surface_end()
		mi.mesh = mesh
		grid_overlay.add_child(mi)
		z += step
	grid_overlay.visible = grid_visible


func _show_settings() -> void:
	menu_panel.visible = false
	if mail_panel != null:
		mail_panel.visible = false
	if utility_panel != null:
		utility_panel.visible = false
	if population_panel != null:
		population_panel.visible = false
	if history_panel != null:
		history_panel.visible = false
	settings_panel.visible = true


func _hide_settings() -> void:
	settings_panel.visible = false
	menu_panel.visible = true


func _confirm_reset() -> void:
	settings_panel.visible = false
	_confirm_reset_dialog()


func _confirm_reset_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.theme = ui_theme
	dialog.dialog_text = "Êtes-vous sûr de vouloir refaire une partie ?\n\nToutes vos constructions, votre argent, votre niveau et votre sauvegarde seront supprimés."
	dialog.title = "Confirmer la réinitialisation"
	dialog.ok_button_text = "Oui, recommencer"
	dialog.cancel_button_text = "Annuler"
	dialog.confirmed.connect(_do_reset)
	add_child(dialog)
	dialog.popup_centered()


func _do_reset() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	get_tree().reload_current_scene()


func _indicator_icon(kind: String) -> Texture2D:
	if indicator_icon_cache.has(kind):
		return indicator_icon_cache[kind]
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	match kind:
		"habitants":
			var blue := Color(0.20, 0.38, 0.68)
			_icon_circle(img, 24, 13, 7, blue)
			_icon_rect(img, 14, 23, 20, 17, blue)
			_icon_rect(img, 10, 25, 5, 13, blue)
			_icon_rect(img, 33, 25, 5, 13, blue)
		"argent":
			var w_color := Color(0.12, 0.28, 0.55)
			var points := [Vector2i(9, 10), Vector2i(15, 37), Vector2i(24, 22), Vector2i(33, 37), Vector2i(39, 10)]
			for segment in range(points.size() - 1):
				var from: Vector2i = points[segment]
				var to: Vector2i = points[segment + 1]
				var steps := maxi(absi(to.x - from.x), absi(to.y - from.y))
				for step in range(steps + 1):
					var ratio := float(step) / float(maxi(1, steps))
					var point := Vector2i(round(float(from.x) + float(to.x - from.x) * ratio), round(float(from.y) + float(to.y - from.y) * ratio))
					_icon_rect(img, point.x - 1, point.y - 1, 4, 4, w_color)
			_icon_rect(img, 5, 23, 38, 3, Color(0.95, 0.62, 0.12))
		"bonheur":
			var yellow := Color(1.0, 0.78, 0.20)
			var dark := Color(0.25, 0.20, 0.10)
			_icon_circle(img, 24, 24, 18, yellow)
			_icon_circle(img, 17, 19, 2, dark)
			_icon_circle(img, 31, 19, 2, dark)
			for x in range(15, 34):
				var y := 29 + int(3.0 * sin(float(x - 15) / 18.0 * PI))
				_icon_rect(img, x, y, 1, 2, dark)
		"xp":
			var blue := Color(0.25, 0.45, 0.85)
			for y in range(4, 44):
				var left := 24
				var right := 25
				if y < 18:
					left = 20 - int((y - 4) * 0.35)
					right = 28 + int((y - 4) * 0.25)
				elif y < 27:
					left = 14
					right = 31
				else:
					left = 17 + int((y - 27) * 0.35)
					right = 25 + int((y - 27) * 0.25)
				_icon_rect(img, left, y, right - left + 1, 1, blue)
	var texture := ImageTexture.create_from_image(img)
	indicator_icon_cache[kind] = texture
	return texture


func _make_menu_symbol_icon(symbol: String) -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	match symbol:
		"sell":
			for index in range(10, 38):
				_icon_rect(img, index, index, 4, 4, Color(0.85, 0.20, 0.20))
				_icon_rect(img, 47 - index, index, 4, 4, Color(0.85, 0.20, 0.20))
		"settings":
			_icon_circle(img, 24, 24, 17, Color(0.35, 0.40, 0.45))
			_icon_circle(img, 24, 24, 7, Color.WHITE)
			for offset in [Vector2i(-3, -22), Vector2i(-3, 18), Vector2i(-22, -3), Vector2i(18, -3)]:
				_icon_rect(img, 24 + offset.x, 24 + offset.y, 6, 6, Color(0.35, 0.40, 0.45))
		_:
			_icon_triangle(img, 18, 24, 12, 14, Color(0.30, 0.40, 0.55))
			_icon_rect(img, 18, 21, 22, 6, Color(0.30, 0.40, 0.55))
	img.resize(24, 24, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


func _make_book_icon() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(8, 56):
		for x in range(8, 56):
			img.set_pixel(x, y, Color(0.2, 0.3, 0.6))
	for y in range(14, 50):
		for x in range(18, 50):
			img.set_pixel(x, y, Color(0.95, 0.95, 0.9))
	for y in range(14, 50):
		for x in range(8, 18):
			img.set_pixel(x, y, Color(0.15, 0.22, 0.45))
	for y in range(8, 24):
		for x in range(30, 38):
			img.set_pixel(x, y, Color(0.85, 0.2, 0.2))
	return ImageTexture.create_from_image(img)


func _make_rotation_icon() -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := Color(0.35, 0.75, 1.0)
	_icon_circle(img, 24, 24, 17, color)
	_icon_circle(img, 24, 24, 12, Color(0, 0, 0, 0))
	_icon_rect(img, 29, 0, 19, 13, Color(0, 0, 0, 0))
	_icon_triangle(img, 39, 13, 7, 11, color)
	return ImageTexture.create_from_image(img)


func _make_move_icon() -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var color := Color(0.95, 0.95, 0.9)
	_icon_rect(img, 18, 18, 12, 12, color)
	_icon_rect(img, 21, 21, 6, 6, Color(0, 0, 0, 0))
	_icon_triangle(img, 24, 14, 6, 10, color)
	_icon_rect(img, 22, 14, 4, 8, color)
	for y in range(34, 44):
		var half_down := int((43 - y) * 0.55)
		_icon_rect(img, 24 - half_down, y, half_down * 2 + 1, 1, color)
	_icon_rect(img, 22, 26, 4, 8, color)
	for x in range(2, 12):
		var half_left := int((x - 2) * 0.55)
		_icon_rect(img, x, 24 - half_left, 1, half_left * 2 + 1, color)
	_icon_rect(img, 12, 22, 8, 4, color)
	for x in range(36, 46):
		var half_right := int((45 - x) * 0.55)
		_icon_rect(img, x, 24 - half_right, 1, half_right * 2 + 1, color)
	_icon_rect(img, 28, 22, 8, 4, color)
	return ImageTexture.create_from_image(img)


func _icon_rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and xx < 48 and yy >= 0 and yy < 48:
				img.set_pixel(xx, yy, color)


func _icon_circle(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	for yy in range(cy - r, cy + r + 1):
		for xx in range(cx - r, cx + r + 1):
			if xx >= 0 and xx < 48 and yy >= 0 and yy < 48 and (xx - cx) * (xx - cx) + (yy - cy) * (yy - cy) <= r * r:
				img.set_pixel(xx, yy, color)


func _icon_triangle(img: Image, cx: int, base_y: int, half_w: int, height: int, color: Color) -> void:
	for yy in range(base_y - height, base_y + 1):
		var t := float(base_y - yy) / float(height)
		var w := int(half_w * (1.0 - t))
		_icon_rect(img, cx - w, yy, w * 2 + 1, 1, color)


func _icon_for(kind: String) -> ImageTexture:
	if icon_cache.has(kind):
		return icon_cache[kind]
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if kind == "explorer":
		_icon_circle(img, 20, 20, 11, Color(0.3, 0.3, 0.35))
		_icon_circle(img, 20, 20, 6, Color(0, 0, 0, 0))
		_icon_rect(img, 28, 28, 14, 5, Color(0.3, 0.3, 0.35))
	elif kind in ["bus_stop_pole", "bus_stop_shelter", "bus_depot"]:
		if kind == "bus_stop_pole":
			_icon_rect(img, 22, 20, 4, 24, Color(0.25, 0.30, 0.34))
			_icon_rect(img, 10, 6, 28, 18, Color(0.08, 0.32, 0.68))
			_icon_rect(img, 15, 11, 18, 7, Color.WHITE)
		elif kind == "bus_stop_shelter":
			_icon_rect(img, 5, 8, 38, 5, Color(0.16, 0.40, 0.48))
			_icon_rect(img, 8, 13, 4, 27, Color(0.25, 0.31, 0.35))
			_icon_rect(img, 36, 13, 4, 27, Color(0.25, 0.31, 0.35))
			_icon_rect(img, 12, 18, 24, 12, Color(0.48, 0.72, 0.82))
			_icon_rect(img, 12, 34, 24, 4, Color(0.48, 0.30, 0.16))
		else:
			_icon_rect(img, 5, 12, 38, 28, Color(0.72, 0.75, 0.72))
			_icon_rect(img, 3, 8, 42, 5, Color(0.26, 0.34, 0.40))
			for x in [10, 21, 32]:
				_icon_rect(img, x, 22, 7, 18, Color(0.20, 0.27, 0.31))
			_icon_rect(img, 8, 14, 32, 4, Color(0.08, 0.30, 0.62))
	elif kind == "centre_echanges":
		_icon_rect(img, 8, 20, 32, 20, Color(0.72, 0.70, 0.62))
		_icon_rect(img, 5, 16, 38, 5, Color(0.30, 0.40, 0.48))
		for x in [12, 20, 28, 36]:
			_icon_rect(img, x, 22, 3, 15, Color(0.92, 0.89, 0.78))
		_icon_circle(img, 24, 10, 6, Color(0.30, 0.55, 0.68))
	elif DEFS.has(kind) and DEFS[kind].get("content_model", false):
		var content_def: Dictionary = DEFS[kind]
		if content_def.get("collective_residence", false):
			var floors := int(content_def.get("floors", 3))
			var body := Color(0.72, 0.76, 0.82).lightened(float(content_def.get("variant", 0)) * 0.025)
			_icon_rect(img, 12, 42 - floors * 2, 24, floors * 2, body)
			for floor in range(floors):
				_icon_rect(img, 16, 38 - floor * 2, 5, 2, Color(0.25, 0.48, 0.65))
				_icon_rect(img, 27, 38 - floor * 2, 5, 2, Color(0.25, 0.48, 0.65))
		else:
			var group := str(content_def.get("urban_group", ""))
			var variant := int(content_def.get("urban_variant", 0))
			var item_name := str(content_def.get("name", "")).to_lower()
			match group:
				"arbres":
					var colors := [Color(0.25, 0.55, 0.25), Color(0.65, 0.25, 0.20), Color(0.35, 0.62, 0.28)]
					_icon_circle(img, 24, 19, 13, colors[variant % colors.size()])
					_icon_rect(img, 22, 28, 4, 14, Color(0.35, 0.22, 0.12))
				"fleurs", "haies":
					_icon_rect(img, 22, 25, 4, 17, Color(0.25, 0.50, 0.22))
					for offset in [Vector2i(-9, -5), Vector2i(7, -8), Vector2i(0, 3)]:
						_icon_circle(img, 24 + offset.x, 18 + offset.y, 6, Color(0.90, 0.35 + float(variant % 3) * 0.15, 0.55))
				"petits_espaces", "parcs_quartier", "grands_parcs":
					_icon_rect(img, 5, 30, 38, 10, Color(0.30, 0.58, 0.28))
					_icon_circle(img, 17, 19, 10, Color(0.25, 0.55, 0.25))
					_icon_rect(img, 15, 27, 4, 12, Color(0.35, 0.22, 0.12))
					_icon_rect(img, 27, 25, 13, 4, Color(0.48, 0.30, 0.16))
				"places":
					_icon_rect(img, 5, 32, 38, 8, Color(0.72, 0.70, 0.64))
					_icon_rect(img, 20, 14, 8, 20, Color(0.55, 0.55, 0.52))
					_icon_circle(img, 24, 11, 6, Color(0.65, 0.62, 0.55))
				"mobilier":
					if item_name.contains("lampadaire") or item_name.contains("horloge"):
						_icon_rect(img, 22, 12, 4, 30, Color(0.25, 0.30, 0.34))
						_icon_circle(img, 24, 10, 7, Color(1.0, 0.85, 0.35))
					elif item_name.contains("velo") or item_name.contains("vélo"):
						_icon_circle(img, 14, 30, 7, Color(0.25, 0.30, 0.34))
						_icon_circle(img, 34, 30, 7, Color(0.25, 0.30, 0.34))
						_icon_rect(img, 14, 20, 20, 4, Color(0.25, 0.45, 0.65))
					else:
						_icon_rect(img, 7, 22, 34, 6, Color(0.48, 0.30, 0.16))
						_icon_rect(img, 7, 12, 34, 5, Color(0.48, 0.30, 0.16))
						_icon_rect(img, 11, 28, 4, 12, Color(0.25, 0.27, 0.28))
						_icon_rect(img, 33, 28, 4, 12, Color(0.25, 0.27, 0.28))
				"fontaines":
					_icon_rect(img, 5, 28, 38, 12, Color(0.62, 0.62, 0.58))
					_icon_rect(img, 9, 25, 30, 5, Color(0.20, 0.55, 0.78))
					_icon_rect(img, 22, 10, 4, 17, Color(0.35, 0.65, 0.85))
					_icon_circle(img, 24, 8, 5, Color(0.35, 0.65, 0.85))
				_:
					_icon_circle(img, 24, 20, 13, Color(0.25, 0.55, 0.25))
					_icon_rect(img, 22, 28, 4, 14, Color(0.35, 0.22, 0.12))
	elif ARCHITECTURE_HOUSES.has(kind):
		match kind:
			"maison_familiale":
				_icon_rect(img, 12, 20, 24, 20, Color(0.93, 0.88, 0.76))
				_icon_triangle(img, 24, 20, 16, 12, Color(0.65, 0.30, 0.24))
				_icon_rect(img, 21, 28, 6, 12, Color(0.42, 0.25, 0.15))
				_icon_circle(img, 10, 34, 4, Color(0.25, 0.55, 0.25))
				_icon_circle(img, 38, 34, 4, Color(0.25, 0.55, 0.25))
			"maison_contemporaine":
				_icon_rect(img, 9, 22, 30, 18, Color(0.72, 0.74, 0.72))
				_icon_rect(img, 17, 10, 22, 14, Color(0.48, 0.32, 0.20))
				_icon_rect(img, 12, 25, 10, 9, Color(0.35, 0.62, 0.72))
				_icon_rect(img, 27, 13, 9, 8, Color(0.35, 0.62, 0.72))
				_icon_rect(img, 7, 18, 34, 3, Color(0.72, 0.74, 0.72))
			"maison_campagne":
				_icon_rect(img, 11, 20, 26, 20, Color(0.72, 0.66, 0.54))
				_icon_triangle(img, 24, 20, 17, 13, Color(0.55, 0.25, 0.18))
				_icon_rect(img, 33, 5, 5, 13, Color(0.40, 0.30, 0.24))
				_icon_rect(img, 21, 28, 6, 12, Color(0.35, 0.20, 0.12))
				_icon_rect(img, 13, 24, 4, 8, Color(0.30, 0.42, 0.25))
				_icon_rect(img, 31, 24, 4, 8, Color(0.30, 0.42, 0.25))
			"maison_bourgeoise":
				_icon_rect(img, 10, 17, 28, 23, Color(0.91, 0.86, 0.72))
				_icon_triangle(img, 24, 17, 17, 11, Color(0.24, 0.27, 0.32))
				_icon_rect(img, 8, 25, 32, 3, Color(0.72, 0.62, 0.42))
				_icon_rect(img, 21, 27, 6, 13, Color(0.30, 0.18, 0.12))
				_icon_rect(img, 13, 21, 5, 7, Color(0.45, 0.65, 0.78))
				_icon_rect(img, 30, 21, 5, 7, Color(0.45, 0.65, 0.78))
			"maison_mediterraneenne":
				_icon_rect(img, 11, 20, 26, 20, Color(0.95, 0.72, 0.48))
				_icon_triangle(img, 24, 20, 17, 12, Color(0.72, 0.25, 0.16))
				_icon_rect(img, 21, 28, 6, 12, Color(0.35, 0.22, 0.14))
				_icon_rect(img, 13, 23, 4, 8, Color(0.20, 0.42, 0.55))
				_icon_rect(img, 31, 23, 4, 8, Color(0.20, 0.42, 0.55))
				_icon_circle(img, 37, 35, 4, Color(0.65, 0.30, 0.16))
	elif DEFS.has(kind) and DEFS[kind]["cat"] == "habitation":
		var def: Dictionary = DEFS[kind]
		var body: Color
		var roof: Color
		match def["style"]:
			"moderne":
				body = Color(0.6, 0.65, 0.7)
				roof = Color(0.3, 0.35, 0.45)
			"luxe":
				body = Color(0.95, 0.95, 0.98)
				roof = Color(0.85, 0.7, 0.2)
			_:
				body = Color(0.85, 0.75, 0.6)
				roof = Color(0.8, 0.3, 0.25)
		match def["hcat"]:
			"petite_maison":
				_icon_rect(img, 14, 24, 20, 16, body)
				_icon_triangle(img, 24, 24, 12, 10, roof)
			"grande_maison":
				_icon_rect(img, 10, 20, 28, 20, body)
				_icon_triangle(img, 24, 20, 16, 12, roof)
			"appart_banlieue":
				_icon_rect(img, 14, 10, 20, 30, body)
				_icon_rect(img, 12, 7, 24, 3, roof)
			"grand_appart":
				_icon_rect(img, 12, 6, 24, 34, body)
				_icon_rect(img, 10, 3, 28, 3, roof)
			"gratte_ciel":
				_icon_rect(img, 16, 6, 16, 38, body)
				_icon_rect(img, 14, 3, 20, 3, roof)
				_icon_rect(img, 23, 0, 2, 5, roof)
	elif DEFS.has(kind) and DEFS[kind].get("utility", false):
		match kind:
			"eolienne":
				_icon_rect(img, 22, 20, 4, 26, Color(0.55, 0.60, 0.64))
				_icon_circle(img, 24, 14, 5, Color(0.35, 0.40, 0.44))
				_icon_rect(img, 22, 2, 4, 12, Color(0.90, 0.92, 0.92))
				_icon_rect(img, 24, 13, 12, 4, Color(0.90, 0.92, 0.92))
				_icon_rect(img, 15, 17, 10, 4, Color(0.90, 0.92, 0.92))
			"centrale_electrique":
				_icon_rect(img, 7, 22, 34, 18, Color(0.45, 0.48, 0.50))
				_icon_rect(img, 12, 5, 5, 18, Color(0.65, 0.65, 0.60))
				_icon_rect(img, 31, 5, 5, 18, Color(0.65, 0.65, 0.60))
				_icon_rect(img, 21, 25, 6, 12, Color(0.95, 0.75, 0.20))
			"champ_solaire":
				for x in [7, 21, 35]:
					_icon_rect(img, x - 5, 12, 10, 20, Color(0.15, 0.35, 0.65))
					_icon_rect(img, x - 1, 32, 2, 12, Color(0.45, 0.48, 0.50))
			"usine_nucleaire":
				_icon_rect(img, 5, 25, 38, 15, Color(0.60, 0.62, 0.60))
				_icon_circle(img, 15, 17, 8, Color(0.80, 0.80, 0.75))
				_icon_circle(img, 33, 17, 8, Color(0.80, 0.80, 0.75))
				_icon_circle(img, 24, 10, 5, Color(0.90, 0.75, 0.20))
			"chateau_eau":
				_icon_rect(img, 22, 22, 4, 22, Color(0.65, 0.66, 0.62))
				_icon_rect(img, 12, 5, 24, 15, Color(0.20, 0.50, 0.75))
				_icon_triangle(img, 24, 5, 14, 7, Color(0.20, 0.50, 0.75))
			"reservoir_eau":
				_icon_rect(img, 6, 12, 16, 26, Color(0.20, 0.50, 0.75))
				_icon_rect(img, 26, 12, 16, 26, Color(0.20, 0.50, 0.75))
				_icon_rect(img, 4, 9, 20, 4, Color(0.65, 0.66, 0.62))
				_icon_rect(img, 24, 9, 20, 4, Color(0.65, 0.66, 0.62))
			"station_compression_gaz":
				_icon_rect(img, 7, 24, 34, 16, Color(0.60, 0.58, 0.52))
				_icon_circle(img, 17, 20, 7, Color(0.85, 0.48, 0.18))
				_icon_circle(img, 31, 20, 7, Color(0.85, 0.48, 0.18))
				_icon_rect(img, 5, 34, 38, 4, Color(0.30, 0.32, 0.33))
			"terminal_gazier":
				for x in [10, 24, 38]:
					_icon_rect(img, x - 5, 10, 10, 28, Color(0.72, 0.72, 0.66))
				_icon_rect(img, 4, 36, 40, 5, Color(0.30, 0.32, 0.33))
				_icon_rect(img, 20, 39, 8, 6, Color(0.85, 0.48, 0.18))
	elif DEFS.has(kind) and DEFS[kind].get("public_service", false):
		match kind:
			"caserne_pompiers":
				_icon_rect(img, 7, 18, 34, 24, Color(0.78, 0.25, 0.22))
				_icon_rect(img, 11, 25, 10, 14, Color(0.18, 0.22, 0.28))
				_icon_rect(img, 27, 25, 10, 14, Color(0.18, 0.22, 0.28))
				_icon_circle(img, 24, 12, 4, Color(0.98, 0.80, 0.20))
			"centre_secours_principal":
				_icon_rect(img, 5, 20, 38, 22, Color(0.65, 0.20, 0.20))
				_icon_rect(img, 18, 5, 12, 35, Color(0.82, 0.30, 0.24))
				for x in [9, 20, 31]:
					_icon_rect(img, x, 27, 7, 12, Color(0.16, 0.20, 0.26))
				_icon_rect(img, 22, 8, 4, 8, Color(0.98, 0.85, 0.30))
			"commissariat_police":
				_icon_rect(img, 8, 17, 32, 25, Color(0.25, 0.38, 0.65))
				_icon_rect(img, 20, 25, 8, 17, Color(0.15, 0.20, 0.32))
				_icon_circle(img, 24, 14, 6, Color(0.95, 0.95, 0.90))
			"hotel_de_police":
				_icon_rect(img, 5, 20, 12, 22, Color(0.30, 0.42, 0.68))
				_icon_rect(img, 31, 20, 12, 22, Color(0.30, 0.42, 0.68))
				_icon_rect(img, 15, 12, 18, 30, Color(0.38, 0.50, 0.76))
				_icon_rect(img, 21, 25, 6, 17, Color(0.16, 0.20, 0.32))
				_icon_rect(img, 23, 2, 2, 10, Color(0.60, 0.60, 0.60))
				_icon_rect(img, 25, 2, 8, 5, Color(0.85, 0.25, 0.25))
			"clinique":
				_icon_rect(img, 8, 17, 32, 25, Color(0.92, 0.95, 0.96))
				_icon_rect(img, 12, 23, 10, 9, Color(0.45, 0.72, 0.84))
				_icon_rect(img, 21, 20, 6, 18, Color(0.85, 0.20, 0.22))
				_icon_rect(img, 15, 26, 18, 6, Color(0.85, 0.20, 0.22))
			"hopital_central":
				_icon_rect(img, 5, 22, 12, 20, Color(0.88, 0.92, 0.94))
				_icon_rect(img, 31, 22, 12, 20, Color(0.88, 0.92, 0.94))
				_icon_rect(img, 15, 10, 18, 32, Color(0.95, 0.97, 0.98))
				_icon_rect(img, 21, 14, 6, 18, Color(0.85, 0.20, 0.22))
				_icon_rect(img, 15, 20, 18, 6, Color(0.85, 0.20, 0.22))
			"ecole_primaire":
				_icon_rect(img, 8, 19, 32, 23, Color(0.96, 0.76, 0.32))
				_icon_triangle(img, 24, 19, 18, 11, Color(0.72, 0.42, 0.24))
				_icon_circle(img, 14, 27, 3, Color(0.85, 0.30, 0.30))
				_icon_circle(img, 24, 27, 3, Color(0.25, 0.55, 0.75))
				_icon_circle(img, 34, 27, 3, Color(0.35, 0.65, 0.35))
			"college_public":
				_icon_rect(img, 7, 17, 9, 25, Color(0.35, 0.52, 0.72))
				_icon_rect(img, 32, 17, 9, 25, Color(0.35, 0.52, 0.72))
				_icon_rect(img, 14, 12, 20, 12, Color(0.45, 0.62, 0.80))
				_icon_rect(img, 14, 29, 20, 13, Color(0.35, 0.65, 0.40))
				_icon_rect(img, 22, 23, 4, 8, Color(0.95, 0.95, 0.90))
			"lycee_moderne":
				_icon_rect(img, 6, 14, 10, 28, Color(0.55, 0.62, 0.70))
				_icon_rect(img, 32, 9, 10, 33, Color(0.45, 0.55, 0.65))
				_icon_rect(img, 16, 18, 16, 24, Color(0.65, 0.82, 0.90))
				for x in [9, 35]:
					for y in [19, 27, 35]:
						_icon_rect(img, x, y, 4, 4, Color(0.90, 0.95, 1.0))
				_icon_rect(img, 20, 25, 8, 17, Color(0.25, 0.35, 0.45))
	else:
		match kind:
			"eau":
				_icon_rect(img, 12, 24, 24, 16, Color(0.6, 0.6, 0.65))
				_icon_circle(img, 24, 16, 10, Color(0.2, 0.5, 0.85))
			"electricite":
				_icon_rect(img, 8, 24, 32, 16, Color(0.4, 0.4, 0.45))
				_icon_rect(img, 6, 20, 36, 4, Color(0.95, 0.8, 0.2))
				_icon_rect(img, 14, 8, 6, 12, Color(0.7, 0.7, 0.75))
				_icon_rect(img, 28, 8, 6, 12, Color(0.7, 0.7, 0.75))
			"assainissement":
				_icon_rect(img, 8, 24, 32, 16, Color(0.4, 0.5, 0.45))
				_icon_circle(img, 24, 18, 10, Color(0.2, 0.6, 0.6))
			"college":
				_icon_rect(img, 10, 18, 28, 22, Color(0.4, 0.55, 0.8))
				_icon_rect(img, 8, 14, 32, 4, Color(0.25, 0.35, 0.55))
				_icon_rect(img, 23, 2, 2, 12, Color(0.6, 0.6, 0.6))
				_icon_rect(img, 25, 2, 8, 5, Color(0.85, 0.2, 0.2))
			"universite":
				_icon_rect(img, 8, 20, 32, 20, Color(0.9, 0.88, 0.8))
				_icon_rect(img, 6, 16, 36, 4, Color(0.7, 0.65, 0.55))
				for cx in [12, 20, 28, 36]:
					_icon_rect(img, cx, 22, 3, 16, Color(0.95, 0.93, 0.85))
			"commissariat":
				_icon_rect(img, 10, 18, 28, 22, Color(0.25, 0.35, 0.6))
				_icon_rect(img, 8, 14, 32, 4, Color(0.4, 0.55, 0.85))
				_icon_circle(img, 24, 28, 5, Color(0.95, 0.95, 0.95))
			"pompiers":
				_icon_rect(img, 8, 20, 32, 20, Color(0.8, 0.25, 0.25))
				_icon_rect(img, 6, 16, 36, 4, Color(0.55, 0.15, 0.15))
				_icon_rect(img, 12, 24, 8, 14, Color(0.25, 0.25, 0.3))
				_icon_rect(img, 28, 24, 8, 14, Color(0.25, 0.25, 0.3))
				_icon_circle(img, 24, 12, 3, Color(0.95, 0.8, 0.2))
			"commodites":
				_icon_rect(img, 22, 26, 4, 14, Color(0.45, 0.3, 0.15))
				_icon_circle(img, 24, 18, 12, Color(0.2, 0.55, 0.2))
				_icon_rect(img, 6, 30, 10, 3, Color(0.55, 0.35, 0.2))
				_icon_rect(img, 34, 30, 10, 3, Color(0.55, 0.35, 0.2))
			"utilities":
				_icon_rect(img, 21, 5, 6, 24, Color(0.95, 0.75, 0.20))
				_icon_rect(img, 12, 17, 24, 6, Color(0.95, 0.75, 0.20))
				_icon_circle(img, 24, 29, 12, Color(0.20, 0.50, 0.75))
				_icon_rect(img, 22, 29, 4, 14, Color(0.85, 0.48, 0.18))
			"services_publics":
				_icon_rect(img, 8, 20, 32, 20, Color(0.9, 0.88, 0.8))
				_icon_triangle(img, 24, 20, 18, 10, Color(0.7, 0.65, 0.55))
				_icon_rect(img, 23, 2, 2, 10, Color(0.6, 0.6, 0.6))
				_icon_rect(img, 25, 2, 8, 5, Color(0.85, 0.2, 0.2))
			"pave":
				_icon_rect(img, 5, 8, 38, 32, Color(0.76, 0.72, 0.64))
				for x in [14, 24, 34]:
					_icon_rect(img, x, 8, 1, 32, Color(0.55, 0.53, 0.48))
				for y in [16, 24, 32]:
					_icon_rect(img, 5, y, 38, 1, Color(0.55, 0.53, 0.48))
			"route":
				_icon_rect(img, 4, 20, 40, 10, Color(0.25, 0.25, 0.28))
				_icon_rect(img, 8, 24, 6, 2, Color(0.95, 0.95, 0.95))
				_icon_rect(img, 20, 24, 6, 2, Color(0.95, 0.95, 0.95))
				_icon_rect(img, 32, 24, 6, 2, Color(0.95, 0.95, 0.95))
			"chemin":
				_icon_rect(img, 4, 20, 40, 10, Color(0.55, 0.42, 0.28))
				_icon_rect(img, 8, 22, 32, 6, Color(0.62, 0.48, 0.32))
			"parc":
				_icon_rect(img, 22, 26, 4, 14, Color(0.45, 0.3, 0.15))
				_icon_circle(img, 24, 18, 12, Color(0.2, 0.55, 0.2))
			"ecole":
				_icon_rect(img, 10, 22, 28, 18, Color(0.95, 0.75, 0.3))
				_icon_triangle(img, 24, 22, 16, 10, Color(0.7, 0.45, 0.2))
			"hopital":
				_icon_rect(img, 10, 14, 28, 26, Color(0.95, 0.95, 0.95))
				_icon_rect(img, 21, 18, 6, 18, Color(0.85, 0.2, 0.2))
				_icon_rect(img, 15, 24, 18, 6, Color(0.85, 0.2, 0.2))
			"mairie":
				_icon_rect(img, 10, 22, 28, 18, Color(0.9, 0.85, 0.7))
				_icon_circle(img, 24, 18, 8, Color(0.7, 0.3, 0.3))
				_icon_rect(img, 23, 2, 2, 12, Color(0.6, 0.6, 0.6))
				_icon_rect(img, 25, 2, 8, 5, Color(0.85, 0.2, 0.2))
			"centre_commercial":
				_icon_rect(img, 6, 16, 36, 24, Color(0.55, 0.4, 0.75))
				_icon_rect(img, 4, 12, 40, 4, Color(0.4, 0.3, 0.6))
				_icon_rect(img, 20, 28, 8, 12, Color(0.3, 0.2, 0.45))
			"bureau":
				_icon_rect(img, 16, 8, 16, 32, Color(0.4, 0.45, 0.55))
				for wy in range(12, 36, 6):
					for wx in range(19, 30, 5):
						_icon_rect(img, wx, wy, 3, 3, Color(0.9, 0.95, 1.0))
			"btp":
				_icon_rect(img, 10, 22, 28, 18, Color(0.9, 0.7, 0.2))
				_icon_rect(img, 8, 18, 32, 4, Color(0.6, 0.45, 0.1))
				_icon_rect(img, 36, 4, 3, 16, Color(0.6, 0.6, 0.6))
				_icon_rect(img, 24, 4, 15, 3, Color(0.6, 0.6, 0.6))
			"tech":
				_icon_rect(img, 12, 14, 24, 24, Color(0.2, 0.3, 0.6))
				_icon_rect(img, 23, 4, 2, 10, Color(0.7, 0.7, 0.7))
				_icon_circle(img, 24, 4, 2, Color(0.85, 0.2, 0.2))
				_icon_rect(img, 18, 20, 12, 12, Color(0.4, 0.55, 0.9))
			"usine":
				_icon_rect(img, 8, 22, 24, 18, Color(0.5, 0.5, 0.55))
				_icon_rect(img, 30, 8, 6, 14, Color(0.3, 0.3, 0.32))
				_icon_circle(img, 33, 5, 3, Color(0.75, 0.75, 0.75))
			"commerce":
				_icon_rect(img, 10, 18, 28, 22, Color(0.3, 0.5, 0.9))
				_icon_rect(img, 8, 14, 32, 5, Color(0.95, 0.95, 0.95))
				_icon_rect(img, 20, 28, 8, 12, Color(0.2, 0.25, 0.35))
			"epicerie":
				_icon_rect(img, 10, 22, 28, 16, Color(0.55, 0.4, 0.25))
				_icon_circle(img, 17, 18, 5, Color(0.9, 0.2, 0.2))
				_icon_circle(img, 24, 16, 5, Color(0.95, 0.6, 0.1))
				_icon_circle(img, 31, 18, 5, Color(0.4, 0.8, 0.2))
			"boulangerie":
				_icon_circle(img, 24, 24, 13, Color(0.85, 0.6, 0.25))
				_icon_rect(img, 15, 18, 2, 12, Color(0.95, 0.85, 0.6))
				_icon_rect(img, 23, 16, 2, 16, Color(0.95, 0.85, 0.6))
				_icon_rect(img, 31, 18, 2, 12, Color(0.95, 0.85, 0.6))
			"poissonnerie":
				_icon_circle(img, 27, 24, 10, Color(0.6, 0.75, 0.85))
				_icon_rect(img, 6, 18, 10, 12, Color(0.6, 0.75, 0.85))
				_icon_circle(img, 31, 20, 2, Color(0.1, 0.1, 0.1))
			"boucherie":
				_icon_circle(img, 24, 24, 12, Color(0.85, 0.3, 0.35))
				_icon_rect(img, 6, 22, 36, 4, Color(0.95, 0.95, 0.9))
				_icon_circle(img, 6, 24, 3, Color(0.95, 0.95, 0.9))
				_icon_circle(img, 42, 24, 3, Color(0.95, 0.95, 0.9))
			"bar":
				_icon_rect(img, 14, 16, 20, 24, Color(0.85, 0.6, 0.2))
				_icon_rect(img, 34, 20, 6, 12, Color(0.85, 0.6, 0.2))
				_icon_circle(img, 24, 14, 8, Color(0.95, 0.95, 0.95))
			"fleuriste":
				_icon_rect(img, 22, 24, 4, 16, Color(0.25, 0.55, 0.25))
				_icon_circle(img, 17, 17, 6, Color(0.95, 0.35, 0.65))
				_icon_circle(img, 29, 15, 6, Color(0.95, 0.65, 0.25))
				_icon_circle(img, 24, 23, 6, Color(0.75, 0.35, 0.85))
			"primeur":
				_icon_rect(img, 8, 26, 32, 12, Color(0.65, 0.42, 0.22))
				_icon_circle(img, 16, 20, 6, Color(0.95, 0.55, 0.15))
				_icon_circle(img, 25, 17, 6, Color(0.45, 0.75, 0.20))
				_icon_circle(img, 34, 21, 6, Color(0.85, 0.20, 0.18))
			"cafe":
				_icon_rect(img, 12, 18, 22, 18, Color(0.55, 0.32, 0.20))
				_icon_rect(img, 34, 21, 7, 10, Color(0.55, 0.32, 0.20))
				_icon_rect(img, 15, 14, 16, 4, Color(0.95, 0.85, 0.65))
			"restaurant":
				_icon_circle(img, 24, 26, 14, Color(0.95, 0.95, 0.95))
				_icon_circle(img, 24, 26, 9, Color(0.8, 0.8, 0.8))
				_icon_circle(img, 24, 26, 5, Color(0.9, 0.45, 0.25))
			"pharmacie":
				_icon_rect(img, 10, 14, 28, 26, Color(0.95, 0.95, 0.95))
				_icon_rect(img, 21, 18, 6, 18, Color(0.1, 0.7, 0.3))
				_icon_rect(img, 15, 24, 18, 6, Color(0.1, 0.7, 0.3))
			_:
				_icon_rect(img, 12, 12, 24, 24, Color(0.6, 0.6, 0.6))
	img.resize(24, 24, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(img)
	icon_cache[kind] = tex
	return tex


func _set_application_active(active: bool) -> void:
	if application_active == active:
		return
	application_active = active
	if active:
		RenderingServer.render_loop_enabled = true
		_invalidate_visibility_cache()
		clock_timer = 0.0
		visibility_timer = 0.0
		growth_timer = 0.0
		progress_timer = 0.0
		produce_timer = 0.0
		transport_refresh_timer = 0.0
		traffic_timer = 0.0
		last_population_game_minute = _current_game_minute()
	else:
		save_game()
		RenderingServer.render_loop_enabled = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_set_application_active(false)
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED]:
		_set_application_active(true)


func _rivers_to_dict() -> Array:
	var result: Array = []
	for primary in rivers:
		var river: Dictionary = rivers[primary]
		var cells: Array = []
		for c in river["cells"]:
			cells.append([c.x, c.y])
		var node: Node3D = river.get("node", null)
		var saved_rotation := float(river.get("rotation", rad_to_deg(node.rotation.y) if node != null else 0.0))
		result.append({
			"x": primary.x, "y": primary.y, "cells": cells,
			"rotation": saved_rotation
		})
	return result


func _restore_rivers(data: Variant, cell_offset: int) -> void:
	if not data is Array or not DEFS.has("riviere"):
		return
	var def: Dictionary = DEFS["riviere"]
	var river_points: Array = []
	var claimed_cells: Dictionary = {}
	for entry in data:
		if not entry is Dictionary:
			continue
		var primary := Vector2i(int(entry.get("x", 0)) + cell_offset, int(entry.get("y", 0)) + cell_offset)
		var rotation := int(entry.get("rotation", 0.0))
		var saved_cells: Array = []
		var raw_cells = entry.get("cells", [])
		if raw_cells is Array:
			for pair in raw_cells:
				if pair is Array and pair.size() >= 2:
					saved_cells.append(Vector2i(int(pair[0]) + cell_offset, int(pair[1]) + cell_offset))
		if saved_cells.is_empty():
			saved_cells = _building_cells(primary, def, rotation)
		var cells: Array = []
		for saved_cell in saved_cells:
			var c: Vector2i = saved_cell
			if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
				continue
			if claimed_cells.has(c) or (occupied.has(c) and not river_cells.has(c)):
				continue
			cells.append(c)
		if cells.is_empty():
			continue
		var target_primary := primary
		if not rivers.has(target_primary) and (not cells.has(target_primary) or claimed_cells.has(target_primary)):
			target_primary = cells[0]
		if not rivers.has(target_primary):
			rivers[target_primary] = {"cells": [], "node": null, "rotation": rotation}
		var river: Dictionary = rivers[target_primary]
		for saved_cell in cells:
			var c: Vector2i = saved_cell
			claimed_cells[c] = true
			if not river["cells"].has(c):
				river["cells"].append(c)
			river_cells[c] = target_primary
			occupied[c] = true
			cell_to_primary[c] = target_primary
			var point := build_cell_center(c)
			river_points.append(point)
			island.set_manual_river(point.x, point.z, true, false)
	island.rebuild_terrain_at_points(river_points)
	_refresh_river_visuals()


func _report_persistence_error(message: String) -> void:
	if message.is_empty():
		return
	push_warning(message)
	_message(message)


func save_game() -> void:
	last_save_error = ""
	if pivot == null:
		last_save_error = "Sauvegarde impossible : scène non initialisée."
		_report_persistence_error(last_save_error)
		return
	var data := {
		"save_version": Economy.SAVE_VERSION,
		"map_version": MAP_SAVE_VERSION,
		"map_cells": MAP_CELLS,
		"currency": Economy.CURRENCY_NAME,
		"argent": argent,
		"private_argent": private_argent,
		"commercial_accounts_version": COMMERCIAL_ACCOUNTS_VERSION,
		"population": population,
		"population_change_progress": population_change_progress,
		"population_arrivals_recent": population_arrivals_recent,
		"bonheur": bonheur,
		"level": level,
		"xp": xp,
		"total_collected": total_collected,
		"azimuth": azimuth,
		"elevation": elevation,
		"cam_dist": cam_dist,
		"pivot_x": pivot.position.x,
		"pivot_z": pivot.position.z,
		"buildings": [],
		"rivers": _rivers_to_dict(),
		"nature": island.get_nature_state(),
		"objectives_done": _objectives_done_states(),
		"utilities": utility_services.to_dict(),
		"utilities_animation_enabled": utilities_animation_enabled,
		"performance_profile": performance_profile,
		"performance_fps_mode": performance_fps_mode,
		"traffic": _traffic_to_dict(),
		"transport": transport_system.to_dict(),
		"exchange": exchange_system.to_dict(),
		"fiscal": fiscal_system.to_dict(),
		"saved_at_unix": Time.get_unix_time_from_system(),
		"protected_population_floor": protected_population_floor,
		"population_departure_active": population_departure_active,
		"tutorial": {"active": tutorial_active, "step": tutorial_step, "flags": tutorial_flags.duplicate(true)}
	}
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		data["buildings"].append({
			"x": cell.x,
			"y": cell.y,
			"type": b["type"],
			"transport_id": str(b.get("transport_id", "")),
			"level": b["level"],
			"rotation": int(b.get("rotation", 0)),
			"auto_rotation": bool(b.get("auto_rotation", true)),
			"bridge": bool(b.get("bridge", false)),
			"progress": b["progress"],
			"pending": b["pending"],
			"pending_goods_cost": float(b.get("pending_goods_cost", 0.0)),
			"pending_private_expenses": float(b.get("pending_private_expenses", 0.0)),
			"pending_fiscal_tax": int(b.get("pending_fiscal_tax", 0)),
			"pending_fiscal_category": str(b.get("pending_fiscal_category", "")),
			"resource_supplied": b.get("resource_supplied", {}).duplicate(true),
			"resource_imported_supplied": b.get("resource_imported_supplied", {}).duplicate(true),
			"resource_supply_recorded": bool(b.get("resource_supply_recorded", false)),
			"revenue_owner": str(b.get("revenue_owner", "private" if Commercial.is_commercial(DEFS[b["type"]]) else "municipal")),
			"construction_start": float(b.get("construction_start", 0.0)),
			"construction_duration": float(b.get("construction_duration", 0.0)),
			"construction_complete": bool(b.get("construction_complete", true)),
			"construction_notified": bool(b.get("construction_notified", true))
		})
	if not save_manager.write_json(SAVE_PATH, data):
		last_save_error = save_manager.last_error
		_report_persistence_error(last_save_error)


func _load_cells_are_free(cell: Vector2i, def: Dictionary, rotation: int, kind: String = "") -> bool:
	var traffic_road := _is_traffic_road_type(kind)
	for c in _building_cells(cell, def, rotation):
		if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
			return false
		if occupied.has(c) and not (traffic_road and river_cells.has(c)):
			return false
	return _terrain_allows_building(cell, def, rotation, kind)


func _find_available_load_cell(origin: Vector2i, def: Dictionary, rotation: int, kind: String = "") -> Vector2i:
	if _load_cells_are_free(origin, def, rotation, kind):
		return origin
	for radius in range(1, MAP_CELLS):
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				if maxi(absi(dx), absi(dy)) != radius:
					continue
				var candidate := origin + Vector2i(dx, dy)
				if _load_cells_are_free(candidate, def, rotation, kind):
					return candidate
	return Vector2i(-1, -1)


func _saved_transport_id_for_entry(entry: Dictionary, def: Dictionary, transport_data: Dictionary) -> String:
	var original_cell := Vector2i(int(entry.get("x", 0)), int(entry.get("y", 0)))
	var expected_role := str(def.get("transport_role", ""))
	var kind := str(entry.get("type", ""))
	for collection_name in ["stops", "depots"]:
		var collection: Dictionary = transport_data.get(collection_name, {})
		var expected_collection_role := "stop" if collection_name == "stops" else "depot"
		if expected_role != expected_collection_role:
			continue
		for id in collection:
			var item: Dictionary = collection[id]
			if str(item.get("kind", kind)) != kind:
				continue
			var cell_value = item.get("cell", null)
			if not cell_value is Array or cell_value.size() < 2:
				continue
			var saved_cell := Vector2i(int(cell_value[0]), int(cell_value[1]))
			if saved_cell == original_cell:
				return str(id)
	return ""


func _release_building_nodes() -> void:
	if moving_ghost != null or moving_original != null:
		_clear_item_actions()
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var coin = b.get("coin", null)
		if coin != null and is_instance_valid(coin):
			if coin.get_parent() == self:
				remove_child(coin)
			coin.queue_free()
		b["coin"] = null
		var node: Node3D = b.get("node", null)
		if node != null and is_instance_valid(node):
			if node.get_parent() == self:
				remove_child(node)
			node.queue_free()
		b["node"] = null
	buildings.clear()
	_mark_buildings_changed()


func load_game() -> void:
	last_load_error = ""
	var read_result := save_manager.read_json(SAVE_PATH)
	if not bool(read_result.get("exists", false)):
		return
	if not bool(read_result.get("ok", false)):
		last_load_error = str(read_result.get("error", "Lecture de la sauvegarde impossible."))
		_report_persistence_error(last_load_error)
		return
	var parsed: Dictionary = read_result["data"]
	var text := str(read_result.get("text", ""))
	var had_saved_balance: bool = parsed.has("argent")
	_clear_traffic_agents()
	_transport_clear_parked_nodes()
	var legacy_migration := int(parsed.get("save_version", 1)) < Economy.SAVE_VERSION
	var commercial_accounts_migrated := int(parsed.get("commercial_accounts_version", 1)) >= COMMERCIAL_ACCOUNTS_VERSION
	var saved_map_cells := int(parsed.get("map_cells", 125))
	var map_migrated := saved_map_cells != MAP_CELLS
	var cell_offset := int(round((MAP_CELLS - saved_map_cells) / 2.0)) if map_migrated else 0
	var transport_cell_offset := Vector2i(cell_offset, cell_offset)
	var saved_rivers: Array = []
	if parsed.get("rivers", null) is Array:
		saved_rivers = parsed["rivers"].duplicate(true)
	var saved_nature: Dictionary = {}
	if parsed.get("nature", null) is Dictionary:
		saved_nature = parsed["nature"].duplicate(true)
	argent = int(parsed.get("argent", Economy.STARTING_BALANCE))
	private_argent = float(parsed.get("private_argent", 0.0))
	population = int(parsed.get("population", 0))
	population_change_progress = float(parsed.get("population_change_progress", 0.0))
	population_arrivals_recent = int(parsed.get("population_arrivals_recent", 0))
	protected_population_floor = int(parsed.get("protected_population_floor", int(floor(population * Construction.MIN_POPULATION_PROTECTED_RATIO))))
	population_departure_active = bool(parsed.get("population_departure_active", false))
	bonheur = clampi(int(parsed.get("bonheur", 100)), 0, 100)
	if not parsed.has("population_departure_active") and bonheur < 60:
		population_departure_active = true
		protected_population_floor = int(floor(population * Construction.MIN_POPULATION_PROTECTED_RATIO))
	level = int(parsed.get("level", 1))
	xp = int(parsed.get("xp", 0))
	total_collected = int(parsed.get("total_collected", 0))
	if parsed.get("fiscal", null) is Dictionary:
		fiscal_system.from_dict(parsed["fiscal"])
	else:
		fiscal_system.reset()
	azimuth = float(parsed.get("azimuth", 0.0))
	elevation = float(parsed.get("elevation", deg_to_rad(45.0)))
	cam_dist = clampf(float(parsed.get("cam_dist", 184.0)), MIN_CAM_DIST, MAX_CAM_DIST)
	pivot.position = Vector3(float(parsed.get("pivot_x", 0.0)), 0, float(parsed.get("pivot_z", 0.0)))
	_clamp_pivot()
	_release_building_nodes()
	for river in rivers.values():
		var old_river_node: Node3D = river.get("node", null)
		if old_river_node != null and is_instance_valid(old_river_node):
			old_river_node.queue_free()
	island.clear_manual_rivers()
	rivers.clear()
	river_cells.clear()
	occupied.clear()
	cell_to_primary.clear()
	_restore_rivers(saved_rivers, cell_offset)
	if not saved_nature.is_empty():
		island.apply_nature_state(saved_nature)
	schools = 0
	enterprises = 0
	var skipped_outside := 0
	var relocated_count := 0
	for entry in parsed.get("buildings", []):
		var cell := Vector2i(int(entry["x"]) + cell_offset, int(entry["y"]) + cell_offset)
		var kind: String = entry["type"]
		if not DEFS.has(kind):
			continue
		var def: Dictionary = DEFS[kind]
		var transport_id := str(entry.get("transport_id", ""))
		if transport_id.is_empty() and map_migrated and parsed.get("transport", null) is Dictionary:
			transport_id = _saved_transport_id_for_entry(entry, def, parsed["transport"])
		var default_owner := "private" if Commercial.is_commercial(def) and commercial_accounts_migrated else "municipal"
		var revenue_owner := str(entry.get("revenue_owner", default_owner))
		if not Commercial.is_commercial(def):
			revenue_owner = "municipal"
		var saved_private_expenses := float(entry.get("pending_private_expenses", 0.0))
		if not entry.has("pending_private_expenses") and revenue_owner == "private":
			saved_private_expenses = float(entry.get("pending_goods_cost", 0.0))
		var pending_fiscal_tax := maxi(0, int(entry.get("pending_fiscal_tax", 0)))
		var pending_fiscal_category := str(entry.get("pending_fiscal_category", ""))
		if not FiscalSystem.CATEGORIES.has(pending_fiscal_category):
			pending_fiscal_tax = 0
			pending_fiscal_category = ""
		var resource_supplied: Dictionary = {}
		var resource_imported_supplied: Dictionary = {}
		if entry.get("resource_supplied", null) is Dictionary:
			resource_supplied = entry["resource_supplied"].duplicate(true)
		if entry.get("resource_imported_supplied", null) is Dictionary:
			resource_imported_supplied = entry["resource_imported_supplied"].duplicate(true)
		var lvl := int(entry.get("level", 1))
		var rotation := int(entry.get("rotation", 0))
		var cells := _building_cells(cell, def, rotation)
		var inside_map := true
		for c in cells:
			if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS:
				inside_map = false
				break
		if not inside_map:
			if str(def.get("transport_role", "")).is_empty():
				skipped_outside += 1
				continue
			var transport_origin := Vector2i(clampi(cell.x, 0, MAP_CELLS - 1), clampi(cell.y, 0, MAP_CELLS - 1))
			var available_transport_cell := _find_available_load_cell(transport_origin, def, rotation, kind)
			if available_transport_cell.x < 0:
				skipped_outside += 1
				continue
			cell = available_transport_cell
			cells = _building_cells(cell, def, rotation)
			relocated_count += 1
		var has_overlap := not _load_cells_are_free(cell, def, rotation, kind)
		if has_overlap:
			var available_cell := _find_available_load_cell(cell, def, rotation, kind)
			if available_cell.x < 0:
				skipped_outside += 1
				continue
			cell = available_cell
			cells = _building_cells(cell, def, rotation)
			relocated_count += 1
		var bridge := _is_traffic_road_type(kind) and _road_crosses_river(cell, def, rotation)
		var node := city_graphics.make_bridge("straight", kind) if bridge else make_building(kind, lvl)
		var center := _building_center(cell, def, rotation)
		var h: float = island.terrain_height_at(center.x, center.z)
		node.position = Vector3(center.x, maxf(h, 1.0) if bridge else h, center.z)
		node.rotation.y = deg_to_rad(rotation)
		_apply_building_scale(node, kind, def, lvl, rotation)
		add_child(node)
		for c in cells:
			occupied[c] = true
			cell_to_primary[c] = cell
		var b := {
			"type": kind,
			"transport_id": transport_id,
			"node": node,
			"progress": float(entry.get("progress", 0.0)),
			"pending": int(entry.get("pending", 0)),
			"pending_goods_cost": float(entry.get("pending_goods_cost", 0.0)),
			"pending_private_expenses": saved_private_expenses,
			"pending_fiscal_tax": pending_fiscal_tax,
			"pending_fiscal_category": pending_fiscal_category,
			"resource_supplied": resource_supplied,
			"resource_imported_supplied": resource_imported_supplied,
			"resource_supply_recorded": bool(entry.get("resource_supply_recorded", revenue_owner == "private")),
			"revenue_owner": revenue_owner,
			"coin": null,
			"level": lvl,
			"rotation": rotation,
			"auto_rotation": bool(entry.get("auto_rotation", true)),
			"bridge": bridge,
			"construction_start": float(entry.get("construction_start", 0.0)),
			"construction_duration": float(entry.get("construction_duration", 0.0)),
			"construction_complete": bool(entry.get("construction_complete", true)),
			"construction_notified": bool(entry.get("construction_notified", true))
		}
		buildings[cell] = b
		_set_construction_site_visual(b, not bool(b["construction_complete"]) and float(b["construction_duration"]) > 0.0)
		if int(entry.get("pending", 0)) > 0:
			_ensure_coin(b)
			if b["coin"] != null:
				b["coin"].visible = true
		if def["cat"] == "entreprise":
			enterprises += 1
		if kind == "ecole":
			schools += 1
	_mark_buildings_changed()
	if skipped_outside > 0:
		var backup_path := SAVE_PATH + ".avant-250.json"
		var backup_saved := FileAccess.file_exists(backup_path)
		if not backup_saved:
			var backup := FileAccess.open(backup_path, FileAccess.WRITE)
			if backup != null:
				backup.store_string(text)
				backup.close()
				backup_saved = true
		var warning := "Carte %d×%d : %d batiment(s) hors carte non charges." % [MAP_CELLS, MAP_CELLS, skipped_outside]
		if backup_saved:
			warning += " Sauvegarde originale conservee."
		_message(warning)
	if relocated_count > 0:
		_message("%d batiment(s) repositionne(s) pour liberer les nouvelles emprises." % relocated_count)
	_refresh_road_network()
	if not map_migrated:
		_traffic_from_dict(parsed.get("traffic", []))
	var done: Dictionary = parsed.get("objectives_done", {})
	for obj in objectives:
		obj["done"] = bool(done.get(obj["id"], false))
	_update_camera()
	_refresh_unlocks()
	_select_tool("explorer")
	_sync_population_to_capacity()
	if parsed.has("utilities") and parsed["utilities"] is Dictionary:
		utility_services.from_dict(parsed["utilities"])
	else:
		utility_services.reset()
	_apply_offline_construction_time(parsed)
	_update_constructions(false)
	if legacy_migration:
		if not had_saved_balance:
			argent = Economy.migrate_legacy_balance(buildings, DEFS, true)
		utility_services.migrate_legacy_money(utility_services.calculate_report(buildings, DEFS, population, level))
	utilities_animation_enabled = bool(parsed.get("utilities_animation_enabled", true))
	performance_profile = str(parsed.get("performance_profile", "balanced"))
	performance_fps_mode = str(parsed.get("performance_fps_mode", "auto"))
	_apply_performance_profile()
	if parsed.get("tutorial", null) is Dictionary:
		tutorial_active = bool(parsed["tutorial"].get("active", false))
		tutorial_step = int(parsed["tutorial"].get("step", 0))
		tutorial_flags = parsed["tutorial"].get("flags", {}).duplicate(true)
	last_population_game_minute = float(utility_services.day - 1) * Utilities.DAY_MINUTES + utility_services.minute
	_update_utility_services(0.0)
	if parsed.has("exchange") and parsed["exchange"] is Dictionary:
		exchange_system.from_dict(parsed["exchange"])
	else:
		exchange_system.reset()
	if parsed.has("transport") and parsed["transport"] is Dictionary:
		transport_system.from_dict(parsed["transport"], transport_cell_offset)
	else:
		transport_system.reset()
	transport_last_day = utility_services.day
	transport_routes_dirty = true
	_transport_sync(true)
	_update_stats()


func _setup_objectives() -> void:
	objectives = [
		{"id": "first_home", "text": "Construis ta premiere habitation", "type": "housing_count", "target": 1, "reward_argent": 50000, "reward_xp": 10, "done": false},
		{"id": "pop10", "text": "Accueille 10 habitants", "type": "population", "target": 10, "reward_argent": 100000, "reward_xp": 20, "done": false},
		{"id": "shops3", "text": "Construis 3 commerces de proximite", "type": "proximite_count", "target": 3, "reward_argent": 75000, "reward_xp": 15, "done": false},
		{"id": "level5", "text": "Atteins le niveau 5", "type": "level", "target": 5, "reward_argent": 150000, "reward_xp": 25, "done": false},
		{"id": "collect500", "text": "Collecte 500 000 W au total", "type": "total_collected", "target": 500000, "reward_argent": 125000, "reward_xp": 20, "done": false}
	]


func _objectives_done_states() -> Dictionary:
	var done := {}
	for obj in objectives:
		done[obj["id"]] = obj["done"]
	return done


func _objective_progress(obj: Dictionary) -> int:
	var n := 0
	match obj["type"]:
		"housing_count":
			for cell in buildings:
				if DEFS[buildings[cell]["type"]]["cat"] == "habitation":
					n += 1
		"proximite_count":
			for cell in buildings:
				if DEFS[buildings[cell]["type"]]["cat"] == "proximite":
					n += 1
		"population":
			n = population
		"level":
			n = level
		"total_collected":
			n = total_collected
	return n


func _check_objectives() -> void:
	for obj in objectives:
		if obj["done"]:
			continue
		if _objective_progress(obj) >= int(obj["target"]):
			obj["done"] = true
			argent += int(obj["reward_argent"])
			_message("Objectif termine : %s  (+%s, +%d XP)" % [obj["text"], Economy.format_money(int(obj["reward_argent"])), obj["reward_xp"]])
			add_xp(int(obj["reward_xp"]))
	_update_objective_label()


func _update_objective_label() -> void:
	var text := "Tous les objectifs sont termines ! Bravo !"
	var has_pending_objective := false
	for obj in objectives:
		if not obj["done"]:
			has_pending_objective = true
			text = "Objectif : %s (%d/%d)" % [obj["text"], _objective_progress(obj), int(obj["target"])]
			break
	if obj_label != null:
		obj_label.text = text if has_pending_objective else ""
		obj_label.visible = has_pending_objective and not text.strip_edges().is_empty()
	if text != last_objective_text:
		last_objective_text = text
		_push_notification(text, 5.0)


func _bus_at_screen(screen_pos: Vector2) -> String:
	if camera == null:
		return ""
	var best := 70.0
	var result := ""
	for agent in traffic_agents:
		if not bool(agent.get("is_bus", false)):
			continue
		var node: Node3D = agent.get("node", null)
		if node == null or not is_instance_valid(node) or not node.visible or camera.is_position_behind(node.global_position):
			continue
		var distance := camera.unproject_position(node.global_position).distance_to(screen_pos)
		if distance < best:
			best = distance
			result = str(agent.get("bus_id", ""))
	for node in transport_parked_nodes.values():
		if node == null or not is_instance_valid(node) or not node.visible or camera.is_position_behind(node.global_position):
			continue
		var distance := camera.unproject_position(node.global_position).distance_to(screen_pos)
		if distance < best:
			best = distance
			result = str(node.get_meta("bus_id", ""))
	return result


func _building_at_screen(screen_pos: Vector2, _radius: float = 80.0, check_terrain: bool = true) -> Variant:
	if camera == null:
		return null
	var ray_origin := camera.project_ray_origin(screen_pos)
	var ray_direction := camera.project_ray_normal(screen_pos).normalized()
	var terrain_distance := INF
	if check_terrain and island != null:
		var terrain_hit = island.screen_to_terrain(screen_pos, camera)
		if terrain_hit != null:
			terrain_distance = ray_origin.distance_to(terrain_hit)
	var best_distance := INF
	var result = null
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var hit_distance := _pick_building_distance(b, ray_origin, ray_direction)
		if hit_distance < 0.0 or hit_distance > terrain_distance + 0.05:
			continue
		if hit_distance < best_distance:
			best_distance = hit_distance
			result = cell
	return result


func _pick_building_distance(b: Dictionary, ray_origin: Vector3, ray_direction: Vector3) -> float:
	var node: Node3D = b["node"]
	if node == null or not is_instance_valid(node) or not node.visible:
		return -1.0
	if node.has_meta("pick_aabb"):
		var box: AABB = node.get_meta("pick_aabb")
		var inverse := node.global_transform.affine_inverse()
		var local_origin := inverse * ray_origin
		var local_direction := inverse.basis * ray_direction
		var distance := _ray_aabb_distance(local_origin, local_direction, box)
		if distance < 0.0:
			return -1.0
		var world_hit := node.global_transform * (local_origin + local_direction * distance)
		return ray_origin.distance_to(world_hit)
	return _ray_aabb_distance(ray_origin, ray_direction, _fallback_building_aabb(b))


func _fallback_building_aabb(b: Dictionary) -> AABB:
	var node: Node3D = b["node"]
	var kind: String = b["type"]
	if not DEFS.has(kind):
		return AABB(node.global_position - Vector3.ONE, Vector3(2, 2, 2))
	var def: Dictionary = DEFS[kind]
	var dimensions := _rotated_sizes(def, int(b.get("rotation", 0)))
	var width := float(dimensions.x) * BUILD_CELL
	var depth := float(dimensions.y) * BUILD_CELL
	if kind == "chemin" or kind == "trottoir" or kind == "trottoir_2":
		width = minf(width, BUILD_CELL)
		depth = minf(depth, BUILD_CELL)
	var height := 0.6
	if not _is_road_type(kind) and kind != "trottoir" and kind != "trottoir_2":
		height = maxf(2.0, _coin_height(kind, int(b.get("level", 1))) * absf(node.scale.y) + 1.0)
	var center: Vector3 = node.global_position
	return AABB(
		Vector3(center.x - width / 2.0, center.y - 0.1, center.z - depth / 2.0),
		Vector3(width, height + 0.1, depth)
	)


func _ray_aabb_distance(origin: Vector3, direction: Vector3, box: AABB) -> float:
	var t_min := 0.0
	var t_max := 1000000.0
	var box_max := box.position + box.size
	for axis in range(3):
		var origin_axis := origin[axis]
		var direction_axis := direction[axis]
		var lower := box.position[axis]
		var upper := box_max[axis]
		if absf(direction_axis) < 0.000001:
			if origin_axis < lower or origin_axis > upper:
				return -1.0
			continue
		var t1 := (lower - origin_axis) / direction_axis
		var t2 := (upper - origin_axis) / direction_axis
		if t1 > t2:
			var temporary := t1
			t1 = t2
			t2 = temporary
		t_min = maxf(t_min, t1)
		t_max = minf(t_max, t2)
		if t_min > t_max:
			return -1.0
	if t_max < 0.0:
		return -1.0
	return maxf(t_min, 0.0)


func _restore_demolish_material(node: Node) -> void:
	if node is GeometryInstance3D:
		if node.has_meta("demolish_original_material"):
			node.material_override = node.get_meta("demolish_original_material")
			node.remove_meta("demolish_original_material")
		if node.has_meta("demolish_original_shadow"):
			node.cast_shadow = node.get_meta("demolish_original_shadow")
			node.remove_meta("demolish_original_shadow")
	for child in node.get_children():
		_restore_demolish_material(child)


func _set_demolish_material(node: Node) -> void:
	if node is GeometryInstance3D:
		if not node.has_meta("demolish_original_material"):
			node.set_meta("demolish_original_material", node.material_override)
			node.set_meta("demolish_original_shadow", node.cast_shadow)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.25, 0.20, 0.42)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		mat.emission_enabled = true
		mat.emission = Color(0.35, 0.02, 0.01)
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_set_demolish_material(child)


func _restore_demolish_hover_node() -> void:
	if demolish_hover_cell.x >= 0 and buildings.has(demolish_hover_cell):
		var node = buildings[demolish_hover_cell]["node"]
		if node != null and is_instance_valid(node):
			_restore_demolish_material(node)
	elif demolish_hover_cell.x >= 0 and rivers.has(demolish_hover_cell):
		var river_node: Node3D = rivers[demolish_hover_cell].get("node", null)
		if river_node != null and is_instance_valid(river_node):
			_restore_demolish_material(river_node)
	demolish_hover_cell = Vector2i(-1, -1)


func _clear_demolish_hover() -> void:
	_restore_demolish_hover_node()
	demolish_click_cell = Vector2i(-1, -1)
	demolish_last_pick_msec = -1000
	demolish_last_pick_position = Vector2(-1000, -1000)


func _river_primary_at_screen(screen_pos: Vector2) -> Variant:
	if island == null or camera == null:
		return null
	var hit = island.screen_to_terrain(screen_pos, camera)
	if hit == null:
		return null
	var cell := world_to_build_cell(hit)
	if river_cells.has(cell):
		return river_cells[cell]
	return null


func _update_demolish_hover(screen_pos: Vector2, force: bool = false) -> void:
	if mode != "demolish" or camera == null:
		return
	var now := Time.get_ticks_msec()
	if not force and now - demolish_last_pick_msec < 40 and screen_pos.distance_to(demolish_last_pick_position) < 6.0:
		return
	demolish_last_pick_msec = now
	demolish_last_pick_position = screen_pos
	var cell = _building_at_screen(screen_pos, 0.0, true)
	if cell == null:
		var river_primary = _river_primary_at_screen(screen_pos)
		cell = river_primary if river_primary != null else Vector2i(-1, -1)
	if cell == demolish_hover_cell:
		return
	_restore_demolish_hover_node()
	demolish_hover_cell = cell
	if demolish_hover_cell.x >= 0 and buildings.has(demolish_hover_cell):
		var node = buildings[demolish_hover_cell]["node"]
		if node != null and is_instance_valid(node):
			_set_demolish_material(node)
	elif demolish_hover_cell.x >= 0 and rivers.has(demolish_hover_cell):
		var river_node: Node3D = rivers[demolish_hover_cell].get("node", null)
		if river_node != null and is_instance_valid(river_node):
			_set_demolish_material(river_node)


func _sell_at_screen(screen_pos: Vector2) -> void:
	var cell := demolish_click_cell
	if cell.x < 0 or (not buildings.has(cell) and not rivers.has(cell)):
		_update_demolish_hover(screen_pos, true)
		cell = demolish_hover_cell
	if cell.x < 0 or (not buildings.has(cell) and not rivers.has(cell)):
		_message("Survole un objet pour le selectionner avant de cliquer.")
		return
	_clear_demolish_hover()
	if rivers.has(cell):
		_remove_river(cell)
	else:
		_sell_building(cell)
	_set_selected("Mode suppression : survole un objet puis clique pour le vendre")


func _remove_river(cell: Vector2i) -> bool:
	if not rivers.has(cell):
		return false
	if build_info_placed_mode and build_info_placed_cell == cell:
		_close_build_info()
	var river: Dictionary = rivers[cell]
	var river_cells_to_remove: Array = river.get("cells", [])
	for other_cell in buildings:
		var other: Dictionary = buildings[other_cell]
		if not bool(other.get("bridge", false)):
			continue
		var other_def: Dictionary = DEFS[other["type"]]
		var other_cells := _building_cells(other_cell, other_def, int(other.get("rotation", 0)))
		for c in river_cells_to_remove:
			if other_cells.has(c):
				_message("Supprime d'abord le pont de cette rivière.")
				return false
	var node: Node3D = river.get("node", null)
	if node != null and is_instance_valid(node):
		node.queue_free()
	rivers.erase(cell)
	var removed_points: Array = []
	for c in river_cells_to_remove:
		river_cells.erase(c)
		occupied.erase(c)
		cell_to_primary.erase(c)
		var point := build_cell_center(c)
		removed_points.append(point)
		island.set_manual_river(point.x, point.z, false, false)
	island.rebuild_terrain_at_points(removed_points)
	_refresh_river_visuals()
	_refresh_road_network()
	_reconcile_traffic_with_roads()
	transport_routes_dirty = true
	_transport_sync(true)
	_message("Rivière supprimée.")
	return true


func _sell_building(cell: Vector2i) -> void:
	if build_info_placed_mode and build_info_placed_cell == cell:
		_close_build_info()
	var b: Dictionary = buildings[cell]
	var def: Dictionary = DEFS[b["type"]]
	var invested := int(def["cost"])
	for l in range(1, int(b["level"])):
		invested += Economy.upgrade_cost(def, l)
	var refund := int(invested * 0.5)
	argent += refund
	var kind: String = b["type"]
	if b["coin"] != null:
		b["coin"].queue_free()
	b["node"].queue_free()
	var rotation := int(b.get("rotation", 0))
	var cells := _building_cells(cell, def, rotation)
	for c in cells:
		if bool(b.get("bridge", false)) and river_cells.has(c):
			occupied[c] = true
			cell_to_primary[c] = river_cells[c]
		else:
			occupied.erase(c)
			cell_to_primary.erase(c)
	buildings.erase(cell)
	_mark_buildings_changed()
	if def["cat"] == "habitation":
		_sync_population_to_capacity()
	if def["cat"] == "entreprise":
		enterprises -= 1
	if kind == "ecole":
		schools -= 1
	if _is_road_type(kind):
		_refresh_road_network()
		_reconcile_traffic_with_roads()
	if def.get("transport_role", "") != "" or _is_road_type(kind):
		transport_routes_dirty = true
		_transport_sync(true)
	_message("%s vendue : +%s" % [building_display_name(kind, int(b["level"])), Economy.format_money(refund)])


func _close_info() -> void:
	info_panel.visible = false


func _building_income(b: Dictionary, cell: Vector2i = Vector2i(-1, -1)) -> int:
	var def: Dictionary = DEFS[b["type"]]
	if def.get("population_tax", false):
		return fiscal_system.residential_tax(population)
	if def.get("collective_residence", false):
		return int(Utilities.housing_residents_for_cell(buildings, DEFS, cell, population) * POP_TAX_PER_HABITANT)
	if Commercial.is_commercial(def):
		var result := Commercial.evaluate_building(str(b["type"]), def, b, cell, buildings, DEFS, population, bonheur, level, utility_services, false, _current_game_minute())
		return int(result["revenue"])
	return int(def["income"]) * int(b["level"])


func _building_income_next(b: Dictionary, cell: Vector2i = Vector2i(-1, -1)) -> int:
	var def: Dictionary = DEFS[b["type"]]
	if def.get("population_tax", false):
		return fiscal_system.residential_tax(population)
	if def.get("collective_residence", false):
		var next_buildings := buildings.duplicate(true)
		var next_residence := b.duplicate(true)
		next_residence["level"] = int(b["level"]) + 1
		next_buildings[cell] = next_residence
		return int(Utilities.housing_residents_for_cell(next_buildings, DEFS, cell, population) * POP_TAX_PER_HABITANT)
	if Commercial.is_commercial(def):
		var next_building := b.duplicate(true)
		next_building["level"] = int(b["level"]) + 1
		var result := Commercial.evaluate_building(str(b["type"]), def, next_building, cell, buildings, DEFS, population, bonheur, level, utility_services, false, _current_game_minute())
		return int(result["revenue"])
	return int(def["income"]) * (int(b["level"]) + 1)


func _open_building_info(cell: Vector2i) -> void:
	var b: Dictionary = buildings[cell]
	var def: Dictionary = DEFS[b["type"]]
	info_cell = cell
	if b["type"] == "mairie":
		_open_public_services_info()
		return
	info_rotate_button.visible = true
	info_move_button.visible = not _is_road_type(b["type"])
	info_title.text = building_display_name(b["type"], int(b["level"]))
	info_level.visible = true
	info_cost.visible = true
	info_income.visible = true
	info_next.visible = true
	info_countdown.visible = false
	services_box.visible = false
	if info_charges != null:
		info_charges.visible = false
	if construction_progress_bar != null:
		construction_progress_bar.visible = false
	if not Construction.is_operational(b, _current_game_minute()):
		info_level.text = "EN CONSTRUCTION"
		info_cost.text = "Durée totale : %s" % Construction.format_minutes(float(def.get("construction_minutes", 0.0)))
		info_income.text = "Aucun service, ressource ou revenu avant la fin des travaux"
		info_next.text = "Avancement : %.0f %%" % (Construction.progress_ratio(b, _current_game_minute()) * 100.0)
		info_countdown.visible = true
		upgrade_button.visible = false
		_update_construction_progress(b)
		_update_countdown_label(b)
		info_panel.visible = true
		return
	var productive: bool = def["time"] > 0.0
	if def.get("collective_residence", false):
		var residents := Utilities.housing_residents_for_cell(buildings, DEFS, cell, population)
		var maximum := int(def.get("capacity", 0))
		info_level.text = "%d étages - %d appartements" % [int(def.get("floors", 0)), int(def.get("apartments", 0))]
		info_cost.text = "Capacité maximale : %d habitants" % maximum
		info_income.text = "Habitants installés : %d / %d (%.0f %% d'occupation)" % [int(round(residents)), maximum, (residents / float(maxi(1, maximum))) * 100.0]
		info_next.text = "Revenus fiscaux proportionnels à l'occupation"
		upgrade_button.visible = false
	elif (def["cat"] == "commodites" or b["type"] == "parc") and not def.get("urban_maintenance", false):
		info_level.text = "Décoration"
		info_cost.text = "Décoration - pas de charge quotidienne"
		info_income.text = "Pas de production de revenus"
		info_next.text = ""
		upgrade_button.visible = false
	elif productive:
		var lvl := int(b["level"])
		if def["cat"] == "habitation":
			info_level.text = "Niveau %d / 10 - %s - %d habitants" % [lvl, def["name"], _housing_population(lvl)]
		else:
			info_level.text = "Niveau %d / 10 - %s" % [lvl, def["name"]]
		info_income.text = "Recette %s : %s / cycle (%d s)" % ["de référence" if bool(def.get("random", false)) else "actuelle", Economy.format_money(_building_income(b, info_cell)), int(def["time"])]
		info_countdown.visible = true
		_update_countdown_label(b)
		if def["random"]:
			info_income.text += " (profit aléatoire)"
		if lvl < 10:
			var cost := Economy.upgrade_cost(def, lvl)
			info_cost.text = "Coût prochain niveau : %s" % Economy.format_money(cost)
			info_next.text = "Recette niveau %d : %s / cycle" % [lvl + 1, Economy.format_money(_building_income_next(b, info_cell))]
			upgrade_button.visible = true
			upgrade_button.text = "Améliorer (%s)" % Economy.format_money(cost)
			upgrade_button.disabled = argent < cost
		else:
			info_cost.text = "Niveau maximum atteint"
			info_next.text = ""
			upgrade_button.visible = false
	elif def.get("utility", false):
		info_level.text = "Infrastructure urbaine"
		info_cost.text = "Entretien : %s/jour" % Economy.format_exact(float(Utilities.cost_for_building(b["type"], def)["maintenance"]))
		info_income.text = "Production / approvisionnement : %.1f %s/jour" % [float(def.get("production", 0.0)) + float(def.get("supply", 0.0)), Utilities.RESOURCE_UNITS[def["group"]]]
		info_next.text = "Stock : %.1f %s" % [float(def.get("storage", 0.0)), Utilities.RESOURCE_UNITS[def["group"]]]
		upgrade_button.visible = false
	else:
		info_level.text = "Service public"
		info_cost.text = "Amélioration non disponible"
		info_income.text = "Pas de production de revenus"
		info_next.text = ""
		upgrade_button.visible = false
	_update_building_charges_info(b, def)
	info_panel.visible = true


func _update_building_charges_info(b: Dictionary, def: Dictionary) -> void:
	if info_charges == null:
		return
	var kind: String = b["type"]
	var cost: Dictionary = Utilities.cost_for_building(kind, def)
	var residents := Utilities.housing_residents_for_cell(buildings, DEFS, info_cell, population)
	var use: Dictionary = Utilities.building_consumption(kind, def, int(b.get("level", 1)), residents, level >= Utilities.GAS_LEVEL)
	var has_cost := float(cost["total"]) > 0.0
	if not has_cost and use.is_empty():
		info_charges.visible = false
		return
	var lines: Array[String] = []
	if has_cost:
		lines.append("Charges journalières : %s/jour" % Economy.format_exact(float(cost["total"])))
		lines.append("Fonctionnement : %s - Entretien : %s" % [Economy.format_exact(float(cost["operating"])), Economy.format_exact(float(cost["maintenance"]))])
		lines.append("Personnel : %s - Équipements : %s" % [Economy.format_exact(float(cost["personnel"])), Economy.format_exact(float(cost["equipment"]))])
	if not use.is_empty():
		lines.append("Consommation quotidienne :")
		for resource in Utilities.RESOURCE_KEYS:
			if use.has(resource):
				lines.append("• %s : %.2f %s/jour" % [Utilities.RESOURCE_NAMES[resource], float(use[resource]), Utilities.RESOURCE_UNITS[resource]])
	if Commercial.is_commercial(def):
		var commercial_result := Commercial.evaluate_building(kind, def, b, info_cell, buildings, DEFS, population, bonheur, level, utility_services, false, _current_game_minute())
		lines.append("Clients estimés : %.1f / cycle" % float(commercial_result["customers"]))
		lines.append("Chiffre d'affaires : %s / cycle" % Economy.format_exact(float(commercial_result["revenue"])))
		lines.append("Coût des marchandises : %s / cycle" % Economy.format_exact(float(commercial_result["goods_cost"])))
		lines.append("Bénéfice net estimé (avant impôt) : %s / cycle" % Economy.format_exact(float(commercial_result["net_cycle"])))
	info_charges.text = "\n".join(lines)
	info_charges.visible = not lines.is_empty()


func _update_countdown_label(b: Dictionary) -> void:
	if info_countdown == null or not info_countdown.visible:
		return
	if not buildings.has(info_cell):
		return
	var def: Dictionary = DEFS[b["type"]]
	if not Construction.is_operational(b, _current_game_minute()):
		var remaining_game_minutes := Construction.remaining_minutes(b, _current_game_minute())
		var total_seconds := int(ceil(remaining_game_minutes * 60.0))
		var construction_minutes := total_seconds / 60
		var construction_seconds := total_seconds % 60
		info_countdown.text = "%d min %02d s" % [construction_minutes, construction_seconds]
		return
	var cycle_time: float = def["time"]
	if cycle_time <= 0.0:
		info_countdown.visible = false
		return
	var remaining: float = cycle_time - float(b["progress"])
	if remaining < 0.0:
		remaining = 0.0
	var mins := int(remaining) / 60
	var secs := int(remaining) % 60
	if mins > 0:
		info_countdown.text = "%d min %02d s" % [mins, secs]
	else:
		info_countdown.text = "%d s" % secs


func _open_public_services_info() -> void:
	info_title.text = "Mairie - Tableau de bord municipal"
	info_level.visible = false
	info_cost.visible = false
	info_income.visible = false
	info_next.visible = false
	var mairie_level := int(buildings[info_cell]["level"])
	if mairie_level < 10:
		var upgrade_cost := Economy.upgrade_cost(DEFS["mairie"], mairie_level)
		upgrade_button.visible = true
		upgrade_button.text = "Améliorer (%s)" % Economy.format_money(upgrade_cost)
		upgrade_button.disabled = argent < upgrade_cost
	else:
		upgrade_button.visible = false
	info_rotate_button.visible = true
	info_move_button.visible = true
	info_countdown.visible = false
	if construction_progress_bar != null:
		construction_progress_bar.visible = false
	services_box.visible = true
	for child in services_box.get_children():
		services_box.remove_child(child)
		child.queue_free()
	var tabs := GridContainer.new()
	tabs.columns = 3
	tabs.add_theme_constant_override("separation", 5)
	services_box.add_child(tabs)
	for tab in [["overview", "VUE GÉNÉRALE"], ["services", "SERVICES PUBLICS"], ["population", "POPULATION"], ["commerces", "COMMERCES"], ["fiscal", "FISCALITÉ"], ["finances", "FINANCES MUNICIPALES"]]:
		var button := _make_tool_button(str(tab[1]), 15)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_mairie_tab.bind(str(tab[0])))
		tabs.add_child(button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	services_box.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	scroll.add_child(content)
	var report: Dictionary = utility_services.calculate_report(buildings, DEFS, population, level)
	if mairie_tab == "services":
		_mairie_services_content(content, report)
	elif mairie_tab == "population":
		_mairie_population_content(content)
	elif mairie_tab == "commerces":
		_mairie_commerces_content(content)
	elif mairie_tab == "fiscal":
		_mairie_fiscal_content(content)
	elif mairie_tab == "finances":
		_mairie_finances_content(content, report)
	else:
		_mairie_overview_content(content, report)
	info_panel.visible = true


func _set_mairie_tab(tab: String) -> void:
	mairie_tab = tab
	if info_cell.x >= 0 and buildings.has(info_cell) and buildings[info_cell]["type"] == "mairie":
		_open_public_services_info()


func _mairie_label(content: VBoxContainer, text: String, color: Color = Color.BLACK) -> void:
	var label := _make_label(17)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	content.add_child(label)


func _mairie_overview_content(content: VBoxContainer, report: Dictionary) -> void:
	var residences := 0
	var homes := 0
	var shops := 0
	var total_buildings := buildings.size()
	for cell in buildings:
		var def: Dictionary = DEFS[buildings[cell]["type"]]
		if def.get("collective_residence", false):
			residences += 1
		elif def["cat"] == "habitation":
			homes += 1
		elif def["cat"] in ["proximite", "commercial"]:
			shops += 1
	_mairie_label(content, "Population : %d habitants - %d logements - %d résidences - %d commerces" % [population, homes, residences, shops])
	_mairie_label(content, "Bonheur : %d %% - %s - Niveau %d - %d bâtiments" % [bonheur, _happiness_state(), level, total_buildings])
	var insufficient := 0
	var deficits := 0
	for category in Utilities.SERVICE_CATEGORIES:
		var coverage: Dictionary = report["coverage"][category]
		if not bool(coverage["active"]):
			continue
		if float(coverage["ratio"]) < 1.0:
			insufficient += 1
		if float(coverage["deficit"]) > 0.01:
			deficits += 1
	var municipal_state := "Ville en bon état"
	if insufficient > 0 or deficits > 0:
		municipal_state = "Ville sous surveillance"
	if insufficient >= 3 or deficits >= 3:
		municipal_state = "Ville en difficulté"
	_mairie_label(content, municipal_state, Color(0.20, 0.65, 0.25) if municipal_state == "Ville en bon état" else Color(0.85, 0.35, 0.12))
	_mairie_label(content, "Services insuffisants : %d - Ressources en déficit : %d" % [insufficient, deficits])
	_mairie_label(content, "Charges journalières des services publics : %s" % Economy.format_exact(float(report["total_daily_cost"])))
	_mairie_label(content, "Population satisfaite : %d %% - Évolution : %s" % [int(clampf(float(bonheur), 0.0, 100.0)), "stable" if bonheur >= 60 else "départs progressifs"])


func _mairie_services_content(content: VBoxContainer, report: Dictionary) -> void:
	for category in Utilities.SERVICE_CATEGORIES:
		var coverage: Dictionary = report["coverage"][category]
		if not bool(coverage["active"]):
			continue
		var bucket: Dictionary = report["costs"][category]
		var ratio := float(coverage["ratio"])
		var color := Color(0.20, 0.65, 0.25)
		if ratio < 1.0:
			color = Color(0.90, 0.55, 0.10) if ratio >= 0.75 else Color(0.85, 0.15, 0.15)
		_mairie_label(content, "%s - %.0f %% - %d bâtiment(s)" % [Utilities.SERVICE_NAMES[category], ratio * 100.0, int(bucket["count"])], color)
		var gauge := ProgressBar.new()
		gauge.max_value = 100.0
		gauge.value = minf(100.0, ratio * 100.0)
		gauge.show_percentage = false
		gauge.custom_minimum_size = Vector2(0, 16)
		var fill := StyleBoxFlat.new()
		fill.bg_color = color
		gauge.add_theme_stylebox_override("fill", fill)
		content.add_child(gauge)
		if category in Utilities.RESOURCE_KEYS:
			_mairie_label(content, "Production %.2f / consommation %.2f %s - capacité %.2f - déficit %.2f %s" % [float(report["production"][category]), float(report["consumption"][category]), Utilities.RESOURCE_UNITS[category], utility_services.effective_supply(report, category), float(coverage["deficit"]), Utilities.SERVICE_UNITS[category]])
			_mairie_label(content, "Stock %.2f %s - Coût journalier %s" % [float(report["storage"][category]), Utilities.RESOURCE_UNITS[category], Economy.format_exact(float(bucket["total"]))])
		else:
			_mairie_label(content, "Couverture %s / %s %s - déficit %s %s" % [_format_service_quantity(float(coverage["capacity"])), _format_service_quantity(float(coverage["need"])), coverage["unit"], _format_service_quantity(float(coverage["deficit"])), coverage["unit"]])
			_mairie_label(content, "Population couverte : %d - non couverte : %d" % [int(float(coverage["capacity"])), int(float(coverage["deficit"]))])
			_mairie_label(content, "Coût journalier : %s" % Economy.format_exact(float(bucket["total"])))
		if float(coverage["deficit"]) > 0.01:
			_mairie_label(content, Utilities.recommendation_for_service(report, category, level, DEFS), Color(0.85, 0.15, 0.15))


func _mairie_population_content(content: VBoxContainer) -> void:
	var residences := 0
	var homes := 0
	for cell in buildings:
		var def: Dictionary = DEFS[buildings[cell]["type"]]
		if def.get("collective_residence", false):
			residences += 1
		elif def["cat"] == "habitation":
			homes += 1
	_mairie_label(content, "Habitants : %d / %d - logements : %d - résidences collectives : %d" % [population, _residential_capacity(), homes, residences])
	_mairie_label(content, "Bonheur des habitants : %d %% - %s" % [bonheur, _happiness_state()])
	_mairie_label(content, "Croissance : %s - progression : %.0f %%" % ["possible" if bonheur >= 80 else "ralentie" if bonheur >= 60 else "départs", population_change_progress * 100.0])
	_mairie_label(content, "Les résidences consomment selon leur taux d'occupation réel.")


func _mairie_commerces_content(content: VBoxContainer) -> void:
	_mairie_label(content, "GESTION ÉCONOMIQUE DES COMMERCES")
	_mairie_label(content, "Solde privé des commerces : %s - hors trésorerie municipale" % Economy.format_exact(private_argent))
	var count := 0
	var total_revenue := 0.0
	var total_expenses := 0.0
	var total_net := 0.0
	var total_clients := 0.0
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		var kind := str(b.get("type", ""))
		if not DEFS.has(kind):
			continue
		var def: Dictionary = DEFS[kind]
		if not Commercial.is_commercial(def) or not Construction.is_operational(b, _current_game_minute()):
			continue
		var result := Commercial.evaluate_building(kind, def, b, cell, buildings, DEFS, population, bonheur, level, utility_services, false, _current_game_minute())
		var private_commercial: bool = str(b.get("revenue_owner", "private")) != "municipal"
		var cycle_minutes := maxf(1.0, float(result["cycle_minutes"]))
		var day_factor := 1440.0 / cycle_minutes
		var revenue_daily := float(result["daily_revenue"])
		var goods_daily := float(result["goods_cost"]) * day_factor
		var chargeable_resource_daily := float(result["local_resource_daily"]) if private_commercial else float(result["resource_daily"])
		var expenses_daily := goods_daily + float(result["fixed_daily"]) + chargeable_resource_daily
		var net_daily := float(result["daily_net"])
		var clients_daily := float(result["customers"]) * day_factor
		total_revenue += revenue_daily
		total_expenses += expenses_daily
		total_net += net_daily
		total_clients += clients_daily
		count += 1
		_mairie_label(content, "[b]%s - niveau %d[/b]" % [building_display_name(kind, int(b.get("level", 1))), int(b.get("level", 1))])
		_mairie_label(content, "Compte : %s" % ("PRIVÉ - hors mairie" if private_commercial else "MUNICIPAL"))
		_mairie_label(content, "Clients : %.1f/jour (%.1f/cycle) - Chiffre d'affaires : %s/jour" % [clients_daily, float(result["customers"]), Economy.format_exact(revenue_daily)])
		_mairie_label(content, "Marchandises : %s/jour - Salaires : %s/jour" % [Economy.format_exact(goods_daily), Economy.format_exact(float(result["fixed_costs"]["personnel"]))])
		_mairie_label(content, "Marge brute : %s/jour - Marge d'exploitation : %s/jour" % [Economy.format_exact((float(result["revenue"]) - float(result["goods_cost"])) * day_factor), Economy.format_exact(float(result["operating_margin_cycle"]) * day_factor)])
		_mairie_label(content, "Ressources totales : %s/jour - dont locales : %s/jour - dont importées : %s/jour" % [Economy.format_exact(float(result["resource_daily"])), Economy.format_exact(float(result["local_resource_daily"])), Economy.format_exact(float(result["imported_resource_daily"]))])
		_mairie_label(content, "Autres charges : %s/jour" % Economy.format_exact(float(result["fixed_costs"]["operating"]) + float(result["fixed_costs"]["maintenance"]) + float(result["fixed_costs"]["equipment"])))
		_mairie_label(content, "Dépenses totales avant impôt : %s/jour - Bénéfice net %s (avant impôt) : %s/jour" % [Economy.format_exact(expenses_daily), "privé" if private_commercial else "municipal", Economy.format_exact(net_daily)])
		_mairie_label(content, "Rentabilité : %s - %s (avant impôt)" % ["rentable" if net_daily >= 0.0 else "déficitaire", _format_payback_hours(float(result["payback_hours_net"]))])
		if float(result["imported_resource_daily"]) > 0.01:
			var import_note := "exclues du net privé" if private_commercial else "traitement municipal legacy"
			_mairie_label(content, "Importations déjà payées (%s) : %s/jour" % [import_note, Economy.format_exact(float(result["imported_resource_daily"]))])
	if count == 0:
		_mairie_label(content, "Aucun commerce en service.")
	else:
		_mairie_label(content, "[b]TOTAL %d établissement(s)[/b]" % count)
		_mairie_label(content, "Clients : %.1f/jour - Chiffre d'affaires : %s/jour" % [total_clients, Economy.format_exact(total_revenue)])
		_mairie_label(content, "Dépenses avant impôt : %s/jour - Bénéfice net (avant impôt) : %s/jour" % [Economy.format_exact(total_expenses), Economy.format_exact(total_net)])


func _change_fiscal_rate(category: String, delta: float) -> void:
	if not fiscal_system.is_category(category):
		return
	var previous := fiscal_system.rate(category)
	if not fiscal_system.set_rate(category, previous + delta):
		return
	save_game()
	_update_stats()
	_message("Taxe %s : %.1f %%" % [FiscalSystem.LABELS[category], fiscal_system.rate(category)])
	if info_panel != null and info_panel.visible and info_cell.x >= 0 and buildings.has(info_cell) and buildings[info_cell]["type"] == "mairie":
		_open_public_services_info()


func _mairie_fiscal_content(content: VBoxContainer) -> void:
	_mairie_label(content, "FISCALITÉ MUNICIPALE")
	_mairie_label(content, "Les taux s'appliquent au prochain cycle produit. Les recettes déjà en attente conservent leur montant et ne sont pas recalculées.")
	var bases := _fiscal_tax_bases()
	var pending := _fiscal_pending_totals()
	for category in FiscalSystem.CATEGORIES:
		var current_rate := fiscal_system.rate(category)
		var base := float(bases[category])
		var estimated := fiscal_system.tax_for(category, base)
		var higher_rate := minf(float(FiscalSystem.MAX_RATES[category]), current_rate + FiscalSystem.RATE_STEP)
		var lower_rate := maxf(float(FiscalSystem.MIN_RATES[category]), current_rate - FiscalSystem.RATE_STEP)
		var higher_estimate := fiscal_system.tax_for(category, base, higher_rate)
		var lower_estimate := fiscal_system.tax_for(category, base, lower_rate)
		_mairie_label(content, "[b]Taxe %s - %.1f %%[/b]" % [FiscalSystem.LABELS[category], current_rate])
		_mairie_label(content, "Base fiscale estimée : %s / cycle - Limites : %.0f à %.0f %%" % [Economy.format_exact(base), float(FiscalSystem.MIN_RATES[category]), float(FiscalSystem.MAX_RATES[category])])
		_mairie_label(content, "Encaissé : %s - En attente : %s - Estimation au taux actuel : %s" % [Economy.format_money(int(fiscal_system.collected[category])), Economy.format_money(int(pending[category])), Economy.format_money(estimated)])
		_mairie_label(content, "Si +%.0f points : %s (%s) - Si -%.0f points : %s (%s)" % [FiscalSystem.RATE_STEP, Economy.format_money(higher_estimate), Economy.format_money(higher_estimate - estimated), FiscalSystem.RATE_STEP, Economy.format_money(lower_estimate), Economy.format_money(lower_estimate - estimated)])
		var controls := HBoxContainer.new()
		controls.add_theme_constant_override("separation", 6)
		var decrease := _make_tool_button("− %.0f pts" % FiscalSystem.RATE_STEP, 16)
		decrease.pressed.connect(_change_fiscal_rate.bind(category, -FiscalSystem.RATE_STEP))
		controls.add_child(decrease)
		var increase := _make_tool_button("+ %.0f pts" % FiscalSystem.RATE_STEP, 16)
		increase.pressed.connect(_change_fiscal_rate.bind(category, FiscalSystem.RATE_STEP))
		controls.add_child(increase)
		content.add_child(controls)
	_mairie_label(content, "Impact fiscal estimé sur le bonheur : %.1f point(s). Le bonheur existant influence ensuite la croissance résidentielle et l’activité commerciale." % fiscal_system.happiness_modifier())
	_mairie_label(content, "La taxe résidentielle porte sur la population installée ; les revenus locatifs des logements restent des autres recettes municipales.")


func _municipal_paid_expenses() -> int:
	var total := 0
	for entry in utility_services.payment_history:
		total += int(entry.get("amount", 0))
	return total


func _other_municipal_revenues() -> int:
	return maxi(0, total_collected - fiscal_system.collected_total())


func _mairie_finances_content(content: VBoxContainer, report: Dictionary) -> void:
	_mairie_label(content, "Solde municipal / trésorerie actuelle : %s" % Economy.format_money(argent))
	_mairie_label(content, "Solde privé des commerces : %s - hors mairie" % Economy.format_exact(private_argent))
	_mairie_label(content, "Recettes municipales cumulées : %s" % Economy.format_money(total_collected))
	_mairie_label(content, "Taxe résidentielle encaissée : %s" % Economy.format_money(int(fiscal_system.collected["residential"])))
	_mairie_label(content, "Taxe commerciale encaissée : %s" % Economy.format_money(int(fiscal_system.collected["commercial"])))
	_mairie_label(content, "Taxe industrielle encaissée : %s" % Economy.format_money(int(fiscal_system.collected["industrial"])))
	_mairie_label(content, "Autres recettes municipales hors taxes : %s" % Economy.format_money(_other_municipal_revenues()))
	_mairie_label(content, "Dépenses municipales payées (historique) : %s" % Economy.format_money(_municipal_paid_expenses()))
	_mairie_label(content, "Charges journalières totales estimées : %s" % Economy.format_exact(float(report["total_daily_cost"])))
	if float(report.get("other_daily_cost", 0.0)) > 0.01:
		_mairie_label(content, "Aménagement, résidences et commerces : %s" % Economy.format_exact(float(report["other_daily_cost"])))
	_mairie_label(content, "Achats interurbains aujourd'hui : %s" % Economy.format_exact(exchange_system.daily_cost(utility_services.day)))
	if float(report.get("pending_commercial_goods_cost", 0.0)) > 0.01:
		_mairie_label(content, "Marchandises en attente de facturation : %s" % Economy.format_exact(float(report["pending_commercial_goods_cost"])))
	for category in Utilities.SERVICE_CATEGORIES:
		var bucket: Dictionary = report["costs"][category]
		if bool(report["coverage"][category]["active"]):
			_mairie_label(content, "%s : %s - fonctionnement %s - entretien %s" % [Utilities.SERVICE_NAMES[category], Economy.format_exact(float(bucket["total"])), Economy.format_exact(float(bucket["operating"])), Economy.format_exact(float(bucket["maintenance"]))])
	var pending := 0
	for invoice in utility_services.invoices:
		if str(invoice.get("status", "unpaid")) != "paid":
			pending += 1
	_mairie_label(content, "Factures en attente : %d" % pending)
	var history_button := _make_tool_button("Ouvrir l'historique financier", 17)
	history_button.pressed.connect(_show_financial_history)
	content.add_child(history_button)

func _on_info_rotate_pressed() -> void:
	if info_cell.x < 0 or not buildings.has(info_cell):
		return
	var b: Dictionary = buildings[info_cell]
	var def: Dictionary = DEFS[b["type"]]
	var old_rotation := int(b.get("rotation", 0))
	var rotation := (old_rotation + 90) % 360
	var rotation_target := info_cell
	if _size_x(def) != _size_z(def):
		rotation_target = _rotated_building_cell(info_cell, def, old_rotation, rotation)
	if not _terrain_allows_building(rotation_target, def, rotation, str(b["type"])):
		_message("Rotation incompatible avec le terrain ou le littoral !")
		return
	if _size_x(def) != _size_z(def):
		var old_cell := info_cell
		var new_cell := _rotated_building_cell(old_cell, def, old_rotation, rotation)
		var old_cells := _building_cells(old_cell, def, old_rotation)
		var new_cells := _building_cells(new_cell, def, rotation)
		for c in new_cells:
			var traffic_rotation := _is_traffic_road_type(str(b["type"]))
			if c.x < 0 or c.x >= MAP_CELLS or c.y < 0 or c.y >= MAP_CELLS or (occupied.has(c) and not old_cells.has(c) and not (traffic_rotation and river_cells.has(c))):
				_message("Rotation impossible : cases libres requises !")
				return
		for c in old_cells:
			if bool(b.get("bridge", false)) and river_cells.has(c):
				occupied[c] = true
				cell_to_primary[c] = river_cells[c]
			else:
				occupied.erase(c)
				cell_to_primary.erase(c)
		buildings.erase(old_cell)
		for c in new_cells:
			occupied[c] = true
			cell_to_primary[c] = new_cell
		buildings[new_cell] = b
		info_cell = new_cell
		b["rotation"] = rotation
		b["node"].rotation.y = deg_to_rad(rotation)
		var center := _building_center(new_cell, def, rotation)
		var h: float = island.terrain_height_at(center.x, center.z)
		b["node"].position = Vector3(center.x, maxf(h, 1.0) if bool(b.get("bridge", false)) else h, center.z)
		_apply_building_scale(b["node"], b["type"], def, int(b["level"]), rotation)
		_mark_buildings_changed()
		if b["coin"] != null:
			b["coin"].position = b["node"].position + Vector3(0, _coin_height(b["type"], int(b["level"])) * b["node"].scale.y + 1.0, 0)
	else:
		b["rotation"] = rotation
		if _is_road_type(b["type"]):
			b["auto_rotation"] = false
			_refresh_road_network()
		else:
			b["node"].rotation.y = deg_to_rad(rotation)
	_message("Rotation : %d°" % rotation)
	_open_building_info(info_cell)


func _on_info_move_pressed() -> void:
	if info_cell.x < 0 or not buildings.has(info_cell):
		return
	var cell := info_cell
	info_panel.visible = false
	action_cell = cell
	_begin_item_move(cell)


func _on_upgrade_pressed() -> void:
	if info_cell.x < 0:
		return
	_upgrade_building(info_cell)
	_open_building_info(info_cell)
	_update_stats()


func _shop_count(kind: String) -> int:
	var count := 0
	for cell in buildings:
		if buildings[cell]["type"] == kind:
			count += 1
	return count


func _shop_limit_reached(kind: String) -> bool:
	return SHOP_TYPES.has(kind) and _shop_count(kind) >= MAX_SHOPS_PER_CATEGORY


func _filter_defs() -> void:
	CATEGORIES.clear()
	CATEGORIES["voirie"] = ["route", "chemin", "riviere", "trottoir", "trottoir_2", "pave"]
	CATEGORIES["habitation"] = ["petite_maison_classique"]
	for key in ARCHITECTURE_HOUSES:
		CATEGORIES["habitation"].append(key)
	CATEGORIES["residences"] = []
	CATEGORIES["amenagement"] = []
	CATEGORIES["cote"] = {"maison": [], "commerce": [], "loisir": []}
	for key in DEFS:
		if DEFS[key].get("coastal", false):
			CATEGORIES["cote"][str(DEFS[key]["coastal_group"])].append(key)
		elif DEFS[key].get("collective_residence", false):
			CATEGORIES["residences"].append(key)
		elif DEFS[key].get("content_model", false):
			CATEGORIES["amenagement"].append(key)
	CATEGORIES["proximite"] = SHOP_TYPES.duplicate()
	CATEGORIES["services_publics"] = {}
	for group in PUBLIC_SERVICE_GROUPS:
		CATEGORIES["services_publics"][group] = []
	for key in PUBLIC_SERVICE_DEFS:
		var public_def: Dictionary = PUBLIC_SERVICE_DEFS[key]
		CATEGORIES["services_publics"][public_def["group"]].append(key)
	CATEGORIES["utilities"] = {}
	for group in Utilities.UTILITY_GROUPS:
		CATEGORIES["utilities"][group] = []
	for key in Utilities.UTILITY_DEFS:
		if DEFS.has(key):
			var group: String = Utilities.UTILITY_DEFS[key]["group"]
			CATEGORIES["services_publics"][group].append(key)
			CATEGORIES["utilities"][group].append(key)
	CATEGORIES["gouvernement"] = ["mairie", "centre_echanges"]
	DEFS["centre_echanges"] = {
		"name": "Centre des échanges interurbains", "cat": "gouvernement", "menu_cat": "gouvernement",
		"cost": 0, "xp": 0, "unlock": 1, "time": 0.0, "income": 0, "random": false,
		"size": 6, "size_x": 6, "size_z": 5, "content_model": true,
		"exchange_center": true, "construction_minutes": 0.0
	}


func _is_river_tool(type: String) -> bool:
	return DEFS.has(type) and bool(DEFS[type].get("river_tool", false))


func _is_road_type(type: String) -> bool:
	return _is_voirie_type(type) and not _is_river_tool(type)


func _is_traffic_road_type(type: String) -> bool:
	return type == "route" or type == "chemin"


func _is_voirie_type(type: String) -> bool:
	return DEFS.has(type) and str(DEFS[type].get("cat", "")) == "voirie"


func _is_building_placement_mode() -> bool:
	return DEFS.has(mode) and not _is_voirie_type(mode)


func _add_content_defs() -> void:
	for row in UrbanContent.def_residences():
		var key := str(row["key"])
		DEFS[key] = {
			"name": row["name"], "cat": "habitation", "menu_cat": "residences", "cost": int(row["cost"]),
			"xp": 30 + int(row["variant"]) * 3, "unlock": int(row["unlock"]), "time": 300.0,
			"income": int(row["capacity"]) * Economy.POP_TAX_PER_HABITANT, "random": false,
			"capacity": int(row["capacity"]), "floors": int(row["floors"]), "apartments": int(row["apartments"]),
			"variant": int(row["variant"]), "size": maxi(int(row["size_x"]), int(row["size_z"])),
			"size_x": int(row["size_x"]), "size_z": int(row["size_z"]), "collective_residence": true,
			"content_model": true, "coin_h": 4.0 + float(row["floors"])
		}
	for row in UrbanContent.def_urban():
		var key := str(row["key"])
		DEFS[key] = {
			"name": row["name"], "cat": "commodites", "menu_cat": "amenagement", "cost": int(row["cost"]),
			"xp": int(row["xp"]), "unlock": int(row["unlock"]), "time": 0.0, "income": 0, "random": false,
			"size": maxi(int(row["size_x"]), int(row["size_z"])), "size_x": int(row["size_x"]), "size_z": int(row["size_z"]),
			"content_model": true, "urban_group": str(row["group"]), "urban_variant": int(row["variant"]),
			"maintenance": float(row["maintenance"]), "urban_maintenance": bool(row["urban_maintenance"])
		}
	for row in TransportContent.def_rows():
		var key := str(row["key"])
		DEFS[key] = {
			"name": row["name"], "cat": "commodites", "menu_cat": "amenagement", "cost": int(row["cost"]),
			"xp": int(row["xp"]), "unlock": int(row["unlock"]), "time": 0.0, "income": 0, "random": false,
			"size": maxi(int(row["size_x"]), int(row["size_z"])), "size_x": int(row["size_x"]), "size_z": int(row["size_z"]),
			"content_model": true, "transport_model": true, "transport_role": str(row["transport_role"]),
			"urban_group": "transport", "maintenance": float(row["maintenance"]),
			"construction_minutes": float(row["construction_minutes"]), "coin_h": 4.0
		}
		if row.has("fleet_capacity"):
			DEFS[key]["fleet_capacity"] = int(row["fleet_capacity"])


func _add_coastal_defs() -> void:
	var shop_incomes := [1800, 2200, 1600, 5000, 3500]
	var shop_cycles := [180.0, 150.0, 120.0, 300.0, 240.0]
	for row in CoastalContent.def_rows():
		var key := str(row["key"])
		var kind := str(row["kind"])
		var def := {
			"name": row["name"], "menu_cat": "cote", "coastal": true, "coastal_group": kind,
			"cost": int(row["cost"]), "xp": 20 + int(row["variant"]) * 4, "unlock": int(row["unlock"]),
			"time": 0.0, "income": 0, "random": false, "variant": int(row["variant"]),
			"size": maxi(int(row["size_x"]), int(row["size_z"])), "size_x": int(row["size_x"]), "size_z": int(row["size_z"]),
			"content_model": true, "construction_minutes": float(row["construction_minutes"])
		}
		if kind == "maison":
			def["cat"] = "habitation"
			def["collective_residence"] = true
			def["coastal_house"] = true
			def["capacity"] = int(row["capacity"])
			def["floors"] = int(row["floors"])
			def["apartments"] = int(row["floors"]) * 4
			def["time"] = 300.0
			def["income"] = int(row["capacity"]) * Economy.POP_TAX_PER_HABITANT
			def["coin_h"] = 3.0 + float(row["floors"])
		elif kind == "commerce":
			def["cat"] = "proximite"
			def["commercial"] = true
			def["time"] = shop_cycles[int(row["variant"]) - 5]
			def["income"] = shop_incomes[int(row["variant"]) - 5]
		else:
			def["cat"] = "commodites"
			def["urban_maintenance"] = true
			def["maintenance"] = maxf(10.0, float(row["cost"]) * 0.0003)
		DEFS[key] = def


func _apply_economy_config() -> void:
	for kind in DEFS:
		var def: Dictionary = DEFS[kind]
		var category := str(def.get("cat", ""))
		if Economy.PRICES.has(kind):
			def["cost"] = Economy.price_for(kind, int(def.get("cost", 0)))
		elif category == "habitation" and not def.get("coastal", false):
			def["cost"] = Economy.housing_price_for(str(def.get("hcat", "petite_maison")), str(def.get("style", "classique")), int(def.get("cost", 0)))
		if kind == "mairie":
			def["cost"] = 0
			def["unlock"] = 1
		if category in ["proximite", "commercial", "entreprise", "usine"]:
			def["income"] = Economy.income_for(def, kind)
		elif category == "habitation":
			if def.get("collective_residence", false):
				def["income"] = int(def.get("capacity", 0)) * Economy.POP_TAX_PER_HABITANT
			else:
				def["income"] = Economy.income_for(def, kind)
		if def.get("urban_maintenance", false) or def.get("collective_residence", false) or category in ["proximite", "commercial", "entreprise", "usine"]:
			var breakdown := Economy.cost_breakdown(kind, int(def["cost"]))
			var profile := Commercial.profile_for(kind, def) if Commercial.is_commercial(def) else {}
			if not profile.is_empty():
				def["resource_multiplier"] = float(profile["resource_multiplier"])
				def["gas_multiplier"] = float(profile["gas_multiplier"])
			for field in breakdown:
				var multiplier := 1.0
				if not profile.is_empty():
					if field == "personnel":
						multiplier = float(profile["wage_multiplier"])
					elif field == "maintenance":
						multiplier = float(profile["maintenance_multiplier"])
					elif field == "operating":
						multiplier = float(profile["operating_multiplier"])
				def[field] = float(breakdown[field]) * multiplier
		if Commercial.is_commercial(def):
			var reference_income := Commercial.reference_income(kind, def)
			if reference_income > 0:
				def["income"] = reference_income
		if _is_voirie_type(kind):
			def["xp"] = 0
			def["construction_minutes"] = 0.0
		else:
			def["construction_minutes"] = Construction.duration_for_def(kind, def)


func _setup_sizes() -> void:
	for kind in DEFS:
		var def: Dictionary = DEFS[kind]
		if def.get("content_model", false):
			def["size"] = maxi(_size_x(def), _size_z(def))
		elif kind == "riviere":
			def["size"] = 2
			def["size_x"] = 2
			def["size_z"] = 2
		elif kind == "route" or kind == "chemin" or kind == "pave":
			def["size"] = 2
		elif kind == "trottoir" or kind == "trottoir_2":
			def["size"] = 1
		elif def["cat"] == "commodites":
			var current: int = int(def.get("size", 1))
			def["size"] = mini(current + 1, 4)
		elif def.get("utility", false):
			def["size"] = maxi(_size_x(def), _size_z(def))
		elif def.get("public_service", false):
			def["size"] = maxi(_size_x(def), _size_z(def))
		elif kind == "parc":
			def["size"] = 3
		elif kind == "commerce" or SHOP_TYPES.has(kind):
			def["size"] = 3
			def["size_x"] = 3
			def["size_z"] = 3
		elif ARCHITECTURE_HOUSES.has(kind):
			def["size"] = 4
			def["size_x"] = 4
			def["size_z"] = 4
		elif kind == "centre_commercial":
			def["size"] = 4
		elif kind == "mairie":
			def["size"] = 8
			def["size_x"] = 8
			def["size_z"] = 7
		else:
			def["size"] = 4


func _add_utility_defs() -> void:
	for key in Utilities.UTILITY_DEFS:
		var utility_def: Dictionary = Utilities.UTILITY_DEFS[key].duplicate(true)
		utility_def["cost"] = Economy.price_for(key, int(utility_def.get("cost", 0)))
		utility_def["cat"] = "utilities"
		utility_def["utility"] = true
		utility_def["time"] = 0.0
		utility_def["income"] = 0
		utility_def["random"] = false
		utility_def["size"] = maxi(int(utility_def["size_x"]), int(utility_def["size_z"]))
		DEFS[key] = utility_def


func _add_public_service_defs() -> void:
	for key in PUBLIC_SERVICE_DEFS:
		var public_def: Dictionary = PUBLIC_SERVICE_DEFS[key]
		var footprint: int = int(public_def["size"])
		DEFS[key] = {
			"name": public_def["name"],
			"cat": "services_publics",
			"cost": Economy.price_for(key, int(public_def.get("cost", 0))),
			"xp": public_def["xp"],
			"unlock": public_def["unlock"],
			"time": 0.0,
			"income": 0,
			"random": false,
			"size": footprint,
			"size_x": footprint,
			"size_z": footprint,
			"public_service": true,
			"public_group": public_def["group"]
		}


func _add_commodite_defs() -> void:
	CATEGORIES["commodites"] = []
	for group in COMMODITE_GROUPS:
		var g: Dictionary = COMMODITE_GROUPS[group]
		var keys: Array = g["keys"]
		var names: Array = g["names"]
		for k in keys.size():
			var key: String = group + "_" + keys[k]
			DEFS[key] = {
				"name": "%s %s" % [g["label"], names[k]],
				"cat": "commodites",
				"cost": g["cost"],
				"xp": g["xp"],
				"unlock": 1,
				"time": 0.0,
				"income": 0,
				"random": false,
				"size": g["size"],
				"kind": group,
				"variant": k
			}
			CATEGORIES["commodites"].append(key)


func make_building(kind: String, building_level: int = 1) -> Node3D:
	building_level = clampi(building_level, 1, MAX_BUILDING_LEVEL)
	var dims: Dictionary = {}
	if DEFS[kind]["cat"] == "habitation" and not DEFS[kind].get("collective_residence", false):
		dims = housing_dimensions(DEFS[kind]["hcat"], building_level)
	return city_graphics.make_building(kind, DEFS[kind], building_level, dims)


func _add_housing_defs() -> void:
	CATEGORIES["habitation"] = []
	DEFS["petite_maison_classique"] = {
		"name": "Maison classique",
		"cat": "habitation",
		"cost": Economy.price_for("petite_maison_classique", 50),
		"xp": 15,
		"unlock": 1,
		"time": 300.0,
		"income": Economy.income_for({"cat": "habitation", "hcat": "petite_maison", "style": "classique"}, "petite_maison_classique"),
		"random": false,
		"capacity": HOUSE_BASE_POPULATION,
		"hcat": "petite_maison",
		"style": "classique",
		"coin_h": 2.2
	}
	CATEGORIES["habitation"].append("petite_maison_classique")
	for hcat in HOUSING_CATS:
		var base: Dictionary = HOUSING_CATS[hcat]
		for style in STYLES:
			var st: Dictionary = STYLES[style]
			var key: String = hcat + "_" + style
			DEFS[key] = {
				"name": "%s %s" % [base["name"], st["name"]],
				"cat": "habitation",
				"cost": Economy.housing_price_for(hcat, style, int(base["cost"] * st["cost_mult"])),
				"xp": base["xp"],
				"unlock": base["unlock"],
				"time": base["time"],
				"income": Economy.income_for({"cat": "habitation", "hcat": hcat, "style": style}, key),
				"random": false,
				"capacity": base["capacity"],
				"hcat": hcat,
				"style": style,
				"coin_h": base["coin_h"]
			}
			CATEGORIES["habitation"].append(key)
	for key in ARCHITECTURE_HOUSES:
		var custom: Dictionary = ARCHITECTURE_HOUSES[key]
		var base: Dictionary = HOUSING_CATS[custom["base"]]
		var style := "classique"
		if custom["architecture"] == "contemporaine":
			style = "moderne"
		elif custom["architecture"] == "bourgeoise":
			style = "luxe"
		DEFS[key] = {
			"name": custom["name"],
			"cat": "habitation",
			"cost": Economy.price_for(key, base["cost"]),
			"xp": base["xp"],
			"unlock": custom["unlock"],
			"time": base["time"],
			"income": Economy.income_for({"cat": "habitation", "hcat": custom["base"], "style": style}, key),
			"random": false,
			"capacity": base["capacity"],
			"hcat": custom["base"],
			"style": style,
			"coin_h": base["coin_h"],
			"architecture": custom["architecture"]
		}
		CATEGORIES["habitation"].append(key)


func _upgrade_at_screen(screen_pos: Vector2) -> Variant:
	var best := 50.0
	var result = null
	for cell in buildings:
		var b: Dictionary = buildings[cell]
		if DEFS[b["type"]]["time"] <= 0.0:
			continue
		var center: Vector3 = b["node"].global_position + Vector3(0, 1.2 * b["node"].scale.y, 0)
		if camera.is_position_behind(center):
			continue
		var d := camera.unproject_position(center).distance_to(screen_pos)
		if d < best:
			best = d
			result = cell
	return result


func _rebuild_housing(b: Dictionary) -> void:
	var old_node: Node3D = b["node"]
	if old_node == null or not is_instance_valid(old_node):
		return
	var def: Dictionary = DEFS[b["type"]]
	var level := int(b["level"])
	var rotation := int(b.get("rotation", 0))
	var construction_active := old_node.has_meta("construction_site_node")
	var new_node := make_building(b["type"], level)
	new_node.position = old_node.position
	new_node.rotation = old_node.rotation
	new_node.visible = old_node.visible
	_apply_building_scale(new_node, b["type"], def, level, rotation)
	var old_parent := old_node.get_parent()
	if old_parent != null:
		old_parent.remove_child(old_node)
	old_node.queue_free()
	if old_parent == null:
		add_child(new_node)
	else:
		old_parent.add_child(new_node)
	b["node"] = new_node
	if moving_original == old_node:
		moving_original = new_node
	if construction_active:
		_set_construction_site_visual(b, true)
	if b.get("coin", null) != null and is_instance_valid(b["coin"]):
		b["coin"].position = new_node.position + Vector3(0, _coin_height(b["type"], level) * new_node.scale.y + 1.0, 0)
	_mark_buildings_changed()


func _upgrade_building(cell: Vector2i) -> void:
	var b: Dictionary = buildings[cell]
	var def: Dictionary = DEFS[b["type"]]
	if b["level"] >= 10:
		_message("Ce batiment est deja au niveau maximum (10) !")
		return
	var cost := Economy.upgrade_cost(def, int(b["level"]))
	if argent < cost:
		_message("Amelioration niveau %d : %s requis !" % [b["level"] + 1, Economy.format_money(cost)])
		return
	argent -= cost
	b["level"] += 1
	if def["cat"] == "habitation" and not def.get("collective_residence", false) and not def.has("architecture"):
		_rebuild_housing(b)
	else:
		_apply_building_scale(b["node"], b["type"], def, int(b["level"]), int(b.get("rotation", 0)))
		_mark_buildings_changed()
	if def["cat"] == "habitation":
		_sync_population_to_capacity()
	if b["coin"] != null:
		b["coin"].position = b["node"].position + Vector3(0, _coin_height(b["type"], int(b["level"])) * b["node"].scale.y + 1.0, 0)
	if def.get("collective_residence", false):
		_message("%s niveau %d" % [def["name"], b["level"]])
	elif def["cat"] == "habitation":
		_message("%s niveau %d : %s ! Plus d'habitants et plus d'impots." % [def["name"], b["level"], housing_level_name(def["hcat"], int(b["level"]))])
	elif b["type"] == "mairie":
		_message("Mairie niveau %d : batiment ameliore !" % b["level"])
	else:
		_message("%s passe au niveau %d ! Revenus augmentes." % [def["name"], b["level"]])



