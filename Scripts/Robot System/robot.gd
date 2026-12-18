extends Resource
class_name Robot

func robot_to_dict()->Dictionary[String,String]:
	
	#Return an empty dict as a default
	return {}

static func robot_from_dict(_dict:Dictionary[String,String])->Robot:
	return null
