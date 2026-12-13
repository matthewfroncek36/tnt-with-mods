package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

using StringTools;

class BobnBosipStoryMenuState extends FlxState
{
	var songList:Array<String> = ['Jump-In', 'Swing', 'Split', 'Groovy-Brass', 'Conscience', 'Intertwined', 'Yap-Squad', 'Copy-Cat', 'Jump-Out', 'Oblique-Fracture', 'Sans-x-Split', 'Ronald-McDonald-Slide', 'Jump-InEX', 'SwingEX', 'SplitEX', 'Groovy-BrassEX', 'ConscienceEX', 'IntertwinedEX', 'Yap-SquadEX', 'Copy-CatEX', 'Jump-OutEX', 'Oblique-FractureEX', 'Sans-x-SplitEX', 'Ronald-McDonald-SlideEX', 'Game-Over-EX'];
	var songButtons:FlxTypedGroup<FlxSprite>;
	var songLabels:FlxTypedGroup<FlxText>;
	var bgSprite:FlxSprite;

	override function create()
	{
		persistentUpdate = persistentDraw = true;

		var backdrop = new FlxSprite(0, 0).loadGraphic(Paths.image('storymenu/backgroundSky'));
		backdrop.antialiasing = true;
		add(backdrop);

		var title = new FlxText(FlxG.width * 0.5, 40, 0, 'BOB AND BOSIP');
		title.setFormat(Paths.font("bungee"), 48, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.screenCenter(X);
		add(title);

		songButtons = new FlxTypedGroup<FlxSprite>();
		songLabels = new FlxTypedGroup<FlxText>();
		add(songButtons);
		add(songLabels);

		for (i in 0...songList.length)
		{
			var btn = new FlxSprite(0, 0).makeGraphic(500, 28, 0x66000000);
			btn.antialiasing = true;
			btn.screenCenter(X);
			btn.y = 140 + i * 28;
			btn.alpha = 0.5;
			songButtons.add(btn);

			var label = new FlxText(0, 0, 480, songList[i]);
			label.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			label.screenCenter(X);
			label.y = btn.y + 4;
			songLabels.add(label);
		}

		var backBtn = new FlxSprite(0, FlxG.height - 40).makeGraphic(200, 40, FlxColor.RED);
		backBtn.antialiasing = true;
		backBtn.screenCenter(X);
		add(backBtn);

		var backLabel = new FlxText(0, FlxG.height - 40 + 8, 180, 'BACK');
		backLabel.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		backLabel.screenCenter(X);
		add(backLabel);

		super.create();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		var mx:Float = FlxG.mouse.x;
		var my:Float = FlxG.mouse.y;

		for (i in 0...songButtons.length)
		{
			var btn = songButtons.members[i];
			var hovered = mx > btn.x && mx < btn.x + btn.width && my > btn.y && my < btn.y + btn.height;
			btn.alpha = hovered ? 0.8 : 0.5;

			if (hovered && FlxG.mouse.justPressed)
			{
				launchSong(songList[i]);
			}
		}

		if (FlxG.mouse.justPressed)
		{
			var backX:Float = FlxG.width / 2 - 100;
			var backY:Float = FlxG.height - 40;
			if (mx > backX && mx < backX + 200 && my > backY && my < backY + 40)
			{
				FlxG.switchState(new MainMenuState());
			}
		}
	}

	function launchSong(song:String)
	{
		var folder:String = song.toLowerCase();
		PlayState.SONG = Song.loadFromJson(folder, folder);
		PlayState.isStoryMode = true;
		PlayState.curDifficulty = 1;
		PlayState.returnLocation = "main";
		PlayState.storyWeek = 1;
		PlayState.overridePlayer1 = "bf";
		PlayState.overridePlayer2 = getOpponent(song);
		FlxG.switchState(new PlayState());
	}

	function getOpponent(song:String):String
	{
		var s:String = song.toLowerCase();
		switch (s)
		{
			case 'jump-in': return 'bob-bnb';
			case 'swing': return 'bosip';
			case 'split': return 'amor';
			case 'groovy-brass': return 'bluskys';
			case 'conscience': return 'minishoey';
			case 'intertwined': return 'ash';
			case 'yap-squad': return 'jghost';
			case 'copy-cat': return 'bob-cool';
			case 'jump-out': return 'gloopy';
			case 'oblique-fracture': return 'amor';
			case 'sans-x-split': return 'amor';
			case 'ronald-mcdonald-slide': return 'ronsip';
			case 'jump-inex': return 'bob-bnb';
			case 'swingex': return 'bosip';
			case 'splitex': return 'amor';
			case 'groovy-brassex': return 'bluskys';
			case 'conscienceex': return 'minishoey';
			case 'intertwinedex': return 'ash';
			case 'yap-squadex': return 'jghost';
			case 'copy-catex': return 'bob-cool';
			case 'jump-outex': return 'gloopy';
			case 'oblique-fractureex': return 'amor';
			case 'sans-x-splitex': return 'amor';
			case 'ronald-mcdonald-slideex': return 'ronsip';
			case 'game-over-ex': return 'deadbf';
		}
		return 'dad';
	}

	override public function destroy()
	{
		super.destroy();
	}
}
