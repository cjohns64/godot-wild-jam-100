extends AbstractAction
class_name PierceAction

func execute():
	for target in combat_targets():
		target.bypass_block = true
		if is_instance_valid(SignalBus.music_manager):
			SignalBus.music_manager.play_gear_effect(SignalBus.music_manager.GearSFX.PierceDamage)
