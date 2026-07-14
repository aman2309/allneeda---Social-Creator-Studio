class CreateChallengeRequest {
  String? challengeType;
  String? question;
  String? coverImage;
  List<OptionRequest>? options;
  bool? allowMultipleAnswers;
  VsItemRequest? vsItem1;
  VsItemRequest? vsItem2;
  String? caption;
  String? hashtag;
  String? location;
  String? duration;
  String? privacy;
  bool? allowComments;
  bool? allowReuse;
  bool? aiGeneratedContent;
  bool? saveToDevice;
  bool? saveWithWatermark;
  bool? crossPost;
  String? challengeCategory;
  TaggedBusinessRequest? taggedBusiness;
  bool? isDraft;

  String? title;
  String? description;
  String? rewardTitle;
  String? rewardUsage;
  String? rules;

  CreateChallengeRequest({
    this.challengeType,
    this.question,
    this.coverImage,
    this.options,
    this.allowMultipleAnswers,
    this.vsItem1,
    this.vsItem2,
    this.caption,
    this.hashtag,
    this.location,
    this.duration,
    this.privacy,
    this.allowComments,
    this.allowReuse,
    this.aiGeneratedContent,
    this.saveToDevice,
    this.saveWithWatermark,
    this.crossPost,
    this.challengeCategory,
    this.taggedBusiness,
    this.isDraft,
    this.title,
    this.description,
    this.rewardTitle,
    this.rewardUsage,
    this.rules,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    void add(String key, dynamic value) {
      if (value != null) {
        json[key] = value;
      }
    }

    add("challengeType", challengeType);
    add("question", question);
    add("coverImage", coverImage);

    if (options != null) {
      json["options"] = options!.map((e) => e.toJson()).toList();
    }

    add("allowMultipleAnswers", allowMultipleAnswers);

    if (vsItem1 != null) {
      json["vsItem1"] = vsItem1!.toJson();
    }

    if (vsItem2 != null) {
      json["vsItem2"] = vsItem2!.toJson();
    }

    add("caption", caption);
    add("hashtag", hashtag);
    add("location", location);
    add("duration", duration);
    add("privacy", privacy);

    add("allowComments", allowComments);
    add("allowReuse", allowReuse);
    add("aiGeneratedContent", aiGeneratedContent);

    add("saveToDevice", saveToDevice);
    add("saveWithWatermark", saveWithWatermark);
    add("crossPost", crossPost);

    add("challengeCategory", challengeCategory);

    if (taggedBusiness != null) {
      json["taggedBusiness"] = taggedBusiness!.toJson();
    }
    add("title", title);
    add("title", description);
    add("rewardTitle", rewardTitle);
    add("rewardUsage", rewardUsage);
    add("rules", rules);
    add("isDraft", isDraft);

    return json;
  }
}

class OptionRequest {
  final String text;

  OptionRequest({
    required this.text,
  });

  Map<String, dynamic> toJson() {
    return {
      "text": text,
    };
  }
}

class VsItemRequest {
  String? image;
  String? title;

  VsItemRequest({
    this.image,
    this.title,
  });

  Map<String, dynamic> toJson() {
    return {
      "image": image,
      "title": title,
    };
  }
}

class TaggedBusinessRequest {
  String? name;

  TaggedBusinessRequest({
    this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
    };
  }
}