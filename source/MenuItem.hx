package;

import flixel.FlxSprite;

class MenuItem extends FlxSprite
{
	public var ID:Int = 0;
	public var targetY:Float = 0;

	public function new(x:Float, y:Float, ?id:Int = 0)
	{
		super(x, y);
		ID = id;
		targetY = y;
	}
}
