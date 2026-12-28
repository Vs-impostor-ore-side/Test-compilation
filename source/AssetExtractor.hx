package;

import lime.utils.Assets;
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

		if (!FileSystem.exists(targetRoot))
			createDirRecursive(targetRoot);

		for (asset in Assets.list())
		{
			if (StringTools.startsWith(asset, 'assets/') || StringTools.startsWith(asset, 'mods/'))
			{
				var outPath:String = targetRoot + asset;
				var dirPath:String = Path.directory(outPath);

				if (!FileSystem.exists(dirPath))
					createDirRecursive(dirPath);

				if (!FileSystem.exists(outPath))
				{
					var bytes = Assets.getBytes(asset);
					if (bytes != null)
						File.saveBytes(outPath, bytes);
				}
			}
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
