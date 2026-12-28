package;

import lime.utils.Assets;
import lime.utils.AssetType;
import sys.FileSystem;
import sys.io.File;
import haxe.io.Path;

class AssetExtractor
{
	public static function extractIfNeeded(targetRoot:String):Void
	{
		if (targetRoot == null || targetRoot == '')
			return;

		if (!StringTools.endsWith(targetRoot, '/'))
			targetRoot += '/';

		try
		{
			if (!FileSystem.exists(targetRoot))
				createDirRecursive(targetRoot);

			var libraries:Array<String> = ['default', 'songs', 'week_assets', 'videos'];
			for (libName in libraries)
			{
				var lib = Assets.getLibrary(libName);
				if (lib == null)
					continue;

				for (asset in lib.list(null))
				{
					if (StringTools.startsWith(asset, 'assets/') || StringTools.startsWith(asset, 'mods/'))
					{
						var outPath:String = targetRoot + asset;
						var dirPath:String = Path.directory(outPath);

						if (!FileSystem.exists(dirPath))
							createDirRecursive(dirPath);

						if (!FileSystem.exists(outPath))
						{
							var bytes = lib.getBytes(asset);
							if (bytes == null && lib.exists(asset, AssetType.TEXT))
							{
								var txt:String = lib.getText(asset);
								if (txt != null)
									bytes = haxe.io.Bytes.ofString(txt);
							}
							if (bytes != null)
								File.saveBytes(outPath, bytes);
						}
					}
				}
			}
		}
		catch (e:Dynamic)
		{
			trace('AssetExtractor error: ' + e);
		}
	}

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
