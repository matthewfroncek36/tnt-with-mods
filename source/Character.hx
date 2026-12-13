package;

import flixel.util.FlxColor;
import flixel.graphics.FlxGraphic;
import flixel.addons.display.FlxNestedSprite;
import flixel.util.FlxDestroyUtil;
import haxe.macro.Type.AnonStatus;
import flixel.system.FlxAssets.FlxGraphicAsset;
import openfl.display.BitmapData;
import flixel.FlxG;
import openfl.display3D.Context3DTextureFormat;
import openfl.Assets;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.animation.FlxBaseAnimation;
import flixel.graphics.frames.FlxAtlasFrames;

using StringTools;

class Character extends FlxNestedSkewSprite
{
	public var animOffsets:Map<String, Array<Float>> = new Map<String, Array<Float>>();
	public var debugMode:Bool = false;

	public var isPlayer:Bool = false;
	public var curCharacter:String = 'bf';

	public var holdTimer:Float = 0;

	public var canAutoAnim:Bool = true;
	public var canAutoIdle:Bool = true;

	public var initFacing:Int = FlxObject.RIGHT;

	public var initWidth:Float = -1;
	public var initFrameWidth:Int = -1;
	public var initHeight:Float;

	public var camOffsets:Array<Float> = [0, 0];
	public var posOffsets:Array<Float> = [0, 0];

	// 3D
	public var isModel:Bool = false;
	public var modelView:ModelView;
	public var beganLoading:Bool = false;
	public var modelName:String = "";
	public var modelScale:Float = 1;
	public var model:ModelThing;
	public var modelType:String = "md2";
	public var initYaw:Float = 0;
	public var initPitch:Float = 0;
	public var initRoll:Float = 0;
	public var xOffset:Float = 0;
	public var yOffset:Float = 0;
	public var zOffset:Float = 0;
	public var viewX:Float = 750;
	public var viewY:Float = 750;
	public var ambient:Float = 1;
	public var specular:Float = 1;
	public var diffuse:Float = 1;
	public var animSpeed:Map<String, Float> = new Map<String, Float>();
	public var noLoopList:Array<String> = [];
	public var isGlass:Bool = false;

	public static var modelMutex:Bool = false;
	public static var modelMutexThing:ModelThing;

	// Atlas
	var animRedirect:Map<String, String> = [];

	public var atlasContainer:AtlasThing;
	public var atlasActive:Bool = false;

	public function new(x:Float, y:Float, ?character:String = "bf", ?isPlayer:Bool = false)
	{
		super(x, y);

		curCharacter = character;
		this.isPlayer = isPlayer;

		// var tex:FlxAtlasFrames;
		antialiasing = true;

		switch (curCharacter)
		{
			case 'spirit':
				frames = Paths.getSparrowAtlasFunk('characters/spirit');
				animation.addByPrefix('idle', "idle spirit", 24, false);
				animation.addByPrefix('singUP', "up", 24, false);
				animation.addByPrefix('singRIGHT', "right", 24, false);
				animation.addByPrefix('singLEFT', "left", 24, false);
				animation.addByPrefix('singDOWN', "spirit down", 24, false);

				addOffset('idle', 0, 0);
				addOffset('singUP', -3, 20);
				addOffset("singRIGHT", -10, 0);
				addOffset("singLEFT", 10, 0);
				addOffset("singDOWN", 0, -10);

				antialiasing = false;

				setGraphicSize(Std.int(width * 6));
				playAnim('idle');
				updateHitbox();

			case 'tankman':
				createAtlas();
				setAtlasAnim('idle', "idle");
				setAtlasAnim('singUP', 'singUP');
				setAtlasAnim('singUP-alt', 'singRIGHT-alt');
				setAtlasAnim('singDOWN', 'singDOWN');
				setAtlasAnim('singLEFT', 'singLEFT');
				setAtlasAnim('singRIGHT', 'singRIGHT');
				setAtlasAnim('singRIGHTmiss', 'singRIGHTmiss');
				setAtlasAnim('singLEFTmiss', 'singLEFTmiss');
				setAtlasAnim('singUPmiss', 'singUPmiss');
				setAtlasAnim('singDOWNmiss', 'singDOWNmiss');
				loadAtlas(Paths.getImageFunk("characters/tankman/spritemap1"), Paths.json("characters/tankman/spritemap1", "images"),
					Paths.json("characters/tankman/Animation", "images"));

				addOffset('idle');
				addOffset("singUP", 17, 58);
				addOffset("singLEFT", 86, -29);
				addOffset("singRIGHT", -21, 4);
				addOffset("singUP-alt", -4, -6);
				addOffset("singDOWN", 56, -103);
				addOffset("singUPmiss", 17, 56);
				addOffset("singLEFTmiss", 90, -29);
				addOffset("singRIGHTmiss", -21, 5);
				addOffset("singDOWNmiss", 53, -99);

				playAnim('idle');
				initFacing = FlxObject.LEFT;

			case 'atlanta':
				frames = Paths.getSparrowAtlasFunk("characters/atlanta");
				animation.addByPrefix('idle', 'idle', 12, false);
				animation.addByPrefix('singDOWN', 'singDOWN', 12, false);
				animation.addByPrefix('singDOWNmiss', 'missDOWN', 12, false);
				animation.addByPrefix('singLEFTmiss', 'missLEFT', 12, false);
				animation.addByPrefix('singRIGHTmiss', 'missRIGHT', 12, false);
				animation.addByPrefix('singUPmiss', 'missUP', 12, false);
				animation.addByPrefix('singLEFT', 'singLEFT', 12, false);
				animation.addByPrefix('singRIGHT', 'singRIGHT', 12, false);
				animation.addByPrefix('singUP', 'singUP', 12, false);

				addOffset('idle');
				addOffset("singDOWN", -4, -135);
				addOffset("singDOWNmiss", -4, -135);
				addOffset("singLEFT", -18, -27);
				addOffset("singLEFTmiss", -18, -27);
				addOffset("singRIGHT", -2, 2);
				addOffset("singRIGHTmiss", -2, 2);
				addOffset("singUP", 20, 38);
				addOffset("singUPmiss", 20, 38);

				playAnim('idle');
				posOffsets = [-180, 0];
				camOffsets = [180, 0];

			case 'lily':
				createAtlas();

				setAtlasAnim('idle', 'oIdle');
				setAtlasAnim('singUP', 'oUp');
				setAtlasAnim('singLEFT', 'oLeft');
				setAtlasAnim('singRIGHT', 'oRight');
				setAtlasAnim('singDOWN', 'oDOwn');
				setAtlasAnim('singUPmiss', 'oUpMiss');
				setAtlasAnim('singLEFTmiss', 'oLeftMiss');
				setAtlasAnim('singRIGHTmiss', 'oRightMiss');
				setAtlasAnim('singDOWNmiss', 'oDownMiss');
				setAtlasAnim('hit', 'oHit');
				setAtlasAnim('dodge', 'oDodge');

				loadAtlas(Paths.getImageFunk("characters/lily/spritemap1"), Paths.json("characters/lily/spritemap1", "images"),
					Paths.json("characters/lily/Animation", "images"));

				addOffset('idle');
				addOffset("singDOWN", 108, -181);
				addOffset("singDOWNmiss", 108, -190);
				addOffset("singLEFTmiss", 116, -5);
				addOffset("singRIGHTmiss", 1, -48);
				addOffset("singUPmiss", 225, 77);
				addOffset("singLEFT", 131, -2);
				addOffset("singRIGHT", -2, -23);
				addOffset("singUP", 225, 77);
				addOffset("dodge", 233, 66);
				addOffset("hit", 259, 131);

				playAnim('idle');

			case 'prisma':
				modelName = "prisma";
				modelScale = 50;
				var multiplier = Conductor.bpm / 100;
				animSpeed = [
					"default" => 2.1 * multiplier,
					"idle" => 1.5 * multiplier,
					"singLEFT" => 2.5 * multiplier
				];
				for (thing in ["singUPEnd", "singLEFTEnd", "singRIGHTEnd", "singDOWNEnd"])
					animSpeed[thing] = 1.5;
				isModel = true;
				noLoopList = [
					"idle", "singUP", "singLEFT", "singRIGHT", "singDOWN", "singUPEnd", "singLEFTEnd", "singRIGHTEnd", "singDOWNEnd", "idleEnd"
				];
				ambient = 1;
				specular = 1;
				diffuse = 1;
				initYaw = -50;
				isGlass = true;
				viewX = 600;
				viewY = 600;
				if (isPlayer)
					posOffsets = [viewX / 2, -550];
				else
					posOffsets = [-viewX / 2, -550];
				if (isPlayer)
					camOffsets = [-viewX / 2, viewY / 2];
				else
					camOffsets = [viewX / 2, viewY / 2];

			case 'nogf':
				// frames = Paths.getSparrowAtlas("nogf");
				frames = Paths.getSparrowAtlasFunk("characters/nogf");
				animation.addByPrefix('idle', 'BUMP', 24, false);
				animation.play("idle");

				playAnim('idle');

			case 'gf' | 'gfSinger':
				// GIRLFRIEND CODE
				createAtlas();

				setAtlasAnim('cheer', 'GF CheerF');
				setAtlasAnim('singLEFT', 'GF left noteF');
				setAtlasAnim('singRIGHT', 'GF Right NoteF');
				setAtlasAnim('singUP', 'GF Up NoteF');
				setAtlasAnim('singDOWN', 'GF Down NoteF');
				setAtlasAnim('sad', 'gf sadF');
				setAtlasAnim('danceLeft', 'GF Dancing Beat LEFTF');
				setAtlasAnim('danceRight', 'GF Dancing Beat RIGHTF');
				setAtlasAnim('scared', 'GF FEARF', true);

				loadAtlas(Paths.getImageFunk("characters/gf/spritemap"), Paths.json("characters/gf/spritemap", "images"),
					Paths.json("characters/gf/Animation", "images"));

				var yOffet = -150;

				addOffset('cheer', -200, -449);
				addOffset('sad', -2, -18 + yOffet);
				addOffset('danceLeft', 0, -4 + yOffet);
				addOffset('danceRight', 0, 0 + yOffet);
				addOffset("singUP", 0, -11 + yOffet);
				addOffset("singRIGHT", 0, -5 + yOffet);
				addOffset("singLEFT", 0, -3 + yOffet);
				addOffset("singDOWN", 0, -31 + yOffet);
				addOffset('scared', -2, -17 + yOffet);

				playAnim('danceRight');

			case 'dad':
				// DAD ANIMATION LOADING CODE
				createAtlas();
				setAtlasAnim('idle', 'Dad idle danceF');
				setAtlasAnim('singUP', 'Dad Sing Note UPF');
				setAtlasAnim('singRIGHT', 'Dad Sing Note RIGHTF');
				setAtlasAnim('singDOWN', 'Dad Sing Note DOWNF');
				setAtlasAnim('singLEFT', 'Dad Sing Note LEFTF');
				setAtlasAnim('singUPmiss', 'Dad Sing Note UPmissF');
				setAtlasAnim('singRIGHTmiss', 'Dad Sing Note RIGHTmissF');
				setAtlasAnim('singDOWNmiss', 'Dad Sing Note DOWNmissF');
				setAtlasAnim('singLEFTmiss', 'Dad Sing Note LEFTmissF');
				loadAtlas(Paths.getImageFunk("characters/dad/spritemap"), Paths.json("characters/dad/spritemap", "images"),
					Paths.json("characters/dad/Animation", "images"));

				addOffset('idle');
				addOffset("singUP", -1, 61);
				addOffset("singRIGHT", -4, 26);
				addOffset("singLEFT", 38, 7);
				addOffset("singDOWN", 2, -8);
				addOffset("singUPmiss", -1, 61);
				addOffset("singRIGHTmiss", -4, 26);
				addOffset("singLEFTmiss", 38, 7);
				addOffset("singDOWNmiss", 2, -8);

				playAnim('idle');
			case 'spooky':
				// frames = Paths.getSparrowAtlas("spooky_kids_assets");
				frames = Paths.getSparrowAtlasFunk("characters/spooky_kids_assets");
				animation.addByPrefix('singUP', 'spooky UP NOTE', 24, false);
				animation.addByPrefix('singDOWN', 'spooky DOWN note', 24, false);
				animation.addByPrefix('singLEFT', 'note sing left', 24, false);
				animation.addByPrefix('singRIGHT', 'spooky sing right', 24, false);
				animation.addByIndices('danceLeft', 'spooky dance idle', [0, 2, 6], "", 12, false);
				animation.addByIndices('danceRight', 'spooky dance idle', [8, 10, 12, 14], "", 12, false);

				addOffset('danceLeft');
				addOffset('danceRight');

				addOffset("singUP", -18, 25);
				addOffset("singRIGHT", -130, -14);
				addOffset("singLEFT", 124, -13);
				addOffset("singDOWN", -46, -144);

				playAnim('danceRight');
			case 'mom':
				createAtlas();
				setAtlasAnim('idle', "Mom IdleF");
				setAtlasAnim('singUP', "Mom Up PoseF");
				setAtlasAnim('singDOWN', "MOM DOWN POSEF");
				setAtlasAnim('singLEFT', 'Mom Left PoseF');
				setAtlasAnim('singRIGHT', 'Mom Pose LeftF');
				setAtlasAnim('singUPmiss', "Mom Up PosemissF");
				setAtlasAnim('singDOWNmiss', "MOM DOWN POSEmissF");
				setAtlasAnim('singLEFTmiss', 'Mom Left PosemissF');
				setAtlasAnim('singRIGHTmiss', 'Mom Pose LeftmissF');
				loadAtlas(Paths.getImageFunk("characters/mom/spritemap"), Paths.json("characters/mom/spritemap", "images"),
					Paths.json("characters/mom/Animation", "images"));

				addOffset('idle', 0, -25);
				addOffset("singUP", 77, 46);
				addOffset("singRIGHT", -19, -79);
				addOffset("singLEFT", 280, -23);
				addOffset("singDOWN", 30, -232);
				addOffset("singUPmiss", 77, 46);
				addOffset("singRIGHTmiss", -19, -79);
				addOffset("singLEFTmiss", 280, -23);
				addOffset("singDOWNmiss", 30, -232);

				playAnim('idle');

			case 'pico':
				createAtlas();
				setAtlasAnim('idle', "Pico Idle DanceF");
				setAtlasAnim('singUP', 'pico Up noteF');
				setAtlasAnim('singDOWN', 'Pico Down NoteF');
				setAtlasAnim('singLEFT', 'Pico NOTE LEFTF');
				setAtlasAnim('singRIGHT', 'Pico Note RightF');
				setAtlasAnim('singRIGHTmiss', 'Pico Note Right MissF');
				setAtlasAnim('singLEFTmiss', 'Pico NOTE LEFT missF');
				setAtlasAnim('singUPmiss', 'pico Up note missF');
				setAtlasAnim('singDOWNmiss', 'Pico Down Note MISSF');
				setAtlasAnim('attack', 'pico shootF');
				loadAtlas(Paths.getImageFunk("characters/pico/spritemap"), Paths.json("characters/pico/spritemap", "images"),
					Paths.json("characters/pico/Animation", "images"));

				addOffset('idle');
				addOffset("singUP", 38, 65);
				addOffset("singLEFT", 100, -7);
				addOffset("singRIGHT", -50, 13);
				addOffset("singDOWN", 80, -74);
				addOffset("singUPmiss", 33, 69);
				addOffset("singLEFTmiss", 90, 28);
				addOffset("singRIGHTmiss", -44, 50);
				addOffset("singDOWNmiss", 76, -37);
				addOffset("attack", 321, 6);

				playAnim('idle');
				initFacing = FlxObject.LEFT;

			case 'bf':
				createAtlas();

				setAtlasAnim('idle', 'BF idle danceF');
				setAtlasAnim('singUP', 'BF NOTE UPF');
				setAtlasAnim('singLEFT', 'BF NOTE LEFTF');
				setAtlasAnim('singRIGHT', 'BF NOTE RIGHTF');
				setAtlasAnim('singDOWN', 'BF NOTE DOWNF');
				setAtlasAnim('singUPmiss', 'BF NOTE UP MISSF');
				setAtlasAnim('singLEFTmiss', 'BF NOTE LEFT MISSF');
				setAtlasAnim('singRIGHTmiss', 'BF NOTE RIGHT MISSF');
				setAtlasAnim('singDOWNmiss', 'BF NOTE DOWN MISSF');
				setAtlasAnim('hey', 'BF HEY!!F');
				// setAtlasAnim('attack', 'boyfriend attack');
				setAtlasAnim('hit', 'BF hit copyF');
				setAtlasAnim('dodge', 'boyfriend dodgeF');
				setAtlasAnim('scared', 'BF idle shakingF', true);

				loadAtlas(Paths.getImageFunk("characters/bf/spritemap"), Paths.json("characters/bf/spritemap", "images"),
					Paths.json("characters/bf/Animation", "images"));

				addOffset('idle', -5);
				addOffset("singUP", -21, 66);
				addOffset("singRIGHT", -51, 9);
				addOffset("singLEFT", -7, 3);
				addOffset("singDOWN", -26, -41);
				addOffset("singUPmiss", -21, 65);
				addOffset("singRIGHTmiss", -42, 18);
				addOffset("singLEFTmiss", -9, 14);
				addOffset("singDOWNmiss", -32, -22);
				addOffset("hey", -8, 8);
				addOffset('scared', -17, -5);
				addOffset('dodge', -1, -12);
				addOffset('hit', 17, 41);

				playAnim('idle');

				initFacing = FlxObject.LEFT;

			case 'senpai':
				antialiasing = false;
				frames = Paths.getSparrowAtlasFunk("characters/senpai");
				// animation.addByPrefix('idle', 'Senpai Idle', 24, false);
				animation.addByPrefix('danceLeft', 'Senpai IdleA', 24, false);
				animation.addByPrefix('danceRight', 'Senpai IdleB', 24, false);
				animation.addByPrefix('singUP', 'SENPAI UP NOTE', 24, false);
				animation.addByPrefix('singLEFT', 'SENPAI LEFT NOTE', 24, false);
				animation.addByPrefix('singRIGHT', 'SENPAI RIGHT NOTE', 24, false);
				animation.addByPrefix('singDOWN', 'SENPAI DOWN NOTE', 24, false);
				animation.addByPrefix('singUPmiss', 'Angry Senpai UP NOTE', 24, false);
				animation.addByPrefix('singLEFTmiss', 'Angry Senpai LEFT NOTE', 24, false);
				animation.addByPrefix('singRIGHTmiss', 'Angry Senpai RIGHT NOTE', 24, false);
				animation.addByPrefix('singDOWNmiss', 'Angry Senpai DOWN NOTE', 24, false);

				camOffsets = [0, 15];
				posOffsets = [0, 15];

				// addOffset('idle');
				addOffset('danceLeft');
				addOffset('danceRight');
				addOffset("singUP", 1, 6);
				addOffset("singRIGHT", 1);
				addOffset("singLEFT", 5);
				addOffset("singDOWN", 2);
				addOffset("singUPmiss", 1, 6);
				addOffset("singRIGHTmiss");
				addOffset("singLEFTmiss", 4, 1);
				addOffset("singDOWNmiss", 1, 1);

				// playAnim('idle');
				playAnim('danceRight');

				setGraphicSize(Std.int(width * 6));
				updateHitbox();

			case 'wbshaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy_green');
				animation.addByPrefix('idle', "b_Idle", 24, false);
				animation.addByPrefix('singUP', "b_Up", 24, false);
				animation.addByPrefix('singDOWN', "b_Down", 24, false);
				animation.addByPrefix('singLEFT', "b_Left", 30, false);
				animation.addByPrefix('singRIGHT', "b_Right", 24, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', -16, 115);
				addOffset('singDOWN', 104, -140);
				addOffset('singLEFT', 131, -94);
				addOffset('singRIGHT', 119, -106);

			case 'spamton': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy_spamton');
				animation.addByPrefix('idle', "phantom_idle0", 24, false);
				animation.addByPrefix('singUP', "phantom_up", 24, false);
				animation.addByPrefix('singDOWN', "phantom_down", 24, false);
				animation.addByPrefix('singLEFT', "phantom_left", 24, false);
				animation.addByPrefix('singRIGHT', "phantom_right", 24, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', 87, 207);
				addOffset('singDOWN', 106, -196);
				addOffset('singLEFT', 346, -71);
				addOffset('singRIGHT', 34, -98);

			case 'sshaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy');
				animation.addByPrefix('idle', "shaggy_super_idle", 15, false);
				animation.addByPrefix('singUP', "shaggy_sup0", 15, false);
				animation.addByPrefix('singDOWN', "shaggy_sdown", 15, false);
				animation.addByPrefix('singLEFT', "shaggy_sleft", 15, false);
				animation.addByPrefix('singRIGHT', "shaggy_sright", 15, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', -16, 27);
				addOffset('singDOWN', -10, -160);
				addOffset('singLEFT', 165, -114);
				addOffset('singRIGHT', -1, -38);

			case 'rshaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy_red');
				animation.addByPrefix('idle', "shaggy_idle0", 30, false);
				animation.addByPrefix('singUP', "shaggy_up", 30, false);
				animation.addByPrefix('singDOWN', "shaggy_down", 30, false);
				animation.addByPrefix('singLEFT', "shaggy_left", 30, false);
				animation.addByPrefix('singRIGHT', "shaggy_right", 30, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', -16, 27);
				addOffset('singDOWN', -10, -160);
				addOffset('singLEFT', 165, -114);
				addOffset('singRIGHT', -1, -43);

			case 'shaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy');
				animation.addByPrefix('idle', "shaggy_idle0", 30, false);
				animation.addByPrefix('singUP', "shaggy_up", 30, false);
				animation.addByPrefix('singDOWN', "shaggy_down", 30, false);
				animation.addByPrefix('singLEFT', "shaggy_left", 30, false);
				animation.addByPrefix('singRIGHT', "shaggy_right", 30, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', -16, 27);
				addOffset('singDOWN', -10, -160);
				addOffset('singLEFT', 165, -114);
				addOffset('singRIGHT', -1, -38);

			case 'pshaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/pshaggy');
				animation.addByPrefix('idle', "pshaggy_idle", 30, false);
				animation.addByPrefix('singUP', "pshaggy_up0", 30, false);
				animation.addByPrefix('singDOWN', "pshaggy_down", 30, false);
				animation.addByPrefix('singLEFT', "pshaggy_left", 30, false);
				animation.addByPrefix('singRIGHT', "pshaggy_right", 30, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', 114, 97);
				addOffset('singDOWN', 200, -110);
				addOffset('singLEFT', 35, 16);
				addOffset('singRIGHT', 119, -8);

			case 'zshaggy': // PORTED from The Shaggy Mod (Psych character JSON)
				frames = Paths.getSparrowAtlas('characters/shaggy_phantom');
				animation.addByPrefix('idle', "phantom_idle0", 24, false);
				animation.addByPrefix('singUP', "phantom_up", 24, false);
				animation.addByPrefix('singDOWN', "phantom_down", 24, false);
				animation.addByPrefix('singLEFT', "phantom_left", 24, false);
				animation.addByPrefix('singRIGHT', "phantom_right", 24, false);
				addOffset('idle', 0, 0);
				addOffset('singUP', 87, 257);
				addOffset('singDOWN', 106, -196);
				addOffset('singLEFT', 344, -49);
				addOffset('singRIGHT', 34, -98);
			case 'bob': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/bob_asset');
				animation.addByPrefix('idle', "bob_idle", 24, false);
				animation.addByPrefix('singUP', 'bob_UP', 24, false);
				animation.addByPrefix('singDOWN', 'bob_DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'bob_LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'bob_RIGHT', 24, false);
				addOffset('idle');
				flipX = true;

			case 'glitched-bob': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/ScaryBobAaaaah');
				animation.addByPrefix('idle', "idle???-", 24, false);
				animation.addByPrefix('singUP', 'up', 24, false);
				animation.addByPrefix('singDOWN', 'down', 24, false);
				animation.addByPrefix('singLEFT', 'left', 24, false);
				animation.addByPrefix('singRIGHT', 'right', 24, false);
				addOffset('idle');

			case 'gloop-bob': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/oohscary');
				animation.addByPrefix('idle', "bob_idle", 24, false);
				animation.addByPrefix('singUP', 'bob_UP', 24, false);
				animation.addByPrefix('singDOWN', 'bob_DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'bob_LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'bob_RIGHT', 24, false);
				animation.addByPrefix('Transform', 'bob_transform', 24, false);
				addOffset('idle');

			case 'angrybob': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/angrybob_asset');
				animation.addByPrefix('idle', "bob_idle", 24, false);
				animation.addByPrefix('singUP', 'bob_UP', 24, false);
				animation.addByPrefix('singDOWN', 'bob_DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'bob_RIGHT', 24, false);
				animation.addByPrefix('singRIGHT', 'bob_LEFT', 24, false);
				addOffset('idle');
				flipX = true;

			case 'hellbob': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/hellbob_assets');
				animation.addByPrefix('idle', "bobismad", 24, false);
				animation.addByPrefix('singUP', 'lol', 24, false);
				animation.addByPrefix('singDOWN', 'lol', 24, false);
				animation.addByPrefix('singLEFT', 'lol', 24, false);
				animation.addByPrefix('singRIGHT', 'lol', 24, false);
				addOffset('idle');
				flipX = true;

			case 'ron': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('bob/Tankman');
				animation.addByPrefix('idle', "Idle", 24, false);
				animation.addByPrefix('singUP', 'Sing Up', 24, false);
				animation.addByPrefix('singDOWN', 'Sing Down', 24, false);
				animation.addByPrefix('singLEFT', 'Sing Left', 24, false);
				animation.addByPrefix('singRIGHT', 'Sing Right', 24, false);
				addOffset('idle');
				addOffset('singUP', 42, 38);
				addOffset('singLEFT', 98, -27);
				addOffset('singRIGHT', -89, -51);
				addOffset('singDOWN', 40, -120);

			case 'little-man': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('Small_Guy');
				animation.addByPrefix('idle', "idle", 24, false);
				animation.addByPrefix('singUP', 'up', 24, false);
				animation.addByPrefix('singDOWN', 'down', 24, false);
				animation.addByPrefix('singLEFT', 'left', 24, false);
				animation.addByPrefix('singRIGHT', 'right', 24, false);
				addOffset('idle');
				addOffset('singUP', -10, 8);
				addOffset('singLEFT', -8, 0);
				addOffset('singRIGHT', 0, 2);
				addOffset('singDOWN', 0, -10);

			case 'pizza': // PORTED from Bob's Onslaught (Kade Character.hx)
				frames = Paths.getSparrowAtlas('littleman/PizzaMan');
				animation.addByPrefix('idle', "PizzasHere", 24, false);
				animation.addByPrefix('singUP', 'Up', 24, false);
				animation.addByPrefix('singDOWN', 'Down', 24, false);
				animation.addByPrefix('singLEFT', 'Left', 24, false);
				animation.addByPrefix('singRIGHT', 'Right', 24, false);
				addOffset('idle');
			case 'bob-bnb': // PORTED from Bob and Bosip (Kade case 'bob')
				frames = Paths.getSparrowAtlas('characters/extra/bob_assets');
				animation.addByPrefix('idle', 'BOB idle dance', 24, false);
				animation.addByPrefix('singUP', 'BOB Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'BOB Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'BOB Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'BOB Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", -36, 57);
				addOffset("singRIGHT", -32, 32);
				addOffset("singLEFT",31, 13);
				addOffset("singDOWN", 9, 0);

			case 'bob-bnb-ex': // PORTED from Bob and Bosip (Kade case 'bob-ex')
				frames = Paths.getSparrowAtlas('characters/extra/bobEX');
				animation.addByPrefix('idle', 'BOB idle dance', 24, false);
				animation.addByPrefix('singUP', 'BOB Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'BOB Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'BOB Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'BOB Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 124, 67);
				addOffset("singRIGHT", 67, -18);
				addOffset("singLEFT", 102, 6);
				addOffset("singDOWN", 39, -75);

			case 'bosip': // PORTED from Bob and Bosip (Kade case 'bosip')
				frames = Paths.getSparrowAtlas('characters/extra/bosip_assets');
				animation.addByPrefix('idle', 'Bosip idle dance', 24, false);
				animation.addByPrefix('singUP', 'Bosip Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Bosip Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Bosip Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Bosip Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 23, 34);
				addOffset("singRIGHT",4, -18);
				addOffset("singLEFT", 47, 11);
				addOffset("singDOWN", 42, -28);

			case 'bosip-ex': // PORTED from Bob and Bosip (Kade case 'bosip-ex')
				frames = Paths.getSparrowAtlas('characters/extra/bosipex');
				animation.addByPrefix('idle', 'Bosip idle dance', 24, false);
				animation.addByPrefix('singUP', 'Bosip Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Bosip Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Bosip Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Bosip Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 53, 70);
				addOffset("singRIGHT", -5, 17);
				addOffset("singLEFT", 106, 11);
				addOffset("singDOWN", 71, -63);

			case 'amor': // PORTED from Bob and Bosip (Kade case 'amor')
				frames = Paths.getSparrowAtlas('characters/extra/amor_assets');
				animation.addByPrefix('idle', 'Amor idle dance', 24, false);
				animation.addByPrefix('singUP', 'Amor Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Amor Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Amor Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Amor Sing Note RIGHT', 24, false);
				animation.addByPrefix('drop', 'Amor drop', 24, false);
				addOffset('idle');
				addOffset("singUP", -5, 41);
				addOffset("singRIGHT",-13, 12);
				addOffset("singLEFT", 29, 1);
				addOffset("singDOWN", -28, -16);
				addOffset("drop", 38, 150);

			case 'amor-ex': // PORTED from Bob and Bosip (Kade case 'amor-ex')
				frames = Paths.getSparrowAtlas('characters/extra/amorex');
				animation.addByPrefix('idle', 'Amor idle dance', 24, false);
				animation.addByPrefix('singUP', 'Amor Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Amor Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Amor Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Amor Sing Note RIGHT', 24, false);
				animation.addByPrefix('drop', 'Amor drop', 24, false);
				addOffset('idle');
				addOffset("singUP", 15, 81);
				addOffset("singRIGHT", -10, 6);
				addOffset("singLEFT", 69, 22);
				addOffset("singDOWN", -23, -22);
				addOffset("drop", 177, 134);

			case 'bluskys': // PORTED from Bob and Bosip (Kade case 'bluskys')
				frames = Paths.getSparrowAtlas('characters/extra/Bluskys');
				animation.addByPrefix('idle', 'Bluskys idle dance', 24, false);
				animation.addByPrefix('singUP', 'Bluskys Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Bluskys Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Bluskys Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Bluskys Sing Note RIGHT', 24, false);
				animation.addByPrefix('drop', 'Bluskys Letsgo', 24, false);
				addOffset('idle');
				addOffset("singUP", 7, 38);
				addOffset("singRIGHT", -24, -23);
				addOffset("singLEFT",-7, -22);
				addOffset("singDOWN", -15, -23);
				addOffset("drop", 73, 94);

			case 'bluskys-ex': // PORTED from Bob and Bosip (Kade case 'bluskys-ex')
				frames = Paths.getSparrowAtlas('characters/extra/BluskysEX');
				animation.addByPrefix('idle', 'Bluskys idle dance', 24, false);
				animation.addByPrefix('singUP', 'Bluskys Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Bluskys Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Bluskys Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Bluskys Sing Note RIGHT', 24, false);
				animation.addByPrefix('drop', 'Bluskys Letsgo', 24, false);
				addOffset('idle');
				addOffset("singUP", 38, 22);
				addOffset("singRIGHT", -70, -24);
				addOffset("singLEFT", 78, 5);
				addOffset("singDOWN", 24, -20);
				addOffset("drop", 55, 84);

			case 'ash': // PORTED from Bob and Bosip (Kade case 'ash')
				frames = Paths.getSparrowAtlas('characters/extra/ASH');
				animation.addByPrefix('singUP', 'ASH Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'ASH Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'ASH Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'ASH Sing Note RIGHT', 24, false);
				addOffset('danceLeft');
				addOffset('danceRight');
				addOffset("singUP", 93, 41);
				addOffset("singRIGHT", -74, -23);
				addOffset("singLEFT", 122, -74);
				addOffset("singDOWN", -35, -93);
				addOffset('idle');

			case 'ash-ex': // PORTED from Bob and Bosip (Kade case 'ash-ex')
				frames = Paths.getSparrowAtlas('characters/extra/ASHEX');
				animation.addByPrefix('singUP', 'ASH Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'ASH Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'ASH Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'ASH Sing Note RIGHT', 24, false);
				addOffset('danceLeft');
				addOffset('danceRight');
				addOffset("singUP", 73, 45);
				addOffset("singRIGHT", 16, -23);
				addOffset("singLEFT", -68, 6);
				addOffset("singDOWN", -25, -53);
				addOffset('idle');

			case 'minishoey': // PORTED from Bob and Bosip (Kade case 'minishoey')
				frames = Paths.getSparrowAtlas('characters/extra/Minishoey');
				animation.addByPrefix('idle', 'Minishoey idle dance', 24, false);
				animation.addByPrefix('singUP', 'Minishoey Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Minishoey Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Minishoey Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Minishoey Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 56, 15);
				addOffset("singRIGHT", 9, 13);
				addOffset("singLEFT", 46, 4);
				addOffset("singDOWN", 6, -7);

			case 'minishoey-ex': // PORTED from Bob and Bosip (Kade case 'minishoey-ex')
				frames = Paths.getSparrowAtlas('characters/extra/MinishoeyEX');
				animation.addByPrefix('idle', 'Minishoey idle dance', 24, false);
				animation.addByPrefix('singUP', 'Minishoey Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Minishoey Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Minishoey Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Minishoey Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", -5, 11);
				addOffset("singRIGHT", -31, -14);
				addOffset("singLEFT", 97, -31);
				addOffset("singDOWN", 73, -93);

			case 'jghost': // PORTED from Bob and Bosip (Kade case 'jghost')
				frames = Paths.getSparrowAtlas('characters/extra/Jghost');
				animation.addByPrefix('idle', 'Jghost idle dance', 24, false);
				animation.addByPrefix('singUP', 'Jghost Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Jghost Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Jghost Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Jghost Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 74, 57);
				addOffset("singRIGHT", -74, -4);
				addOffset("singLEFT",82, -8);
				addOffset("singDOWN", -65, -26);

			case 'jghost-ex': // PORTED from Bob and Bosip (Kade case 'jghost-ex')
				frames = Paths.getSparrowAtlas('characters/extra/JghostEX');
				animation.addByPrefix('idle', 'Jghost idle dance', 24, false);
				animation.addByPrefix('singUP', 'Jghost Sing Note UP', 24, false);
				animation.addByPrefix('singDOWN', 'Jghost Sing Note DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'Jghost Sing Note LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'Jghost Sing Note RIGHT', 24, false);
				addOffset('idle');
				addOffset("singUP", 14, 9);
				addOffset("singRIGHT", -45, -8);
				addOffset("singLEFT", 11, -10);
				addOffset("singDOWN", 54, -45);

			case 'bob-cool': // PORTED from Bob and Bosip (Kade case 'bob-cool')
				frames = Paths.getSparrowAtlas('characters/extra/bob_asset');
				animation.addByPrefix('idle', 'bob_idle', 24, false);
				animation.addByPrefix('singUP', 'bob_UP', 24, false);
				animation.addByPrefix('singLEFT', 'bob_LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'bob_RIGHT', 24, false);
				animation.addByPrefix('singDOWN', 'bob_DOWN', 24, false);
				addOffset('idle');
				addOffset("singUP");
				addOffset("singRIGHT");
				addOffset("singLEFT");
				addOffset("singDOWN");
				flipX = true;

			case 'bob-cool-ex': // PORTED from Bob and Bosip (Kade case 'bob-cool-ex')
				frames = Paths.getSparrowAtlas('characters/extra/dreamlol_derp');
				animation.addByPrefix('idle', 'bobEX_idle', 24, false);
				animation.addByPrefix('singUP', 'bobEX_up', 24, false);
				animation.addByPrefix('singLEFT', 'bobEX_left', 24, false);
				animation.addByPrefix('singRIGHT', 'bobEX_right', 24, false);
				animation.addByPrefix('singDOWN', 'bobEX_down', 24, false);
				addOffset('idle');
				addOffset("singUP");
				addOffset("singRIGHT");
				addOffset("singLEFT");
				addOffset("singDOWN");

			case 'gloopy': // PORTED from Bob and Bosip (Kade case 'gloopy')
				frames = Paths.getSparrowAtlas('characters/extra/STUPID_GLOOP_MAN');
				animation.addByPrefix('idle', 'bob_idle', 24, false);
				animation.addByPrefix('singUP', 'bob_up', 24, false);
				animation.addByPrefix('singDOWN', 'bob_down', 24, false);
				animation.addByPrefix('singLEFT', 'bob_left', 24, false);
				animation.addByPrefix('singRIGHT', 'bob_right', 24, false);
				animation.addByPrefix('drop', 'bobismad', 24, true);
				addOffset('idle');
				addOffset("singUP");
				addOffset("singRIGHT");
				addOffset("singLEFT");
				addOffset("singDOWN");
				addOffset("drop", -96, -21);

			case 'gloopy-ex': // PORTED from Bob and Bosip (Kade case 'gloopy-ex')
				frames = Paths.getSparrowAtlas('characters/extra/bo');
				animation.addByPrefix('idle', 'bobEX_idle', 24, false);
				animation.addByPrefix('singUP', 'bobEX_up', 24, false);
				animation.addByPrefix('singDOWN', 'bobEX_down', 24, false);
				animation.addByPrefix('singLEFT', 'bobEX_left', 24, false);
				animation.addByPrefix('singRIGHT', 'bobEX_right', 24, false);
				animation.addByPrefix('drop', 'bobismad', 24, true);
				addOffset('idle');
				addOffset("singUP");
				addOffset("singRIGHT");
				addOffset("singLEFT");
				addOffset("singDOWN");
				addOffset("drop", -96, -21);

			case 'ronsip': // PORTED from Bob and Bosip (Kade case 'ronsip')
				frames = Paths.getSparrowAtlas('characters/extra/kill_yourself');
				animation.addByPrefix('idle', 'RON_IDLE', 24, false);
				animation.addByPrefix('singUP', 'RON_UP', 24, false);
				animation.addByPrefix('singDOWN', 'RON_DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'RON_LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'RON_RIGHT', 24, false);
				addOffset("singDOWN", 160 -180);
				addOffset('idle');
				addOffset("singUP", -20, -50);
				addOffset("singRIGHT", -30, -50);
				addOffset("singLEFT", 600, 220);

			case 'ronsip-ex': // PORTED from Bob and Bosip (Kade case 'ronsip-ex')
				frames = Paths.getSparrowAtlas('characters/extra/stupid_dumb_ex');
				animation.addByPrefix('idle', 'RON_IDLE', 24, false);
				animation.addByPrefix('singUP', 'RON_UP', 24, false);
				animation.addByPrefix('singDOWN', 'RON_DOWN', 24, false);
				animation.addByPrefix('singLEFT', 'RON_LEFT', 24, false);
				animation.addByPrefix('singRIGHT', 'RON_RIGHT', 24, false);
				addOffset("singDOWN", 160 -180);
				addOffset('idle');
				addOffset("singUP", -20, -50);
				addOffset("singRIGHT", -30, -50);
				addOffset("singLEFT", 20, -10);

			case 'deadbf': // PORTED from Bob and Bosip (Kade case 'deadbf')
				frames = Paths.getSparrowAtlas('characters/extra/DEAD_BoyFriend_Ass');
				animation.addByPrefix('idle', 'BF idle dance instance 1', 24, false);
				animation.addByPrefix('singUP', 'BF NOTE UP instance 1', 24, false);
				animation.addByPrefix('singRIGHT', 'BF NOTE LEFT instance 1', 24, false);
				animation.addByPrefix('singLEFT', 'BF NOTE RIGHT instance 1', 24, false);
				animation.addByPrefix('singDOWN', 'BF NOTE DOWN instance 1', 24, false);
				addOffset('idle');
				addOffset("singUP", 9, 75);
				addOffset("singLEFT", 42, 5);
				addOffset("singRIGHT", -34, -5);
				addOffset("singDOWN", 20, -46);
			case 'matt': // PORTED from ShaggyMatt mod (Kade Character.hx)
				frames = Paths.getSparrowAtlas('characters/matt');
				animation.addByPrefix('idle', "matt idle", 24, false);
				animation.addByPrefix('singUP', "matt up new", 24, false);
				animation.addByPrefix('singDOWN', "matt down new", 24, false);
				animation.addByPrefix('singLEFT', "matt left new", 24, false);
				animation.addByPrefix('singRIGHT', "matt right new", 24, false);
				animation.addByPrefix('singUPmiss', "matt up miss", 24, false);
				animation.addByPrefix('singDOWNmiss', "matt down miss", 24, false);
				animation.addByPrefix('singLEFTmiss', "matt left miss", 24, false);
				animation.addByPrefix('singRIGHTmiss', "matt right miss", 24, false);
				addOffset('idle', 0, 70);
				addOffset("singUP", -5, 80);
				addOffset("singRIGHT", -47, 18);

			case 'nothing':
				antialiasing = false;
				loadGraphic(FlxGraphic.fromRectangle(1, 1, FlxColor.TRANSPARENT));
		}

		initWidth = width;
		initFrameWidth = frameWidth;
		initHeight = height;
		setFacingFlip((initFacing == FlxObject.LEFT ? FlxObject.RIGHT : FlxObject.LEFT), true, false);
		// if (atlasContainer != null)
		// 	atlasContainer.setFacingFlip((initFacing == FlxObject.LEFT ? FlxObject.RIGHT : FlxObject.LEFT), true, false);

		dance();

		facing = (isPlayer ? FlxObject.LEFT : FlxObject.RIGHT);

		if (isModel)
		{
			modelView = new ModelView(viewX, viewY, ambient, specular, diffuse);
			loadGraphicFromSprite(modelView.sprite);
			antialiasing = true;
		}
		else if (atlasActive)
		{
			if (facing != initFacing)
			{
				if (atlasContainer.animList.contains(animRedirect['singRIGHT']))
				{
					var oldOffset = animOffsets['singRIGHT'];
					animOffsets['singRIGHT'] = animOffsets['singLEFT'];
					animOffsets['singLEFT'] = oldOffset;
					var oldRIGHT = animRedirect['singRIGHT'];
					animRedirect['singRIGHT'] = animRedirect['singLEFT'];
					animRedirect['singLEFT'] = oldRIGHT;
				}

				// IF THEY HAVE MISS ANIMATIONS??
				if (atlasContainer.animList.contains(animRedirect['singRIGHTmiss']))
				{
					var oldOffset = animOffsets['singRIGHTmiss'];
					animOffsets['singRIGHTmiss'] = animOffsets['singLEFTmiss'];
					animOffsets['singLEFTmiss'] = oldOffset;
					var oldRIGHT = animRedirect['singRIGHTmiss'];
					animRedirect['singRIGHTmiss'] = animRedirect['singLEFTmiss'];
					animRedirect['singLEFTmiss'] = oldRIGHT;
				}

				if (atlasContainer.animList.contains(animRedirect['singRIGHT-alt']))
				{
					var oldOffset = animOffsets['singRIGHT-alt'];
					animOffsets['singRIGHT-alt'] = animOffsets['singLEFT-alt'];
					animOffsets['singLEFT-alt'] = oldOffset;
					var oldRIGHT = animRedirect['singRIGHT-alt'];
					animRedirect['singRIGHT-alt'] = animRedirect['singLEFT-alt'];
					animRedirect['singLEFT-alt'] = oldRIGHT;
				}
			}
			atlasContainer.finishCallback = animationEnd;
		}
		else
		{
			if (facing != initFacing)
			{
				if (animation.getByName('singRIGHT') != null)
				{
					var oldRight = animation.getByName('singRIGHT').frames;
					var oldOffset = animOffsets['singRIGHT'];
					animation.getByName('singRIGHT').frames = animation.getByName('singLEFT').frames;
					animOffsets['singRIGHT'] = animOffsets['singLEFT'];
					animation.getByName('singLEFT').frames = oldRight;
					animOffsets['singLEFT'] = oldOffset;
				}

				// IF THEY HAVE MISS ANIMATIONS??
				if (animation.getByName('singRIGHTmiss') != null)
				{
					var oldMiss = animation.getByName('singRIGHTmiss').frames;
					var oldOffset = animOffsets['singRIGHTmiss'];
					animation.getByName('singRIGHTmiss').frames = animation.getByName('singLEFTmiss').frames;
					animOffsets['singRIGHTmiss'] = animOffsets['singLEFTmiss'];
					animation.getByName('singLEFTmiss').frames = oldMiss;
					animOffsets['singLEFTmiss'] = oldOffset;
				}

				if (animation.getByName('singRIGHT-alt') != null)
				{
					var oldRight = animation.getByName('singRIGHT-alt').frames;
					var oldOffset = animOffsets['singRIGHT-alt'];
					animation.getByName('singRIGHT-alt').frames = animation.getByName('singLEFT-alt').frames;
					animOffsets['singRIGHT-alt'] = animOffsets['singLEFT-alt'];
					animation.getByName('singLEFT-alt').frames = oldRight;
					animOffsets['singLEFT-alt'] = oldOffset;
				}
			}

			animation.finishCallback = animationEnd;
		}
	}

	function createAtlas()
	{
		atlasActive = true;
		atlasContainer = new AtlasThing();
	}

	function loadAtlas(spritemap:FlxGraphicAsset, spritemapJson:String, animationJson:String)
	{
		// atlasActive = true;
		// atlasContainer = new AtlasThing();
		atlasContainer.loadAtlas(spritemap, spritemapJson, animationJson);
		loadGraphic(FlxGraphic.fromRectangle(1, 1, FlxColor.TRANSPARENT));
		add(atlasContainer);
	}

	override function update(elapsed:Float)
	{
		tryLoadModel();

		if (isModel && model != null && model.fullyLoaded && modelView != null)
		{
			modelView.update();
			model.update();
		}

		if (!isPlayer || PlayState.autoPlay)
		{
			if (getCurAnim().startsWith('sing'))
			{
				holdTimer += elapsed;
			}

			var dadVar:Float = 4;

			if (curCharacter == 'dad')
				dadVar = 6.1;
			if (holdTimer >= Conductor.stepCrochet * dadVar * 0.001)
			{
				idleEnd();
				holdTimer = 0;
			}
		}

		switch (curCharacter)
		{
			case 'gf':
				if (getCurAnim() == 'hairFall' && getCurAnimFinished())
					playAnim('danceRight');
		}

		super.update(elapsed);
	}

	private var danced:Bool = false;

	/**
	 * FOR GF DANCING SHIT
	 */
	public function dance(?ignoreDebug:Bool = false)
	{
		if (!debugMode || ignoreDebug && !isModel)
		{
			switch (curCharacter)
			{
				case 'gf' | 'gf-car' | 'gf-christmas' | 'gf-pixel' | 'gfSinger':
					if (!getCurAnim().startsWith('hair'))
					{
						danced = !danced;

						if (danced)
							playAnim('danceRight', true);
						else
							playAnim('danceLeft', true);
					}

				case 'senpai':
					danced = !danced;

					if (danced)
						playAnim('danceRight', true);
					else
						playAnim('danceLeft', true);

				case 'spooky':
					danced = !danced;

					if (danced)
						playAnim('danceRight', true);
					else
						playAnim('danceLeft', true);
				default:
					if (holdTimer == 0)
						playAnim('idle', true);
			}
		}
		else if (holdTimer == 0)
		{
			if (isModel && model == null)
			{
				trace("NO DANCE - NO MODEL");
				return;
			}
			if (isModel && !model.fullyLoaded)
			{
				trace("NO DANCE - NO FULLY LOAD");
				return;
			}
			if (isModel && !noLoopList.contains('idle'))
				return;
			playAnim('idle', true);
		}
	}

	public function idleEnd(?ignoreDebug:Bool = false)
	{
		if (curCharacter == 'nothing')
			return;

		if (!isModel && (!debugMode || ignoreDebug) && !atlasActive)
		{
			switch (curCharacter)
			{
				case 'gf' | 'gf-car' | 'gf-christmas' | 'gf-pixel' | "spooky" | "senpai" | "gfSinger":
					playAnim('danceRight', true, false, animation.getByName('danceRight').numFrames - 1);
				default:
					playAnim('idle', true, false, animation.getByName('idle').numFrames - 1);
			}
		}
		else if (!isModel && (!debugMode || ignoreDebug))
		{
			switch (curCharacter)
			{
				case 'gf' | 'gf-car' | 'gf-christmas' | 'gf-pixel' | "spooky" | "senpai" | "gfSinger":
					playAnim('danceRight', true, false, atlasContainer.maxIndex[animRedirect['danceRight']]);
				default:
					playAnim('idle', true, false, atlasContainer.maxIndex[animRedirect['idle']]);
			}
		}
		else if (isModel && (!debugMode || ignoreDebug))
		{
			if (animExists(getCurAnim() + "End"))
				playAnim(getCurAnim() + "End", true, false);
			else
				playAnim('idleEnd', true, false);
		}
	}

	var curAtlasAnim:String;

	public function playAnim(AnimName:String, Force:Bool = false, Reversed:Bool = false, Frame:Int = 0):Void
	{
		if (curCharacter == 'nothing')
			return;

		if (AnimName.endsWith('-alt') && !animExists(AnimName))
		{
			AnimName = AnimName.substring(0, AnimName.length - 4);
		}

		if (isModel && model != null && model.fullyLoaded)
		{
			if (AnimName.endsWith('miss'))
				color = 0x5462bf;
			else
				color = 0xffffff;
			model.playAnim(AnimName, Force, Frame);
		}
		else if (!isModel && atlasActive)
		{
			var daAnim:String = AnimName;

			if (!Force && !getCurAnimFinished())
				return;

			if (AnimName.endsWith('miss') && !atlasContainer.animList.contains(animRedirect[AnimName]))
			{
				daAnim = AnimName.substring(0, AnimName.length - 4);
				color = 0x5462bf;
			}
			else
				color = 0xffffff;

			var daOffset = animOffsets.get(daAnim);
			if (animOffsets.exists(daAnim))
			{
				if (initWidth > -1)
				{
					atlasContainer.relativeX = -(((facing != initFacing ? -1 : 1) * daOffset[0]
						+ (facing != initFacing ? atlasContainer.animWidths[animRedirect[daAnim]] - initFrameWidth : 0)) * scale.x);
					atlasContainer.relativeY = -(daOffset[1] * scale.y);
				}
				else
				{
					atlasContainer.relativeX = -(daOffset[0] * scale.x);
					atlasContainer.relativeY = -(daOffset[1] * scale.y);
				}
			}

			atlasContainer.x = x + atlasContainer.relativeX;
			atlasContainer.y = y + atlasContainer.relativeY;

			atlasContainer.playAtlasAnim(animRedirect[daAnim], Force, Frame);
			curAtlasAnim = AnimName;
			frameWidth = atlasContainer.frameWidth;
			frameHeight = atlasContainer.frameHeight;
			updateHitbox();

			if (curCharacter == 'gf')
			{
				if (AnimName == 'singLEFT')
				{
					danced = true;
				}
				else if (AnimName == 'singRIGHT')
				{
					danced = false;
				}

				if (AnimName == 'singUP' || AnimName == 'singDOWN')
				{
					danced = !danced;
				}
			}
		}
		else if (!isModel)
		{
			var daAnim:String = AnimName;
			if (AnimName.endsWith('miss') && animation.getByName(AnimName) == null)
			{
				daAnim = AnimName.substring(0, AnimName.length - 4);
				color = 0x5462bf;
			}
			else
				color = 0xffffff;

			animation.play(daAnim, Force, Reversed, Frame);

			updateHitbox();

			var daOffset = animOffsets.get(animation.curAnim.name);
			if (animOffsets.exists(animation.curAnim.name))
			{
				if (initFrameWidth > -1)
					offset.set(((facing != initFacing ? -1 : 1) * daOffset[0] + (facing != initFacing ? frameWidth - initFrameWidth : 0)) * scale.x + offset.x,
						daOffset[1] * scale.y + offset.y);
				else
					offset.set(daOffset[0] * scale.x + offset.x, daOffset[1] * scale.y + offset.y);
			}
			else
				offset.set(0, 0);

			if (curCharacter == 'gf')
			{
				if (AnimName == 'singLEFT')
				{
					danced = true;
				}
				else if (AnimName == 'singRIGHT')
				{
					danced = false;
				}

				if (AnimName == 'singUP' || AnimName == 'singDOWN')
				{
					danced = !danced;
				}
			}
		}

		if (AnimName.contains('sing'))
			canAutoIdle = true;
	}

	public function addOffset(name:String, x:Float = 0, y:Float = 0)
	{
		animOffsets[name] = [x, y];
	}

	function animationEnd(name:String)
	{
		if (isModel)
		{
		}
		else
		{
			var theAnim = (atlasActive ? getCurAnim() : name);
			switch (curCharacter)
			{
				case "dad" | "mom" | "mom-car" | "bf-car":
					if (!theAnim.contains('miss'))
					{
						playAnim(theAnim, true, false, getFrameCount(theAnim) - 4);
					}

				case "bf" | "bf-christmas":
					if (theAnim.contains("miss"))
					{
						playAnim(theAnim, true, false, getFrameCount(theAnim) - 4);
					}

				case "monster-christmas" | "monster":
					switch (theAnim)
					{
						case "idle":
							playAnim(theAnim, false, false, 10);
						case "singUP":
							playAnim(theAnim, false, false, 8);
						case "singDOWN":
							playAnim(theAnim, false, false, 7);
						case "singLEFT":
							playAnim(theAnim, false, false, 5);
						case "singRIGHT":
							playAnim(theAnim, false, false, 6);
					}
			}
		}
		var theAnim = (atlasActive ? getCurAnim() : name);
		if (theAnim == 'dodge' || theAnim == 'hit' || theAnim == 'attack')
		{
			canAutoIdle = true;
			idleEnd();
		}
	}

	public function getCurAnim()
	{
		if (curCharacter == 'nothing')
			return "";

		if (isModel)
		{
			if (model != null && model.fullyLoaded)
				return model.currentAnim;
			else
				return "";
		}
		else if (atlasActive)
		{
			return curAtlasAnim;
		}
		else
			return animation.curAnim.name;
	}

	public function getFrameCount(name:String)
	{
		if (atlasActive)
		{
			return atlasContainer.maxIndex[animRedirect[name]] + 1;
		}
		else if (!isModel)
		{
			return animation.getByName(name).numFrames;
		}
		return -1;
	}

	public function getCurAnimFinished()
	{
		if (atlasActive)
			return atlasContainer.curAnimFinished;
		else
			return animation.curAnim.finished;
	}

	public function animExists(anim:String)
	{
		if (isModel)
		{
			if (model != null && model.fullyLoaded)
				return model.animationSet.hasAnimation(anim);
			else
				return false;
		}
		else if (atlasActive)
		{
			return atlasContainer.animList.contains(animRedirect[anim]);
		}
		else
			return animation.getByName(anim) != null;
	}

	override public function updateHitbox():Void
	{
		width = Math.abs(scale.x) * frameWidth;
		height = Math.abs(scale.y) * frameHeight;
		if (!atlasActive)
		{
			offset.set(-0.5 * (width - frameWidth), -0.5 * (height - frameHeight));
			centerOrigin();
		}
	}

	function setAtlasAnim(name:String, animName:String, looping:Bool = false)
	{
		animRedirect[name] = animName;
		atlasContainer.setLooping(animName, looping);
		atlasContainer.onlyTheseAnims.push(animName);
	}

	public function tryLoadModel()
	{
		if (!isModel)
			return;
		if (modelMutex)
			return;
		if (isModel && beganLoading)
			return;
		if (isModel && !beganLoading)
		{
			beganLoading = true;
			modelMutex = true;
			model = new ModelThing(this);
			modelMutexThing = model;
		}
	}

	override public function destroy()
	{
		if (isModel)
		{
			if (modelMutexThing == model)
			{
				modelMutexThing = null;
				modelMutex = false;
			}
			if (model != null)
				model.destroy();
			model = null;
			if (modelView != null)
				modelView.destroy();
			modelView = null;
			if (animSpeed != null)
			{
				animSpeed.clear();
				animSpeed = null;
			}
		}
		if (animRedirect != null)
		{
			animRedirect.clear();
			animRedirect = null;
		}
		if (animRedirect != null)
		{
			animRedirect.clear();
			animRedirect = null;
		}
		// atlasContainer = FlxDestroyUtil.destroy(atlasContainer);
		super.destroy();
	}
}
