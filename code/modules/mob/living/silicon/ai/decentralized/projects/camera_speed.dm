/datum/ai_project/camera_speed
	name = "Optimised Camera Acceleration"
	description = "Uses spare compute to optimize camera traversal routines, letting your eye accelerate much faster."
	research_cost = 250
	ram_required = 1
	research_requirements_text = "None"
	category = AI_PROJECT_CAMERAS

/datum/ai_project/camera_speed/run_project(force_run = FALSE)
	. = ..(force_run)
	if(!.)
		return .
	ai.max_camera_sprint *= 2
	ai.sprint *= 2

/datum/ai_project/camera_speed/stop()
	. = ..()
	if(!.)
		return .
	ai.max_camera_sprint *= 0.5
	ai.sprint *= 0.5
