## Introduction
The [Pocket](https://github.com/AGMAIL/Pocket) and [Pocket Sources](https://github.com/AGMAIL/PocketSources) projects together form the foundation of the Pocket project to be implemented.

* Pocket
  The [Pocket](https://github.com/AGMAIL/Pocket) application core implements functions such as downloading, storing, displaying, and tagging the content to be aggregated. It is a standalone and runnable application.

* Pocket sources
  The data sources used by the [Pocket](https://github.com/AGMAIL/Pocket) application contain parser code for website content. It serves as a repository specifically for parsing content from websites.

## Contributing

### Pocket
[Pocket](https://github.com/AGMAIL/Pocket) is a project developed using Flutter, and its UI design follows the Material Design 3.0 style.

Here are some open-source libraries used in [Pocket](https://github.com/AGMAIL/Pocket), which provide insight into the project's technology stack.

  * [retrofit](https://pub.dev/packages/retrofit)
  * [flutter_bloc](https://pub.dev/packages/flutter_bloc)
  * [flutter_hooks](https://pub.dev/packages/flutter_hooks)
  * [get_it](https://pub.dev/packages/get_it)
  * [flutter_js](https://pub.dev/packages/flutter_js)
  * [fluro](https://pub.dev/packages/fluro)
  * [get_storage](https://pub.dev/packages/get_storage)
  * [flutter_inappwebview](https://pub.dev/packages/flutter_inappwebview)
  * [path_provider](https://pub.dev/packages/path_provider)
  * [dio](https://pub.dev/packages/dio)
  * [shelf](https://pub.dev/packages/shelf)
  * [isar](https://pub.dev/packages/isar)

Improvements to the project's UI should adhere to the design principles of Material Design 3.0, while the code should follow Flutter's coding conventions.

### Pocket sources
[Pocket Sources](https://github.com/AGMAIL/PocketSources) is a collection of content parsing nodes implemented in JavaScript. The `config.json` file provides information about these nodes:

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
* **id**: Node's unique identifier, which can be a non-numeric string, but must ensure uniqueness.
* **name**: Node's name, used for display in the UI.
* **description**: Node's description, used for display in the UI.
* **triggerRegex**: Regular expression that triggers the node. When content is being collected, if the URL of the webpage matches this regular expression, the corresponding node will be triggered.
* **parseAsset**: Node's parsing script, which will be executed in [Pocket](https://github.com/AGMAIL/Pocket) to parse the content of the webpage.
* **entryMethod**: Node's entry method, the entry method for the script in parseAsset. The method name should be related to the node and maintain uniqueness. (For example, if the node is http://demo.com , the entry method can be named demo_process).
* **updateTime**: Node's update time, used for display in the UI.
* **versionCode**: Node's version number, used for display in the UI and can be used for version updates.

### Explanation of the parsing script
Below is an example of a parsing script:
```
async function demo_process(input){
    // The input parameter is the URL extracted from user-pasted content

    // browserHtml is the ability provided by the App to fetch web page content and some XHR requests
    var data = await sendMessage('browserHtml', JSON.stringify(input));
    data = JSON.parse(data);

    // From the data object, you can obtain url, redirect_url, title, html, and xhr (a collection of some XHR requests)
    var title = data.title;
    var html = data.html;
    var redirectUrl = data.redirect_url;

    // Use regular expressions to extract the title
    var titleRegex = /<title>([\s\S]*?)<\/title>/;
    var titleMatch = titleRegex.exec(html);
    if (titleMatch && titleMatch.length >= 2) {
        title = titleMatch[1];
    }

    // Use regular expressions to extract description
    ...

    var medias = []; // Collection of media nodes for images and videos (or files, currently not supported by the App)
    // Extract images in to the medias array
    var regexImg = /<div\s+class="gallery-container[^"]*">[\s\S]*?<img\s+src="(.*?)"/gi;
    var match;
    while ((match = regexImg.exec(html)) !== null) {
        medias.push(mediaNode(match[1], 'image'));
    }

    // Extract video in to the medias array
    var regexVideo = /<div class="video-container">\s*<video.*?src="(.*?)"/i;
    var matchVideo = regexVideo.exec(html);
    if (matchVideo && matchVideo.length >= 2) {
        medias.push(mediaNode(matchVideo[1], 'video'));
    }

    // Extract the cover image and store it as a separate media node
    var cover = '';
    var coverRegex = /<img[^>]*src="([^"]*)"[^>]*class="poster"/;
    var coverMatch = html.match(coverRegex);
    if (coverMatch  && coverMatch.length >= 2) {
      cover = mediaNode(coverMatch[1], 'image');
    }

    // If content extraction fails or is incomplete, report an error. Currently, only code 0 is considered a successful extraction.
    if (description == '' && medias.length == 0) {
        return JSON.stringify({
            code: 404,
            message: "Failed to retrieve content"
        });
    }

    // Build and return the data structure to the App. Code 0 indicates a successful extraction.
    var result = {
        data: {
            title: title,
            redirectUrl: data.redirect_url,
            description: description,
            richText: false,
            cover: cover,
            medias: medias,
        },
        code: 0,
        message: 'success'
    }
    return JSON.stringify(result);
}

// Build the structure of a media node
function mediaNode(url, type) {
    return {
        "url": url,
        "contentMainType": type,
    }
}
```

**demo_process:**
入口方法名[Pocket](https://github.com/AGMAIL/Pocket)在触发此节点时调用，传入的input(用户粘贴内容中提取到的url)
The entry method is called when [Pocket](https://github.com/AGMAIL/Pocket) trigger this node, and it receives the input (the URL extracted from user-pasted content) as an argument.

**sendMessage('browserHtml', url):**
The app provides web page parsing functionality, and the returned data includes the web page's URL, the redirected URL, the web page's title, the HTML content of the web page, and partially captured XHR (XMLHttpRequest) requests.
```
{
  url: ...,
  redirect_url: ...,
  title: ...,
  html: ...,
  xhr: ...
}
```
* **url**: The URL that triggers the node.
* **redirect_url**: The redirected URL, which may be the same as the URL.
* **title**: The title of the web page, which may be unavailable or a generic website name, such as "News." It's usually not recommended to use this as the title in the returned data.
* **html**: The HTML content of the web page.
* **xhr**: A collection of captured XMLHttpRequest (XHR) requests.

**Method Return Structure:**
```
{
  data: Success Data Structure,
  code: 0,
  message: 'success'
}
```

* **data**: Node storing data.
* **code**: The status code of this processing. Currently, only 0 represents success, while other values indicate failure. The App will provide a description in the message.
* **message**: A description of the processing result.

**Success Data Structure:**
```
{
  title: title,
  redirectUrl: data.redirect_url,
  description: description,
  richText: false,
  cover: cover,
  medias: medias,
}
```
返回的数据是一个json对象，包含了网页的标题，描述，封面，图片，视频，文件等信息，这就是要返回给[Pocket](https://github.com/AGMAIL/Pocket)的数据结构。
* **title**: 内容的标题。
* **description**: 内容的正文。
* **richText**: description 内容是否是富文本。
* **cover**: 内容的封面。
* **medias**: 内容中包含的图片、视频、文件节点。如果description是富文本，要与description中的地址一致。

> medias 中的地址在富文本的情况下，要和description中的图片地址一致，这样才能在[Pocket](https://github.com/AGMAIL/Pocket)中存在多媒体内容，再构建展示。
> medias 中的地址需要是绝对地址。


The success data is a JSON object containing information such as the web page's title, description, cover image, images, videos, files, and more. This is the data structure that needs to be returned to [Pocket](https://github.com/AGMAIL/Pocket).
* **title**: The title of the content.
* **description**: The main text content of the content.
* **richText**: A boolean indicating whether the description content is in rich text format.
* **cover**: The cover image of the content.
* **medias**: Nodes representing images, videos, or files contained in the content. If the description is rich text, it should be consistent with the addresses in the description.

> In the case of rich text content, the addresses in medias should match the addresses in the description. This ensures that multimedia content can be properly displayed and constructed for presentation in [Pocket](https://github.com/AGMAIL/Pocket).
> The addresses in medias should be absolute URLs.

**Media Node Structure:**
```
{
  "url": url,
  "contentMainType": type,
  "headers": {
    "accept": "*/*",
    "accept-encoding": "identity;q=1, *;q=0",
    "accept-language": "zh-CN,zh;q=0.9,ja;q=0.8,en;q=0.7,zh-TW;q=0.6,de;q=0.5,fr;q=0.4,ca;q=0.3,ga;q=0.2",
  },
  "ext": {"videoType": "videoAudio", "audioUrl": audioUrl}
}
```
* **url**：The multimedia address of the media file, which must be an absolute URL.

* **contentMainType**: The media file type can be `**image**, **video**, text, application, audio, unknown`. However, currently, the app only supports displaying images and videos. Other types will be handled as needed.

* **headers**: This is optional. If the URL requires special header information for the request, you can specify it here, and it will be included when making the request.

* **ext**: This is also optional and serves as an extension field. Currently, when the contentMainType is video, it might encounter situations like HLS (e.g., Pornhub) or separating audio and video (e.g., YouTube). Hence, the ext field provides additional details when contentMainType is video. When contentMainType is video, it checks the videoType within the ext field.
> videoType currently includes: 
  - single:default.The URL is a complete video address.
  - hls:In this case, the URL should be an M3U8 address. Refer to [pornhublink.js](https://github.com/AGMAIL/PocketSources/blob/main/pornhublink.js).
  - videoAudio:Audio and video are separated. The URL is the video address, and there's an additional audioUrl in the ext field for the audio address. Refer to [youtube.js](https://github.com/AGMAIL/PocketSources/blob/main/youtube.js).

**Advanced Usage**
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
* We don't mind if everyone builds their own parsing service. [Pocket](https://github.com/AGMAIL/Pocket) provides the configuration for set your self `config.json` .