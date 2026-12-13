package;

import flixel.FlxSprite;

class MenuCharacter extends FlxSprite
{
	public var iconScale:Float = 1.0;
	public var positionArray:Array<Float> = [0, 0];

	public function new(x:Float, y:Float, char:String = '')
	{
		super(x, y);
		positionArray = [0, 0];
		// character atlas loading left to subclasses/usage; minimal stub.
	}
}
