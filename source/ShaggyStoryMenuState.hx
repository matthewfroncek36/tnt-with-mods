package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

using StringTools;

class ShaggyStoryMenuState extends FlxState
{
	var songList:Array<String> = ['Astral-Calamity', 'Big-Shot', 'Blast', 'Dissasembler', 'Eruption', 'God-Eater', 'Power-Link', 'Revenge', 'Final-destination', 'Kaio-Ken', 'Soothing-Power', 'Super-Saiyan', 'Talladega', 'Thunderstorm', "What's-New", 'Where-Are-You'];
	var songButtons:FlxTypedGroup<FlxSprite>;
	var songLabels:FlxTypedGroup<FlxText>;
	var curSelected:Int = 0;
	var bgSprite:FlxSprite;

	override function create()
	{
		persistentUpdate = persistentDraw = true;

		var backdrop = new FlxSprite(0, 0).loadGraphic(Paths.image('menubackgrounds/menu_stage'));
		backdrop.antialiasing = true;
		add(backdrop);

		var title = new FlxText(FlxG.width * 0.5, 40, 0, 'THE SHAGGY MOD');
		title.setFormat(Paths.font("bungee"), 48, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.screenCenter(X);
		add(title);

		songButtons = new FlxTypedGroup<FlxSprite>();
		songLabels = new FlxTypedGroup<FlxText>();
		add(songButtons);
		add(songLabels);

		for (i in 0...songList.length)
		{
			var btn = new FlxSprite(0, 0).makeGraphic(500, 35, 0x66000000);
			btn.antialiasing = true;
			btn.screenCenter(X);
			btn.y = 140 + i * 45;
			btn.alpha = 0.5;
			songButtons.add(btn);

			var label = new FlxText(0, 0, 480, songList[i]);
			label.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			label.screenCenter(X);
			label.y = btn.y + 5;
			songLabels.add(label);
		}

		var backBtn = new FlxSprite(0, FlxG.height - 60).makeGraphic(200, 40, FlxColor.RED);
		backBtn.antialiasing = true;
		backBtn.screenCenter(X);
		add(backBtn);

		var backLabel = new FlxText(0, FlxG.height - 60 + 8, 180, 'BACK');
		backLabel.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		backLabel.screenCenter(X);
		add(backLabel);

		super.create();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		// Handle mouse selection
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
			var backY:Float = FlxG.height - 60;
			if (mx > backX && mx < backX + 200 && my > backY && my < backY + 40)
			{
				FlxG.switchState(new MainMenuState());
			}
		}
	}

	function launchSong(song:String)
	{
		PlayState.SONG = Song.loadFromJson(song.toLowerCase(), song.toLowerCase());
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
		switch (song)
		{
			case 'astral-calamity': return 'wbshaggy';
			case 'big-shot': return 'spamton';
			case 'blast': return 'sshaggy';
			case 'dissasembler': return 'rshaggy';
			case 'eruption': return 'shaggy';
			case 'god-eater': return 'pshaggy';
			case 'kaio-ken': return 'sshaggy';
			case 'power-link': return 'rshaggy';
			case 'revenge': return 'matt';
			case 'final-destination': return 'shaggy-matt';
			case 'soothing-power': return 'rshaggy';
			case 'super-saiyan': return 'sshaggy';
			case 'talladega': return 'zshaggy';
			case 'thunderstorm': return 'rshaggy';
			case 'whats-new': return 'shaggy';
			case 'where-are-you': return 'shaggy';
		}
		return 'dad';
	}

	override public function destroy()
	{
		super.destroy();
	}
}
