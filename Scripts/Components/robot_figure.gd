extends Control
class_name RobotFigure
## Draws a robot, in that robot's tint.
##
## From your code:
##     robot_figure.show_robot(GameManager.own_bot)
##
## The Modulate color set in the Inspector is only a preview until show_robot is called.

#region For your code

## Colors this figure with the [member Robot.tint] of [param robot], by changing [member CanvasItem.modulate].
## Call it again if the tint changes.
func show_robot(robot: Robot) -> void:
	modulate = robot.tint

#endregion
