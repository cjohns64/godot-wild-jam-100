extends AbstractAction
class_name HalveDamageAction

func execute():
	for target in combat_targets():
		target.half_next_hit = true
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.HalfDamage)
