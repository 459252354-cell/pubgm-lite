class_name AudioPaths
extends RefCounted

const DIR_GENERATED := "res://Audio/Generated/"

# --- Assault Rifles (3 variants each) ---
const GUN_M416 := [DIR_GENERATED + "gun_m416_1.wav", DIR_GENERATED + "gun_m416_2.wav", DIR_GENERATED + "gun_m416_3.wav"]
const GUN_AKM := [DIR_GENERATED + "gun_akm_1.wav", DIR_GENERATED + "gun_akm_2.wav", DIR_GENERATED + "gun_akm_3.wav"]
const GUN_SCAR_L := [DIR_GENERATED + "gun_scar_l_1.wav", DIR_GENERATED + "gun_scar_l_2.wav", DIR_GENERATED + "gun_scar_l_3.wav"]
const GUN_M16A4 := [DIR_GENERATED + "gun_m16a4_1.wav", DIR_GENERATED + "gun_m16a4_2.wav", DIR_GENERATED + "gun_m16a4_3.wav"]
const GUN_AUG := [DIR_GENERATED + "gun_aug_1.wav", DIR_GENERATED + "gun_aug_2.wav", DIR_GENERATED + "gun_aug_3.wav"]
const GUN_GROZA := [DIR_GENERATED + "gun_groza_1.wav", DIR_GENERATED + "gun_groza_2.wav", DIR_GENERATED + "gun_groza_3.wav"]

# --- SMGs ---
const GUN_UMP45 := [DIR_GENERATED + "gun_ump45_1.wav", DIR_GENERATED + "gun_ump45_2.wav", DIR_GENERATED + "gun_ump45_3.wav"]
const GUN_VECTOR := [DIR_GENERATED + "gun_vector_1.wav", DIR_GENERATED + "gun_vector_2.wav", DIR_GENERATED + "gun_vector_3.wav"]
const GUN_UZI := [DIR_GENERATED + "gun_uzi_1.wav", DIR_GENERATED + "gun_uzi_2.wav", DIR_GENERATED + "gun_uzi_3.wav"]
const GUN_TOMMY := [DIR_GENERATED + "gun_tommy_1.wav", DIR_GENERATED + "gun_tommy_2.wav", DIR_GENERATED + "gun_tommy_3.wav"]

# --- Bolt-Action Snipers + Bolt Pulls ---
const GUN_AWM := [DIR_GENERATED + "gun_awm_1.wav", DIR_GENERATED + "gun_awm_2.wav", DIR_GENERATED + "gun_awm_3.wav"]
const BOLT_AWM := DIR_GENERATED + "bolt_awm.wav"
const GUN_KAR98K := [DIR_GENERATED + "gun_kar98k_1.wav", DIR_GENERATED + "gun_kar98k_2.wav", DIR_GENERATED + "gun_kar98k_3.wav"]
const BOLT_KAR98K := DIR_GENERATED + "bolt_kar98k.wav"
const GUN_M24 := [DIR_GENERATED + "gun_m24_1.wav", DIR_GENERATED + "gun_m24_2.wav", DIR_GENERATED + "gun_m24_3.wav"]
const BOLT_M24 := DIR_GENERATED + "bolt_m24.wav"

# --- DMRs ---
const GUN_MINI14 := [DIR_GENERATED + "gun_mini14_1.wav", DIR_GENERATED + "gun_mini14_2.wav", DIR_GENERATED + "gun_mini14_3.wav"]
const GUN_SKS := [DIR_GENERATED + "gun_sks_1.wav", DIR_GENERATED + "gun_sks_2.wav", DIR_GENERATED + "gun_sks_3.wav"]
const GUN_SLR := [DIR_GENERATED + "gun_slr_1.wav", DIR_GENERATED + "gun_slr_2.wav", DIR_GENERATED + "gun_slr_3.wav"]
const GUN_VSS := [DIR_GENERATED + "gun_vss_1.wav", DIR_GENERATED + "gun_vss_2.wav", DIR_GENERATED + "gun_vss_3.wav"]

# --- Shotguns ---
const GUN_S686 := [DIR_GENERATED + "gun_s686_1.wav", DIR_GENERATED + "gun_s686_2.wav", DIR_GENERATED + "gun_s686_3.wav"]
const GUN_S12K := [DIR_GENERATED + "gun_s12k_1.wav", DIR_GENERATED + "gun_s12k_2.wav", DIR_GENERATED + "gun_s12k_3.wav"]

# --- Pistols ---
const GUN_P92 := [DIR_GENERATED + "gun_p92_1.wav", DIR_GENERATED + "gun_p92_2.wav", DIR_GENERATED + "gun_p92_3.wav"]
const GUN_P18C := [DIR_GENERATED + "gun_p18c_1.wav", DIR_GENERATED + "gun_p18c_2.wav", DIR_GENERATED + "gun_p18c_3.wav"]
const GUN_DEAGLE := [DIR_GENERATED + "gun_deagle_1.wav", DIR_GENERATED + "gun_deagle_2.wav", DIR_GENERATED + "gun_deagle_3.wav"]
const MECH_DEAGLE_SLIDE := DIR_GENERATED + "mech_deagle_slide.wav"

# --- Suppressed Variants ---
const GUN_M416_SUP := [DIR_GENERATED + "gun_m416_sup_1.wav", DIR_GENERATED + "gun_m416_sup_2.wav", DIR_GENERATED + "gun_m416_sup_3.wav"]
const GUN_AKM_SUP := [DIR_GENERATED + "gun_akm_sup_1.wav", DIR_GENERATED + "gun_akm_sup_2.wav", DIR_GENERATED + "gun_akm_sup_3.wav"]
const GUN_KAR98K_SUP := [DIR_GENERATED + "gun_kar98k_sup_1.wav", DIR_GENERATED + "gun_kar98k_sup_2.wav", DIR_GENERATED + "gun_kar98k_sup_3.wav"]
const GUN_UMP45_SUP := [DIR_GENERATED + "gun_ump45_sup_1.wav", DIR_GENERATED + "gun_ump45_sup_2.wav", DIR_GENERATED + "gun_ump45_sup_3.wav"]

# --- Melee & Special ---
const MELEE_PAN := [DIR_GENERATED + "melee_pan_1.wav", DIR_GENERATED + "melee_pan_2.wav", DIR_GENERATED + "melee_pan_3.wav"]
const CROSSBOW_DRAW := DIR_GENERATED + "crossbow_draw.wav"
const CROSSBOW_FIRE := DIR_GENERATED + "crossbow_fire.wav"
const CROSSBOW_HIT := DIR_GENERATED + "crossbow_hit.wav"
const MELEE_SWING := DIR_GENERATED + "melee_swing.wav"
const MELEE_HIT := DIR_GENERATED + "melee_hit.wav"

# --- Common Weapon Mechanics ---
const RELOAD_MAG_OUT := DIR_GENERATED + "reload_mag_out.wav"
const RELOAD_MAG_DROP := DIR_GENERATED + "reload_mag_drop.wav"
const RELOAD_LOOP := DIR_GENERATED + "reload_loop.wav"
const RELOAD_BOLT := DIR_GENERATED + "reload_bolt.wav"
const EMPTY_CHAMBER := DIR_GENERATED + "empty_chamber.wav"
const WEAPON_SWITCH := DIR_GENERATED + "weapon_switch.wav"
const ADS_TOGGLE := DIR_GENERATED + "ads_toggle.wav"
const FIRE_MODE_SWITCH := DIR_GENERATED + "fire_mode_switch.wav"

# --- Footsteps by Material (3 variants each) ---
const STEP_GRASS := [DIR_GENERATED + "step_grass_1.wav", DIR_GENERATED + "step_grass_2.wav", DIR_GENERATED + "step_grass_3.wav"]
const STEP_CONCRETE := [DIR_GENERATED + "step_concrete_1.wav", DIR_GENERATED + "step_concrete_2.wav", DIR_GENERATED + "step_concrete_3.wav"]
const STEP_SAND := [DIR_GENERATED + "step_sand_1.wav", DIR_GENERATED + "step_sand_2.wav", DIR_GENERATED + "step_sand_3.wav"]
const STEP_WOOD := [DIR_GENERATED + "step_wood_1.wav", DIR_GENERATED + "step_wood_2.wav", DIR_GENERATED + "step_wood_3.wav"]
const STEP_METAL := [DIR_GENERATED + "step_metal_1.wav", DIR_GENERATED + "step_metal_2.wav", DIR_GENERATED + "step_metal_3.wav"]

# --- Character & Combat ---
const JUMP_LAND := DIR_GENERATED + "jump_land.wav"
const STANCE_CHANGE := DIR_GENERATED + "stance_change.wav"
const VAULT_CLIMB := DIR_GENERATED + "vault_climb.wav"
const PLAYER_HURT := DIR_GENERATED + "player_hurt.wav"
const PLAYER_KNOCKED := DIR_GENERATED + "player_knocked.wav"
const KILL_CONFIRM := DIR_GENERATED + "kill_confirm.wav"
const ITEM_PICKUP := DIR_GENERATED + "item_pickup.wav"
const ARMOR_EQUIP := DIR_GENERATED + "armor_equip.wav"
const MED_USE := DIR_GENERATED + "med_use.wav"
const EXPLOSION_FRAG := DIR_GENERATED + "explosion_frag.wav"

# --- UI ---
const UI_CLICK := DIR_GENERATED + "ui_click.wav"
const UI_TAB := DIR_GENERATED + "ui_tab.wav"
const UI_PANEL := DIR_GENERATED + "ui_panel.wav"
const UI_TICK := DIR_GENERATED + "ui_tick.wav"
const UI_TEAM := DIR_GENERATED + "ui_team.wav"
const UI_CONFIRM := DIR_GENERATED + "ui_confirm.wav"

# --- Ambient & BGM (Stereo, Seamless Loop) ---
const AMB_WIND := DIR_GENERATED + "amb_wind.wav"
const AMB_DISTANT_GUN := DIR_GENERATED + "amb_distant_gun.wav"
const AMB_TOXIC_ZONE := DIR_GENERATED + "amb_toxic_zone.wav"
const AMB_PLANE_C130 := DIR_GENERATED + "amb_plane_c130.wav"
const BGM_MENU := DIR_GENERATED + "bgm_menu.wav"
const BGM_COMBAT := DIR_GENERATED + "bgm_combat.wav"
