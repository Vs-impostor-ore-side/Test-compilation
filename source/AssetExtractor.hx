package;

import sys.FileSystem;
import sys.io.File;
import haxe.io.Path;
import haxe.zip.Reader;
#if android
import lime.system.JNI;
#end

class AssetExtractor
{
	public static function extractIfNeeded(targetRoot:String):Void
	{
		#if android
		if (targetRoot == null || targetRoot == '')
			return;

		if (!StringTools.endsWith(targetRoot, '/'))
			targetRoot += '/';

		try
		{
			if (!FileSystem.exists(targetRoot))
				createDirRecursive(targetRoot);

			var apkPath:String = getApkPath();
			if (apkPath == null || apkPath == '' || !FileSystem.exists(apkPath))
				return;

			var input = File.read(apkPath, true);
			var entries = Reader.readZip(input);

			for (entry in entries)
			{
				var name:String = entry.fileName;
				if ((StringTools.startsWith(name, 'assets/') || StringTools.startsWith(name, 'mods/')) && !StringTools.endsWith(name, '/'))
				{
					var outPath:String = targetRoot + name;
					var dirPath:String = Path.directory(outPath);

					if (!FileSystem.exists(dirPath))
						createDirRecursive(dirPath);

					if (!FileSystem.exists(outPath))
					{
						var data = Reader.unzip(entry);
						if (data != null)
							File.saveBytes(outPath, data);
					}
				}
			}

			input.close();

			if (!FileSystem.exists(targetRoot + 'mods'))
				createDirRecursive(targetRoot + 'mods');
		}
		catch (e:Dynamic)
		{
			trace('AssetExtractor error: ' + e);
		}
		#end
	}

	#if android
	private static function getApkPath():String
	{
		try
		{
			var getActivity = JNI.createStaticMethod('org/haxe/extension/Extension', 'getContext', '()Landroid/content/Context;');
			var context = getActivity();
			var getPackageCodePath = JNI.createMemberMethod('android/content/Context', 'getPackageCodePath', '()Ljava/lang/String;');
			return getPackageCodePath(context);
		}
		catch (e:Dynamic)
		{
			return '';
		}
	}
	#end

	private static function createDirRecursive(path:String):Void
	{
		var parts:Array<String> = path.split('/');
		var current:String = '';
		for (part in parts)
		{
			if (part == '')
			{
				current += '/';
				continue;
			}
			current += (current == '' || StringTools.endsWith(current, '/') ? '' : '/') + part;
			if (!FileSystem.exists(current))
				FileSystem.createDirectory(current);
		}
	}
}
