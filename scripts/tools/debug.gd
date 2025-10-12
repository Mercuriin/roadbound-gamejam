extends Node

func log(message, sender : Node):
	print(message, ' [sent by: %s]' % sender.name)
