package;

import config.Config;
import openfl.system.System;
import flixel.FlxG;
import flixel.util.FlxColor;
import sys.FileSystem;
import openfl.display3D.Context3DTextureFormat;
import flixel.FlxGame;
import openfl.display.FPS;
import openfl.display.Sprite;

class Main extends Sprite
{
	public static var fpsDisplay:FPS_Mem;

	// #if web
	// 	var vHandler:VideoHandler;
	// #elseif desktop
	// 	var webmHandle:WebmHandler;
	// #end
	// public static var novid:Bool = Sys.args().contains("-novid");
	public static var novid = true;
	public static var flippymode:Bool = Sys.args().contains("-flippymode");

	public static var characters:Array<String> = [];
	public static var characterNames:Array<String> = [];
	public static var characterQuotes:Array<String> = [];
	public static var characterDesc:Array<String> = [];
	public static var characterCredits:Array<String> = [];
	public static var characterCampaigns:Map<String, Array<Array<String>>> = [];
	public static var characterColors:Map<String, FlxColor> = [];
	public static var charToSong:Map<String, String> = [];

	public static var lol:AudioStreamThing;

	public static function addCharacter(who:String, name:String, quote:String, desc:String, song:String, color:FlxColor = FlxColor.WHITE, ?credit:String)
	{
		characters.push(who);
		characterNames.push(name);
		characterQuotes.push(quote);
		characterDesc.push(desc);
		characterCredits.push(credit);
		characterColors[who] = color;
		charToSong[who] = song;
	}

	public static function setCampaign(who:String, campaign:Array<String>, difficulties:Array<String>)
	{
		var songs:Array<String> = [];
		var diffs:Array<String> = [];
		for (char in campaign)
		{
			songs.push(charToSong[char]);
			if (char == 'prisma2')
				campaign[campaign.indexOf('prisma2')] = 'prisma';
		}
		for (diff in difficulties)
		{
			switch (diff)
			{
				case 'normal':
					diffs.push("");
				default:
					diffs.push("-" + diff);
			}
		}

		characterCampaigns[who] = [songs, diffs, campaign];
	}

	public static function music(path:String, vol:Float = 1, looping = true)
	{
		if (lol != null)
		{
			lol.stop();
			lol.destroy();
		}
		lol = new AudioStreamThing(path);
		lol.volume = vol;
		lol.looping = looping;
		lol.play();
	}

	public static function unmusic()
	{
		if (lol != null)
		{
			lol.stop();
			lol.destroy();
		}
		lol = null;
	}

	public function new()
	{
		super();

		addChild(new FlxGame(0, 0, Startup, 144, 144, true)); // compat: flixel 5.6 FlxGame has no zoom arg

		openfl.Lib.current.stage.application.onExit.add(function(code)
		{
			AudioStreamThing.destroyEverything();
			deleteDirRecursively("assets/temp");
		});

		#if !mobile
		fpsDisplay = new FPS_Mem(10, 3, 0xFFFFFF);
		fpsDisplay.showFPS = true;
		addChild(fpsDisplay);
		switch (FlxG.save.data.fpsDisplayValue)
		{
			case 0:
				Main.fpsDisplay.showFPS = true;
				Main.fpsDisplay.showMem = true;
			case 1:
				Main.fpsDisplay.showFPS = true;
				Main.fpsDisplay.showMem = false;
			case 2:
				Main.fpsDisplay.showFPS = false;
		}
		#end

		// On web builds, video tends to lag quite a bit, so this just helps it run a bit faster.
		// #if web
		// VideoHandler.MAX_FPS = 30;
		// #end

		FlxG.signals.postStateSwitch.add(function()
		{
			System.gc();
			// cpp.vm.Gc.compact();
			// System.gc();
		});

		// FlxG.signals.preStateCreate.add(function(_)
		// {
		// 	Cashew.destroyAll();
		// });

		trace("-=Args=-");
		trace("novid: " + novid);
		trace("flippymode: " + flippymode);

		addCharacter("bf", "Boyfriend", "Beep.",
			"An up-and-coming singer trying to prove himself in front of his girlfriend and her parents. He may not be the sharpest tool in the shed, but he's got a knack for rap battles.",
			"Kickin", 0x31b0d1);
		addCharacter("dad", "Daddy Dearest", "Hands off my daughter.",
			"An ex-rockstar who has since settled down with Mommy Mearest. Currently spends his time trying to thwart the relationship between Boyfriend and his daughter.",
			"Demoniac", 0xaf66ce);
		addCharacter("spooky", "Skid & Pump", "It's spooky month!",
			"A pair of happy-go-lucky kids who love to celebrate the month of October. They tend to sing together. They also don't seem to ever take off their halloween costumes.",
			"Revenant", 0xffa245);
		addCharacter("pico", "Pico", "Don't worry, the safety's off.",
			"A crazed gunman or an assassin? Either way, he's got a firearm and he's not afraid to use it. Has a surprisingly deep voice despite his short stature.",
			"Trigger-Happy", 0xb7d855);
		addCharacter("mom", "Mommy Mearest", "Take care not to scratch the limo.",
			"A singer who's married to Daddy Dearest. She has a few henchman by her side and tends to cruise with them on her limo. Doesn't approve of the relationship between Boyfriend and her daughter.",
			"Playtime", 0xd8558e);
		addCharacter("lily", "Lily", "You're dinner tonight...literally.",
			"An amnesiac zombie who knows nothing but her name. In order to find her memory, she usually eats humans and travels around various towns.",
			"Zombie-Flower", 0xff99cc);

		// PORTED character colors for Freeplay transitions
		addCharacter("shaggy", "Shaggy", "...", "Ported character.", "Eruption", 0x33724a);
		addCharacter("rshaggy", "Red Shaggy", "...", "Ported character.", "Thunderstorm", 0xd11a1a);
		addCharacter("sshaggy", "Super Saiyan Shaggy", "...", "Ported character.", "SuperSaiyan", 0x33724a);
		addCharacter("pshaggy", "Phantom Shaggy", "...", "Ported character.", "GodEater", 0x4b3372);
		addCharacter("wbshaggy", "Shaggy (Green)", "...", "Ported character.", "Astral-Calamity", 0x000000);
		addCharacter("zshaggy", "Phantom Shaggy Z", "...", "Ported character.", "Talladega", 0x144800);
		addCharacter("spamton", "Spamton", "...", "Ported character.", "Big-Shot", 0x333333);
		addCharacter("bob", "Bob", "...", "Ported character.", "Sunshine", 0xcccccc);
		addCharacter("glitched-bob", "Glitched Bob", "...", "Ported character.", "Onslaught", 0x00ffcc);
		addCharacter("gloop-bob", "Gloop Bob", "...", "Ported character.", "Trouble", 0x66ff66);
		addCharacter("angrybob", "Angry Bob", "...", "Ported character.", "Withered", 0xff4444);
		addCharacter("hellbob", "Hell Bob", "...", "Ported character.", "Run", 0xff0000);
		addCharacter("ron", "Ron", "...", "Ported character.", "Ron", 0x8b7355);
		addCharacter("little-man", "Little Man", "...", "Ported character.", "LittleMan", 0xffe08a);
		addCharacter("pizza", "Pizza Man", "...", "Ported character.", "LittleMan", 0xffaa33);
		addCharacter("bob-bnb", "Bob (Bob and Bosip)", "...", "Ported character.", "JumpIn", 0xebdd44);
		addCharacter("bob-bnb-ex", "Bob EX", "...", "Ported character.", "JumpInEX", 0x2f2f2f);
		addCharacter("bosip", "Bosip", "...", "Ported character.", "Swing", 0xe18b38);
		addCharacter("bosip-ex", "Bosip EX", "...", "Ported character.", "SwingEX", 0x533d3a);
		addCharacter("amor", "Amor", "...", "Ported character.", "Split", 0xd73c92);
		addCharacter("amor-ex", "Amor EX", "...", "Ported character.", "SplitEX", 0x9e2947);
		addCharacter("bluskys", "Blu", "...", "Ported character.", "GroovyBrass", 0x4975ed);
		addCharacter("bluskys-ex", "Blu EX", "...", "Ported character.", "GroovyBrassEX", 0x4975ed);
		addCharacter("ash", "Ash", "...", "Ported character.", "Intertwined", 0xffffff);
		addCharacter("ash-ex", "Ash EX", "...", "Ported character.", "IntertwinedEX", 0xffffff);
		addCharacter("minishoey", "Mini", "...", "Ported character.", "Conscience", 0x7c68a0);
		addCharacter("minishoey-ex", "Mini EX", "...", "Ported character.", "ConscienceEX", 0x7c68a0);
		addCharacter("jghost", "JGhost", "...", "Ported character.", "YapSquad", 0xe18450);
		addCharacter("jghost-ex", "JGhost EX", "...", "Ported character.", "YapSquadEX", 0xe18450);
		addCharacter("bob-cool", "Bob (Cool)", "...", "Ported character.", "CopyCat", 0xffffff);
		addCharacter("bob-cool-ex", "Bob Cool EX", "...", "Ported character.", "CopyCatEX", 0xffffff);
		addCharacter("gloopy", "Gloopy", "...", "Ported character.", "JumpOut", 0xebdd44);
		addCharacter("gloopy-ex", "Gloopy EX", "...", "Ported character.", "JumpOutEX", 0xebdd44);
		addCharacter("ronsip", "RonSip", "...", "Ported character.", "RonaldMcDonaldSlide", 0xebdd44);
		addCharacter("ronsip-ex", "RonSip EX", "...", "Ported character.", "RonaldMcDonaldSlideEX", 0xebdd44);
		addCharacter("deadbf", "Dead BF", "...", "Ported character.", "GameoverEX", 0xffffff);

		addCharacter("atlanta", "Atlanta", "I'm pretty so-Fish-ticated myself!",
			"A literal fish out of water, she's trying her best to fit in with the land-dwellers. All while cracking fish puns in every sentence, she can be pretty obnoxious at times.",
			"Tune-A-Fish", 0x4c6b9b, "Ket Overkill");

		characterColors["gf"] = 0xa5004d;
		characterColors["prisma"] = 0x9fd5ed;
		characterColors["skid"] = 0xa2a2a2;
		characterColors["pump"] = 0xd57e00;
		characterColors["senpai"] = 0xfac146;
		characterColors["tankman"] = 0x383838;
		charToSong["prisma"] = "Fresnel";
		charToSong["prisma2"] = "SiO2";

		setCampaign("bf", ["spooky", "pico", "atlanta", "lily", "mom", "dad", "prisma2"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("dad", ["atlanta", "mom", "pico", "lily", "spooky", "bf", "prisma"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("spooky", ["lily", "bf", "pico", "mom", "dad", "atlanta", "prisma"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("pico", ["dad", "lily", "bf", "spooky", "atlanta", "mom", "prisma2"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("mom", ["pico", "dad", "spooky", "atlanta", "bf", "lily", "prisma"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("lily", ["bf", "atlanta", "dad", "mom", "pico", "spooky", "prisma2"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);
		setCampaign("atlanta", ["mom", "spooky", "bf", "dad", "lily", "pico", "prisma2"], ["easy", "easy", "normal", "normal", "hard", "hard", "normal"]);

		// PORTED alt story campaigns (per-mod trails; empty trail = menu plays char's signature song)
		setCampaign("shaggy", ["wbshaggy", "spamton", "sshaggy", "rshaggy", "shaggy", "pshaggy", "zshaggy"],
			["normal", "normal", "normal", "normal", "normal", "normal", "normal"]);
		setCampaign("bob", ["bob", "gloop-bob", "glitched-bob", "angrybob", "hellbob", "ron", "little-man"],
			["normal", "normal", "normal", "normal", "normal", "normal", "normal"]);
		setCampaign("bob-bnb", ["bob-bnb", "bosip", "amor", "bluskys", "ash", "minishoey", "jghost", "bob-cool", "gloopy", "ronsip"],
			["normal", "normal", "normal", "normal", "normal", "normal", "normal", "normal", "normal", "normal"]);
		setCampaign("rshaggy", [], []);
		setCampaign("sshaggy", [], []);
		setCampaign("pshaggy", [], []);
		setCampaign("wbshaggy", [], []);
		setCampaign("zshaggy", [], []);
		setCampaign("spamton", [], []);
		setCampaign("glitched-bob", [], []);
		setCampaign("gloop-bob", [], []);
		setCampaign("angrybob", [], []);
		setCampaign("hellbob", [], []);
		setCampaign("ron", [], []);
		setCampaign("little-man", [], []);
		setCampaign("pizza", [], []);
		setCampaign("bob-bnb-ex", [], []);
		setCampaign("bosip", [], []);
		setCampaign("bosip-ex", [], []);
		setCampaign("amor", [], []);
		setCampaign("amor-ex", [], []);
		setCampaign("bluskys", [], []);
		setCampaign("bluskys-ex", [], []);
		setCampaign("ash", [], []);
		setCampaign("ash-ex", [], []);
		setCampaign("minishoey", [], []);
		setCampaign("minishoey-ex", [], []);
		setCampaign("jghost", [], []);
		setCampaign("jghost-ex", [], []);
		setCampaign("bob-cool", [], []);
		setCampaign("bob-cool-ex", [], []);
		setCampaign("gloopy", [], []);
		setCampaign("gloopy-ex", [], []);
		setCampaign("ronsip", [], []);
		setCampaign("ronsip-ex", [], []);
		setCampaign("deadbf", [], []);
	}

	public static function changeFramerate(newRate:Int)
	{
		FlxG.updateFramerate = FlxG.drawFramerate = newRate;
	}

	public static function fpsSwitch()
	{
		if (Config.noFpsCap)
		{
			changeFramerate(999);
		}
		else
			changeFramerate(144);
	}

	static function deleteDirRecursively(path:String):Void
	{
		if (FileSystem.exists(path) && FileSystem.isDirectory(path))
		{
			var entries = FileSystem.readDirectory(path);
			if (entries != null)
			{
				for (entry in entries)
				{
					if (FileSystem.isDirectory(path + '/' + entry))
					{
						deleteDirRecursively(path + '/' + entry);
						FileSystem.deleteDirectory(path + '/' + entry);
					}
					else
					{
						FileSystem.deleteFile(path + '/' + entry);
					}
				}
				FileSystem.deleteDirectory(path);
			}
		}
	}
}
