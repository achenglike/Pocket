## Introduction
The [Pocket](https://github.com/achenglike/Pocket) and [Pocket Sources](https://github.com/achenglike/PocketSources) projects together form the foundation of the Pocket project to be implemented.

* Pocket
  The [Pocket](https://github.com/achenglike/Pocket) application core implements functions such as downloading, storing, displaying, and tagging the content to be aggregated. It is a standalone and runnable application.

* Pocket sources
  The data sources used by the [Pocket](https://github.com/achenglike/Pocket) application contain parser code for website content. It serves as a repository specifically for parsing content from websites.

## Contributing

### Pocket
[Pocket](https://github.com/achenglike/Pocket) is a project developed using Flutter, and its UI design follows the Material Design 3.0 style.

Here are some open-source libraries used in [Pocket](https://github.com/achenglike/Pocket), which provide insight into the project's technology stack.

  [retrofit](https://pub.dev/packages/retrofit)
  [flutter_bloc](https://pub.dev/packages/flutter_bloc)
  [flutter_hooks](https://pub.dev/packages/flutter_hooks)
  [get_it](https://pub.dev/packages/get_it)
  [flutter_js](https://pub.dev/packages/flutter_js)
  [fluro](https://pub.dev/packages/fluro)
  [get_storage](https://pub.dev/packages/get_storage)
  [flutter_inappwebview](https://pub.dev/packages/flutter_inappwebview)
  [path_provider](https://pub.dev/packages/path_provider)
  [dio](https://pub.dev/packages/dio)
  [flutter_widget_from_html](https://pub.dev/packages/flutter_widget_from_html)
  [shelf](https://pub.dev/packages/shelf)
  [isar](https://pub.dev/packages/isar)

Improvements to the project's UI should adhere to the design principles of Material Design 3.0, while the code should follow Flutter's coding conventions.

### Pocket sources
[Pocket Sources](https://github.com/achenglike/PocketSources) is a collection of content parsing nodes implemented in JavaScript. The `config.json` file provides information about these nodes:

```
{
	"extensions":[
		...
		{	"id": "wb4",
			"name": "demo宇宙",
			"description": "解析x宇宙内容",
			"triggerRegex": "https?://demoworld\\.com/[0-9]+/[0-9]+",
			"parseAsset": "https://...../demo.js",
			"entryMethod": "demo_process",
			"updateTime": "2023-07-27T20:39:03Z",
			"versionCode": 1
		},
		...
	]
}
```
* id: Node's unique identifier, which can be a non-numeric string, but must ensure uniqueness.
* name: Node's name, used for display in the UI.
* description: Node's description, used for display in the UI.
* triggerRegex: Regular expression that triggers the node. When content is being collected, if the URL of the webpage matches this regular expression, the corresponding node will be triggered.
* parseAsset: Node's parsing script, which will be executed in [Pocket](https://github.com/achenglike/Pocket) to parse the content of the webpage.
* entryMethod: Node's entry method, the entry method for the script in parseAsset. The method name should be related to the node and maintain uniqueness. (For example, if the node is http://demo.com, the entry method can be named demo_process).
* updateTime: Node's update time, used for display in the UI.
* versionCode: Node's version number, used for display in the UI and can be used for version updates.

** Explanation of the parsing script **
Below is an example of a parsing script:
```
function demo_process(data){
    // url, redirect_url, title, html
    var title = data.title;
    var html = data.html;
    var redirectUrl = data.redirect_url;

    // title
    var titleRegex = /"status_title": "(.+)",/;
    var titleMatch = titleRegex.exec(html);
    if (titleMatch && titleMatch.length >= 2) {
        title = titleMatch[1];
    }

    // regex take description
    var regexDesc = /"text": "(.+)",/i;
    var descMatch = regexDesc.exec(html);
    var description = '';
    if (descMatch && descMatch.length >= 2) {
        description = descMatch[1];
    }

    // regex take image urls
    var regexImg = /"pics":([\s\S]+?])/gi;
    var imageUrls = [];
    var picsMatch = regexImg.exec(html);
    if (picsMatch && picsMatch.length >= 2) {
        var pics = JSON.parse(picsMatch[1]);
        imageUrls = pics.map((e) => e.large.url);
    }

    // regex take cover
    var cover = "";
    var regexCover = /"page_pic":([\s\S]*?})/gi;
    var coverMatch = regexCover.exec(html);
    if (coverMatch && coverMatch.length >= 2) {
        cover = JSON.parse(coverMatch[1]).url;
    }


    // regex take video url
    var videoUrls = [];
    var regexVideo = /"stream_url_hd": "(.+)",/i;
    var matchVideo = regexVideo.exec(html);
    if (matchVideo && matchVideo.length >= 2) {
       videoUrls.push(matchVideo[1]);
    }
    console.log("videoUrls: " + videoUrls);

    var result = {
        title: title,
        description: description,
        richText: false,
        cover: cover,
        imgs: imageUrls,
        videos: videoUrls,
        files: [],
    }
    return new Promise( (resolve, reject) => {
        resolve(JSON.stringify(result));
    });
}
```

demo_process: Entry Method. In [Pocket](https://github.com/achenglike/Pocket) this method is invoked when this node is triggered. It receives data (a JSON object) as input, which includes information about the webpage's URL, redirected URL, webpage title, and HTML content.
* url: Trigger Node URL.
* redirect_url: Redirect URL, which may be the same as the URL.
* title: Web page title, which might not be retrievable or could be a generic website name like "News". It's recommended not to directly use it as the returned title in the data.
* html: HTML content of the web page.


The returned data is a JSON object containing information such as the web page's title, description, cover image, images, videos, files, and more. This is the data structure that needs to be returned to [Pocket](https://github.com/achenglike/Pocket).
* title: The title of the content.
* description: The main text content of the content.
* richText: A boolean indicating whether the description content is in rich text format.
* cover: The cover image of the content.
* imgs:  The list of image addresses included in the content. If description is in rich text format, these should match the image addresses in the description.
* videos: The list of video addresses included in the content. If description is in rich text format, these should match the video addresses in the description.
* files: The list of file addresses included in the content. If description is in rich text format, these should match the file addresses in the description.

> In the case of rich text content, the addresses in imgs, videos, and files should match the image addresses, video addresses, and file addresses respectively in the description. This ensures that multimedia content can be properly displayed and constructed for presentation in [Pocket](https://github.com/achenglike/Pocket).
> The addresses in imgs, videos, and files should be absolute URLs.
> If there are strong validation requirements for the content in imgs (including videos and files), which prevent direct downloading of the resources, you can consider using proxy URLs for the resource addresses. In this case, make sure to modify both the URLs in imgs and the image URLs in the description to match the proxy URLs, ensuring consistency.

*Advanced Usage*
The parsing script can directly call APIs:
```
try {
      const response = await fetch('https://proxy.proxy?target=https://www.baidu.com');
      const body = await response.json();
      if (response.status === 200) {
        sendMessage('onRequestSuccess', JSON.stringify(body));
      } else {
        sendMessage('onRequestFailure', JSON.stringify(body));
      }
    } catch(e) {
      console.log(e.message);
      sendMessage('onError', e.message);
    }
```
This way, you can place the parsing service on a server to address complex parsing issues with stringent validation logic. Just remember that the returned data structure should remain consistent with the one mentioned above.

## Warning
* The purpose of app development is for learning and communication purposes only. It should not be used for commercial purposes. Otherwise, the consequences will be at your own risk.
* The provided node parsing might have potential copyright issues. Pull requests will also be reviewed, and if any copyright problems are identified, they will be rejected.
* We don't mind if everyone builds their own parsing service. [Pocket](https://github.com/achenglike/Pocket) provides the configuration for set your self `config.json` .