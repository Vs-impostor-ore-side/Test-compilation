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

			if (!FileSystem.exists(targetRoot + 'mods'))
				createDirRecursive(targetRoot + 'mods');

			// Если папка assets/fonts уже есть, не распаковываем повторно
			if (FileSystem.exists(targetRoot + 'assets/fonts'))
				return;

			var apkPath:String = getApkPath();
			if (apkPath == null || apkPath == '' || !FileSystem.exists(apkPath))
				return;

			var input = File.read(apkPath, true);
			var reader = new Reader(input);
			var entries = reader.read();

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
			var getActivity = JNI.createStaticMethod('org/haxe/extension/Extension', 'getMainActivity', '()Landroid/app/Activity;');
			var activity = getActivity();
			if (activity != null)
			{
				var getPackageCodePath = JNI.createMemberMethod('android/content/ContextWrapper', 'getPackageCodePath', '()Ljava/lang/String;');
				return getPackageCodePath(activity);
			}
		}
		catch (e:Dynamic) {}

		// Запасной поиск base.apk в /data/app/
		try
		{
			var pkg:String = lime.app.Application.current.meta.get('packageName');
			if (FileSystem.exists('/data/app'))
			{
				for (dir in FileSystem.readDirectory('/data/app'))
				{
					if (StringTools.startsWith(dir, pkg))
					{
						var p1:String = '/data/app/' + dir + '/base.apk';
						if (FileSystem.exists(p1))
							return p1;
					}
					var sub:String = '/data/app/' + dir;
					if (FileSystem.isDirectory(sub))
					{
						for (subDir in FileSystem.readDirectory(sub))
						{
							if (StringTools.startsWith(subDir, pkg))
							{
								var p2:String = sub + '/' + subDir + '/base.apk';
								if (FileSystem.exists(p2))
									return p2;
							}
						}
					}
				}
			}
		}
		catch (e:Dynamic) {}

		return '';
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
