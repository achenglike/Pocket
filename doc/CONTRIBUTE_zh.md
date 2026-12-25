## 介绍
[Pocket](https://github.com/achenglike/Pocket) 和 [Pocket Sources](https://github.com/achenglike/PocketSources) 两个项目构成了要实现的Pocket工程。

* Pocket
[Pocket](https://github.com/achenglike/Pocket) 应用主体，实现对了对要整合的内容的下载、存储、展示、打标签等功能。是一个独立可运行的应用。

* Pocket sources
[Pocket](https://github.com/achenglike/Pocket) 应用用到的数据源，里面提供针对网站的内容的解析器代码。知识一个仓库。

## Contributing

### Pocket
[Pocket](https://github.com/achenglike/Pocket) 是基于flutter开发的项目，UI设计上使用了Material Design 3.0的设计风格。
以下是Pocket使用到的一些开源库，从中你可以了解到Pocket的技术栈。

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
* **id**: 节点的唯一标识，可以用非数字的字符串，但是要保证唯一性。
* **name**: 节点的名称，用于在UI上展示。
* **description**: 节点的描述，用于在UI上展示。
* **triggerRegex**: 触发节点的正则表达式，当收藏内容时，如果网页的url匹配了这个正则表达式，那么就会触发这个节点。
* **parseAsset**: 节点的解析脚本，这个脚本会在[Pocket](https://github.com/achenglike/Pocket)中执行，用于解析网页的内容。
* **entryMethod**: 节点的入口方法，`parseAsset`中的脚本的入口方法。方法名要和节点有关系，保持唯一性。(比如节点是http://demo.com ，那么入口方法就可以命名为demo_process)。
* **updateTime**: 节点的更新时间，用于在UI上展示。
* **versionCode**: 节点的版本号，用于在UI上展示，可用于版本更新。

### 解析脚本说明

下面是一个解析脚本的例子：
```
async function demo_process(input){ // 入参是用户粘贴内容中提取到的url

    // browserHtml 是App提供的截取网页内容及部分xhr请求的能力
    var data = await sendMessage('browserHtml', JSON.stringify(input));
    data = JSON.parse(data);

    // 从data对象中可以得到url, redirect_url, title, html, xhr(部分xhr请求集合)
    var title = data.title;
    var html = data.html;
    var redirectUrl = data.redirect_url;

    // title 正则表达式提取title
    var titleRegex = /<title>([\s\S]*?)<\/title>/;
    var titleMatch = titleRegex.exec(html);
    if (titleMatch && titleMatch.length >= 2) {
        title = titleMatch[1];
    }

    // 正则表达式提取 description
    ...

    var medias = []; // 图片和视频(或者是文件，目前App未提供支持)的媒体节点集合
    // 针对图片集合类型的内容提取图片,放入到 medias
    var regexImg = /<div\s+class="gallery-container[^"]*">[\s\S]*?<img\s+src="(.*?)"/gi;
    var match;
    while ((match = regexImg.exec(html)) !== null) {
        medias.push(mediaNode(match[1], 'image'));
    }

    // 针对视频类型的内容提取视频地址,放入到 medias
    var regexVideo = /<div class="video-container">\s*<video.*?src="(.*?)"/i;
    var matchVideo = regexVideo.exec(html);
    if (matchVideo && matchVideo.length >= 2) {
        medias.push(mediaNode(matchVideo[1], 'video'));
    }

    // 提取封面，存放单独的媒体节点
    var cover = '';
    var coverRegex = /<img[^>]*src="([^"]*)"[^>]*class="poster"/;
    var coverMatch = html.match(coverRegex);
    if (coverMatch  && coverMatch.length >= 2) {
      cover = mediaNode(coverMatch[1], 'image');
    }

    // 发现提取内容失败或者不完整报错，目前只有code 0 认为是成功的
    if (description == '' && medias.length == 0) {
        return JSON.stringify({
            code: 404,
            message: "获取内容失败"
        });
    }

    // 构建数据返回结构给App， code 0  标识提取成功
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

// 构建媒体节点结构
function mediaNode(url, type) {
    return {
        "url": url,
        "contentMainType": type,
    }
}
```

**demo_process:**
   入口方法名[Pocket](https://github.com/achenglike/Pocket)在触发此节点时调用，传入的input(用户粘贴内容中提取到的url)

**sendMessage('browserHtml', url):**
   App提供的解析网页的功能，返回的数据包含了网页的url，重定向的url，网页的标题，网页的html内容，部分抓取到的xhr请求
```
{
  url: ...,
  redirect_url: ...,
  title: ...,
  html: ...,
  xhr: ...
}
```
* **url** 触发节点的url。
* **redirect_url** 重定向的url，有可能和 url 一样。
* **title** 网页的标题，可能取不到或者是一个通用的网站名称，比如“新闻”，最好不要直接作为返回数据中的title。
* **html** 网页的html内容。
* **xhr** 抓取到的XMLHttpRequest请求的集合。

**方法返回结构体:**
```
{
  data: 成功数据结构体,
  code: 0,
  message: 'success'
}
```
* **data**: 存放数据的节点。
* **code**: 本次处理的状态码，目前只有0代表成功，其它数值均任务失败，App会提示message的内容。
* **message**: 处理结果描述。

**成功数据结构体:**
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
返回的数据是一个json对象，包含了网页的标题，描述，封面，图片，视频，文件等信息，这就是要返回给[Pocket](https://github.com/achenglike/Pocket)的数据结构。
* **title**: 内容的标题。
* **description**: 内容的正文。
* **richText**: description 内容是否是富文本。
* **cover**: 内容的封面。
* **medias**: 内容中包含的图片、视频、文件节点。如果description是富文本，要与description中的地址一致。

> medias 中的地址在富文本的情况下，要和description中的图片地址一致，这样才能在[Pocket](https://github.com/achenglike/Pocket)中存在多媒体内容，再构建展示。
> medias 中的地址需要是绝对地址。

**媒体节点结构体:**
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
* **url**：媒体文件的多媒体地址，需要是绝对地址。

* **contentMainType**: 媒体文件类型可以为 `**image**,**video**,text,application,audio,unkonwn`，但是目前能在App展示的是image和video，有应用场景再处理剩余类型。

* **headers**: 非必填，请求url如果需要特殊的header信息，写到这里，会在请求的时候带上。

* **ext**: 非必填，扩展的字段，目前是因为 contentMainType 为video时，会遇到hls(P站)，音频视频是分开的(YouTube)，所有从扩展字段对视频信息进行了补充，当发现contentMainType为video时，回去读取ext对应的videoType。

> videoType 目前有:
  - single：默认值此，url就是一个完整的视频地址。
  - hls：这个时候url应该是一个M3U8地址， 参考[pornhublink.js](https://github.com/achenglike/PocketSources/blob/main/pornhublink.js)。
  - videoAudio：音视频分离，url为视频地址，ext中新增audioUrl为音频地址， 参考[youtube.js](https://github.com/achenglike/PocketSources/blob/main/youtube.js)。

**高级用法：**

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