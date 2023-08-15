## Introduction
[Pocket](https://github.com/achenglike/Pocket) 和 [Pocket Sources](https://github.com/achenglike/PocketSources) 两个项目构成了要实现的Pocket工程。

* Pocket
[Pocket](https://github.com/achenglike/Pocket) 应用主体，实现对了对要整合的内容的下载、存储、展示、打标签等功能。是一个独立可运行的应用。

* Pocket sources
[Pocket](https://github.com/achenglike/Pocket) 应用用到的数据源，里面提供针对网站的内容的解析器代码。知识一个仓库。

## Contributing

### Pocket
[Pocket](https://github.com/achenglike/Pocket) 是基于flutter开发的项目，UI设计上使用了Material Design 3.0的设计风格。
以下是Pocket使用到的一些开源库，从中你可以了解到Pocket的技术栈。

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

对项目的改进UI上要遵循Material Design 3.0的设计风格，代码上要遵循flutter的规范。

### Pocket sources
Pocket sources是一个js实现的内容解析节点的集合。config.json 中提供了节点的信息：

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
* id: 节点的唯一标识，可以用非数字的字符串，但是要保证唯一性。
* name: 节点的名称，用于在UI上展示。
* description: 节点的描述，用于在UI上展示。
* triggerRegex: 触发节点的正则表达式，当收藏内容时，如果网页的url匹配了这个正则表达式，那么就会触发这个节点。
* parseAsset: 节点的解析脚本，这个脚本会在[Pocket](https://github.com/achenglike/Pocket)中执行，用于解析网页的内容。
* entryMethod: 节点的入口方法，`parseAsset`中的脚本的入口方法。方法名要和节点有关系，保持唯一性。(比如节点是http://demo.com，那么入口方法就可以命名为demo_process)
* updateTime: 节点的更新时间，用于在UI上展示。
* versionCode: 节点的版本号，用于在UI上展示，可用于版本更新。

** 解析脚本说明 **
下面是一个解析脚本的例子：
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

demo_process:入口方法名[Pocket](https://github.com/achenglike/Pocket)在触发此节点时调用，传入的data(json对象)，包含了网页的url，重定向的url，网页的标题，网页的html内容。
* url 触发节点的url。
* redirect_url 重定向的url，有可能和 url 一样。
* title 网页的标题，可能取不到或者是一个通用的网站名称，比如“新闻”，最好不要直接作为返回数据中的title。
* html 网页的html内容。

返回的数据是一个json对象，包含了网页的标题，描述，封面，图片，视频，文件等信息，这就是要返回给[Pocket](https://github.com/achenglike/Pocket)的数据结构。
* title: 内容的标题。
* description: 内容的正文。
* richText: description 内容是否是富文本。
* cover: 内容的封面。
* imgs: 内容中包含的图片地址。如果description是富文本，要与description中的图片地址一致。
* videos: 内容中包含的图片地址。如果description是富文本，要与description中的视频地址一致。
* files: 内容中包含的文件地址。如果description是富文本，要与description中的视频地址一致。

> imgs, videos, files 中的地址在富文本的情况下，要和description中的图片地址一致，这样才能在[Pocket](https://github.com/achenglike/Pocket)中存在多媒体内容，再构建展示。
> imgs, videos, files 中的地址需要是绝对地址。
> 如果imgs(包括videos, files) 的内容有很强的校验，导致无法直接下载图片，可以考虑代理资源地址，这样记得imgs和description中的图片地址都要修改，保持一致。

高级用法：
解析脚本中可以直接调用接口:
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
这样可以把解析服务放到服务器，来解决一些复杂的，强校验逻辑的解析问题。最后记得返回的数据结构要和上面的一致。

## Warning
* 应用开发的目的是为了学习和交流，不要用于商业用途，否则后果自负。
* 提供的节点解析有可能会存在一些版权问题，提交的pr也会进行审核，如果发现有版权问题，会拒绝。
* 不介意大家自行构建解析服务。[Pocket](https://github.com/achenglike/Pocket)提供了解析服务的接口配置。