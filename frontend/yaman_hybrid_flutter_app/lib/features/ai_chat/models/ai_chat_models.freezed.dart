// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_chat_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) {
  return _ChatMessage.fromJson(json);
}

/// @nodoc
mixin _$ChatMessage {
  int get chatId => throw _privateConstructorUsedError;
  int get userId => throw _privateConstructorUsedError;
  String get messageText => throw _privateConstructorUsedError;
  String? get replyText => throw _privateConstructorUsedError;
  String get modelUsed => throw _privateConstructorUsedError;
  int get tokensUsed => throw _privateConstructorUsedError;
  int get responseTimeMs => throw _privateConstructorUsedError;
  String get language => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ChatMessageCopyWith<ChatMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMessageCopyWith<$Res> {
  factory $ChatMessageCopyWith(
          ChatMessage value, $Res Function(ChatMessage) then) =
      _$ChatMessageCopyWithImpl<$Res, ChatMessage>;
  @useResult
  $Res call(
      {int chatId,
      int userId,
      String messageText,
      String? replyText,
      String modelUsed,
      int tokensUsed,
      int responseTimeMs,
      String language,
      String role,
      DateTime createdAt});
}

/// @nodoc
class _$ChatMessageCopyWithImpl<$Res, $Val extends ChatMessage>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? userId = null,
    Object? messageText = null,
    Object? replyText = freezed,
    Object? modelUsed = null,
    Object? tokensUsed = null,
    Object? responseTimeMs = null,
    Object? language = null,
    Object? role = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      replyText: freezed == replyText
          ? _value.replyText
          : replyText // ignore: cast_nullable_to_non_nullable
              as String?,
      modelUsed: null == modelUsed
          ? _value.modelUsed
          : modelUsed // ignore: cast_nullable_to_non_nullable
              as String,
      tokensUsed: null == tokensUsed
          ? _value.tokensUsed
          : tokensUsed // ignore: cast_nullable_to_non_nullable
              as int,
      responseTimeMs: null == responseTimeMs
          ? _value.responseTimeMs
          : responseTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatMessageImplCopyWith<$Res>
    implements $ChatMessageCopyWith<$Res> {
  factory _$$ChatMessageImplCopyWith(
          _$ChatMessageImpl value, $Res Function(_$ChatMessageImpl) then) =
      __$$ChatMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int chatId,
      int userId,
      String messageText,
      String? replyText,
      String modelUsed,
      int tokensUsed,
      int responseTimeMs,
      String language,
      String role,
      DateTime createdAt});
}

/// @nodoc
class __$$ChatMessageImplCopyWithImpl<$Res>
    extends _$ChatMessageCopyWithImpl<$Res, _$ChatMessageImpl>
    implements _$$ChatMessageImplCopyWith<$Res> {
  __$$ChatMessageImplCopyWithImpl(
      _$ChatMessageImpl _value, $Res Function(_$ChatMessageImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? userId = null,
    Object? messageText = null,
    Object? replyText = freezed,
    Object? modelUsed = null,
    Object? tokensUsed = null,
    Object? responseTimeMs = null,
    Object? language = null,
    Object? role = null,
    Object? createdAt = null,
  }) {
    return _then(_$ChatMessageImpl(
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      replyText: freezed == replyText
          ? _value.replyText
          : replyText // ignore: cast_nullable_to_non_nullable
              as String?,
      modelUsed: null == modelUsed
          ? _value.modelUsed
          : modelUsed // ignore: cast_nullable_to_non_nullable
              as String,
      tokensUsed: null == tokensUsed
          ? _value.tokensUsed
          : tokensUsed // ignore: cast_nullable_to_non_nullable
              as int,
      responseTimeMs: null == responseTimeMs
          ? _value.responseTimeMs
          : responseTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatMessageImpl implements _ChatMessage {
  const _$ChatMessageImpl(
      {required this.chatId,
      required this.userId,
      required this.messageText,
      required this.replyText,
      required this.modelUsed,
      required this.tokensUsed,
      required this.responseTimeMs,
      required this.language,
      required this.role,
      required this.createdAt});

  factory _$ChatMessageImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatMessageImplFromJson(json);

  @override
  final int chatId;
  @override
  final int userId;
  @override
  final String messageText;
  @override
  final String? replyText;
  @override
  final String modelUsed;
  @override
  final int tokensUsed;
  @override
  final int responseTimeMs;
  @override
  final String language;
  @override
  final String role;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'ChatMessage(chatId: $chatId, userId: $userId, messageText: $messageText, replyText: $replyText, modelUsed: $modelUsed, tokensUsed: $tokensUsed, responseTimeMs: $responseTimeMs, language: $language, role: $role, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMessageImpl &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.messageText, messageText) ||
                other.messageText == messageText) &&
            (identical(other.replyText, replyText) ||
                other.replyText == replyText) &&
            (identical(other.modelUsed, modelUsed) ||
                other.modelUsed == modelUsed) &&
            (identical(other.tokensUsed, tokensUsed) ||
                other.tokensUsed == tokensUsed) &&
            (identical(other.responseTimeMs, responseTimeMs) ||
                other.responseTimeMs == responseTimeMs) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      chatId,
      userId,
      messageText,
      replyText,
      modelUsed,
      tokensUsed,
      responseTimeMs,
      language,
      role,
      createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMessageImplCopyWith<_$ChatMessageImpl> get copyWith =>
      __$$ChatMessageImplCopyWithImpl<_$ChatMessageImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatMessageImplToJson(
      this,
    );
  }
}

abstract class _ChatMessage implements ChatMessage {
  const factory _ChatMessage(
      {required final int chatId,
      required final int userId,
      required final String messageText,
      required final String? replyText,
      required final String modelUsed,
      required final int tokensUsed,
      required final int responseTimeMs,
      required final String language,
      required final String role,
      required final DateTime createdAt}) = _$ChatMessageImpl;

  factory _ChatMessage.fromJson(Map<String, dynamic> json) =
      _$ChatMessageImpl.fromJson;

  @override
  int get chatId;
  @override
  int get userId;
  @override
  String get messageText;
  @override
  String? get replyText;
  @override
  String get modelUsed;
  @override
  int get tokensUsed;
  @override
  int get responseTimeMs;
  @override
  String get language;
  @override
  String get role;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$ChatMessageImplCopyWith<_$ChatMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChatSession _$ChatSessionFromJson(Map<String, dynamic> json) {
  return _ChatSession.fromJson(json);
}

/// @nodoc
mixin _$ChatSession {
  int get sessionId => throw _privateConstructorUsedError;
  int get userId => throw _privateConstructorUsedError;
  int? get orderId => throw _privateConstructorUsedError;
  String? get sessionTitle => throw _privateConstructorUsedError;
  int get totalMessages => throw _privateConstructorUsedError;
  int get totalReplies => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get closedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ChatSessionCopyWith<ChatSession> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatSessionCopyWith<$Res> {
  factory $ChatSessionCopyWith(
          ChatSession value, $Res Function(ChatSession) then) =
      _$ChatSessionCopyWithImpl<$Res, ChatSession>;
  @useResult
  $Res call(
      {int sessionId,
      int userId,
      int? orderId,
      String? sessionTitle,
      int totalMessages,
      int totalReplies,
      bool isActive,
      DateTime createdAt,
      DateTime? closedAt});
}

/// @nodoc
class _$ChatSessionCopyWithImpl<$Res, $Val extends ChatSession>
    implements $ChatSessionCopyWith<$Res> {
  _$ChatSessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? userId = null,
    Object? orderId = freezed,
    Object? sessionTitle = freezed,
    Object? totalMessages = null,
    Object? totalReplies = null,
    Object? isActive = null,
    Object? createdAt = null,
    Object? closedAt = freezed,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      orderId: freezed == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as int?,
      sessionTitle: freezed == sessionTitle
          ? _value.sessionTitle
          : sessionTitle // ignore: cast_nullable_to_non_nullable
              as String?,
      totalMessages: null == totalMessages
          ? _value.totalMessages
          : totalMessages // ignore: cast_nullable_to_non_nullable
              as int,
      totalReplies: null == totalReplies
          ? _value.totalReplies
          : totalReplies // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      closedAt: freezed == closedAt
          ? _value.closedAt
          : closedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatSessionImplCopyWith<$Res>
    implements $ChatSessionCopyWith<$Res> {
  factory _$$ChatSessionImplCopyWith(
          _$ChatSessionImpl value, $Res Function(_$ChatSessionImpl) then) =
      __$$ChatSessionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int sessionId,
      int userId,
      int? orderId,
      String? sessionTitle,
      int totalMessages,
      int totalReplies,
      bool isActive,
      DateTime createdAt,
      DateTime? closedAt});
}

/// @nodoc
class __$$ChatSessionImplCopyWithImpl<$Res>
    extends _$ChatSessionCopyWithImpl<$Res, _$ChatSessionImpl>
    implements _$$ChatSessionImplCopyWith<$Res> {
  __$$ChatSessionImplCopyWithImpl(
      _$ChatSessionImpl _value, $Res Function(_$ChatSessionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? userId = null,
    Object? orderId = freezed,
    Object? sessionTitle = freezed,
    Object? totalMessages = null,
    Object? totalReplies = null,
    Object? isActive = null,
    Object? createdAt = null,
    Object? closedAt = freezed,
  }) {
    return _then(_$ChatSessionImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      orderId: freezed == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as int?,
      sessionTitle: freezed == sessionTitle
          ? _value.sessionTitle
          : sessionTitle // ignore: cast_nullable_to_non_nullable
              as String?,
      totalMessages: null == totalMessages
          ? _value.totalMessages
          : totalMessages // ignore: cast_nullable_to_non_nullable
              as int,
      totalReplies: null == totalReplies
          ? _value.totalReplies
          : totalReplies // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      closedAt: freezed == closedAt
          ? _value.closedAt
          : closedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatSessionImpl implements _ChatSession {
  const _$ChatSessionImpl(
      {required this.sessionId,
      required this.userId,
      required this.orderId,
      required this.sessionTitle,
      required this.totalMessages,
      required this.totalReplies,
      required this.isActive,
      required this.createdAt,
      required this.closedAt});

  factory _$ChatSessionImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatSessionImplFromJson(json);

  @override
  final int sessionId;
  @override
  final int userId;
  @override
  final int? orderId;
  @override
  final String? sessionTitle;
  @override
  final int totalMessages;
  @override
  final int totalReplies;
  @override
  final bool isActive;
  @override
  final DateTime createdAt;
  @override
  final DateTime? closedAt;

  @override
  String toString() {
    return 'ChatSession(sessionId: $sessionId, userId: $userId, orderId: $orderId, sessionTitle: $sessionTitle, totalMessages: $totalMessages, totalReplies: $totalReplies, isActive: $isActive, createdAt: $createdAt, closedAt: $closedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatSessionImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.sessionTitle, sessionTitle) ||
                other.sessionTitle == sessionTitle) &&
            (identical(other.totalMessages, totalMessages) ||
                other.totalMessages == totalMessages) &&
            (identical(other.totalReplies, totalReplies) ||
                other.totalReplies == totalReplies) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.closedAt, closedAt) ||
                other.closedAt == closedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, sessionId, userId, orderId,
      sessionTitle, totalMessages, totalReplies, isActive, createdAt, closedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatSessionImplCopyWith<_$ChatSessionImpl> get copyWith =>
      __$$ChatSessionImplCopyWithImpl<_$ChatSessionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatSessionImplToJson(
      this,
    );
  }
}

abstract class _ChatSession implements ChatSession {
  const factory _ChatSession(
      {required final int sessionId,
      required final int userId,
      required final int? orderId,
      required final String? sessionTitle,
      required final int totalMessages,
      required final int totalReplies,
      required final bool isActive,
      required final DateTime createdAt,
      required final DateTime? closedAt}) = _$ChatSessionImpl;

  factory _ChatSession.fromJson(Map<String, dynamic> json) =
      _$ChatSessionImpl.fromJson;

  @override
  int get sessionId;
  @override
  int get userId;
  @override
  int? get orderId;
  @override
  String? get sessionTitle;
  @override
  int get totalMessages;
  @override
  int get totalReplies;
  @override
  bool get isActive;
  @override
  DateTime get createdAt;
  @override
  DateTime? get closedAt;
  @override
  @JsonKey(ignore: true)
  _$$ChatSessionImplCopyWith<_$ChatSessionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SendChatRequest _$SendChatRequestFromJson(Map<String, dynamic> json) {
  return _SendChatRequest.fromJson(json);
}

/// @nodoc
mixin _$SendChatRequest {
  int get userId => throw _privateConstructorUsedError;
  int? get orderId => throw _privateConstructorUsedError;
  String get messageText => throw _privateConstructorUsedError;
  int? get sessionId => throw _privateConstructorUsedError;
  String get language => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SendChatRequestCopyWith<SendChatRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SendChatRequestCopyWith<$Res> {
  factory $SendChatRequestCopyWith(
          SendChatRequest value, $Res Function(SendChatRequest) then) =
      _$SendChatRequestCopyWithImpl<$Res, SendChatRequest>;
  @useResult
  $Res call(
      {int userId,
      int? orderId,
      String messageText,
      int? sessionId,
      String language,
      String role});
}

/// @nodoc
class _$SendChatRequestCopyWithImpl<$Res, $Val extends SendChatRequest>
    implements $SendChatRequestCopyWith<$Res> {
  _$SendChatRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? orderId = freezed,
    Object? messageText = null,
    Object? sessionId = freezed,
    Object? language = null,
    Object? role = null,
  }) {
    return _then(_value.copyWith(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      orderId: freezed == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as int?,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: freezed == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int?,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SendChatRequestImplCopyWith<$Res>
    implements $SendChatRequestCopyWith<$Res> {
  factory _$$SendChatRequestImplCopyWith(_$SendChatRequestImpl value,
          $Res Function(_$SendChatRequestImpl) then) =
      __$$SendChatRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int userId,
      int? orderId,
      String messageText,
      int? sessionId,
      String language,
      String role});
}

/// @nodoc
class __$$SendChatRequestImplCopyWithImpl<$Res>
    extends _$SendChatRequestCopyWithImpl<$Res, _$SendChatRequestImpl>
    implements _$$SendChatRequestImplCopyWith<$Res> {
  __$$SendChatRequestImplCopyWithImpl(
      _$SendChatRequestImpl _value, $Res Function(_$SendChatRequestImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? orderId = freezed,
    Object? messageText = null,
    Object? sessionId = freezed,
    Object? language = null,
    Object? role = null,
  }) {
    return _then(_$SendChatRequestImpl(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      orderId: freezed == orderId
          ? _value.orderId
          : orderId // ignore: cast_nullable_to_non_nullable
              as int?,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: freezed == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int?,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SendChatRequestImpl implements _SendChatRequest {
  const _$SendChatRequestImpl(
      {required this.userId,
      required this.orderId,
      required this.messageText,
      required this.sessionId,
      required this.language,
      required this.role});

  factory _$SendChatRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$SendChatRequestImplFromJson(json);

  @override
  final int userId;
  @override
  final int? orderId;
  @override
  final String messageText;
  @override
  final int? sessionId;
  @override
  final String language;
  @override
  final String role;

  @override
  String toString() {
    return 'SendChatRequest(userId: $userId, orderId: $orderId, messageText: $messageText, sessionId: $sessionId, language: $language, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendChatRequestImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.orderId, orderId) || other.orderId == orderId) &&
            (identical(other.messageText, messageText) ||
                other.messageText == messageText) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.role, role) || other.role == role));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, userId, orderId, messageText, sessionId, language, role);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendChatRequestImplCopyWith<_$SendChatRequestImpl> get copyWith =>
      __$$SendChatRequestImplCopyWithImpl<_$SendChatRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SendChatRequestImplToJson(
      this,
    );
  }
}

abstract class _SendChatRequest implements SendChatRequest {
  const factory _SendChatRequest(
      {required final int userId,
      required final int? orderId,
      required final String messageText,
      required final int? sessionId,
      required final String language,
      required final String role}) = _$SendChatRequestImpl;

  factory _SendChatRequest.fromJson(Map<String, dynamic> json) =
      _$SendChatRequestImpl.fromJson;

  @override
  int get userId;
  @override
  int? get orderId;
  @override
  String get messageText;
  @override
  int? get sessionId;
  @override
  String get language;
  @override
  String get role;
  @override
  @JsonKey(ignore: true)
  _$$SendChatRequestImplCopyWith<_$SendChatRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SendChatResponse _$SendChatResponseFromJson(Map<String, dynamic> json) {
  return _SendChatResponse.fromJson(json);
}

/// @nodoc
mixin _$SendChatResponse {
  bool get success => throw _privateConstructorUsedError;
  int get chatId => throw _privateConstructorUsedError;
  String get messageText => throw _privateConstructorUsedError;
  String get replyText => throw _privateConstructorUsedError;
  String get modelUsed => throw _privateConstructorUsedError;
  int get tokensUsed => throw _privateConstructorUsedError;
  int get responseTimeMs => throw _privateConstructorUsedError;
  String get language => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SendChatResponseCopyWith<SendChatResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SendChatResponseCopyWith<$Res> {
  factory $SendChatResponseCopyWith(
          SendChatResponse value, $Res Function(SendChatResponse) then) =
      _$SendChatResponseCopyWithImpl<$Res, SendChatResponse>;
  @useResult
  $Res call(
      {bool success,
      int chatId,
      String messageText,
      String replyText,
      String modelUsed,
      int tokensUsed,
      int responseTimeMs,
      String language,
      DateTime createdAt});
}

/// @nodoc
class _$SendChatResponseCopyWithImpl<$Res, $Val extends SendChatResponse>
    implements $SendChatResponseCopyWith<$Res> {
  _$SendChatResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? chatId = null,
    Object? messageText = null,
    Object? replyText = null,
    Object? modelUsed = null,
    Object? tokensUsed = null,
    Object? responseTimeMs = null,
    Object? language = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      replyText: null == replyText
          ? _value.replyText
          : replyText // ignore: cast_nullable_to_non_nullable
              as String,
      modelUsed: null == modelUsed
          ? _value.modelUsed
          : modelUsed // ignore: cast_nullable_to_non_nullable
              as String,
      tokensUsed: null == tokensUsed
          ? _value.tokensUsed
          : tokensUsed // ignore: cast_nullable_to_non_nullable
              as int,
      responseTimeMs: null == responseTimeMs
          ? _value.responseTimeMs
          : responseTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SendChatResponseImplCopyWith<$Res>
    implements $SendChatResponseCopyWith<$Res> {
  factory _$$SendChatResponseImplCopyWith(_$SendChatResponseImpl value,
          $Res Function(_$SendChatResponseImpl) then) =
      __$$SendChatResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool success,
      int chatId,
      String messageText,
      String replyText,
      String modelUsed,
      int tokensUsed,
      int responseTimeMs,
      String language,
      DateTime createdAt});
}

/// @nodoc
class __$$SendChatResponseImplCopyWithImpl<$Res>
    extends _$SendChatResponseCopyWithImpl<$Res, _$SendChatResponseImpl>
    implements _$$SendChatResponseImplCopyWith<$Res> {
  __$$SendChatResponseImplCopyWithImpl(_$SendChatResponseImpl _value,
      $Res Function(_$SendChatResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? chatId = null,
    Object? messageText = null,
    Object? replyText = null,
    Object? modelUsed = null,
    Object? tokensUsed = null,
    Object? responseTimeMs = null,
    Object? language = null,
    Object? createdAt = null,
  }) {
    return _then(_$SendChatResponseImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      messageText: null == messageText
          ? _value.messageText
          : messageText // ignore: cast_nullable_to_non_nullable
              as String,
      replyText: null == replyText
          ? _value.replyText
          : replyText // ignore: cast_nullable_to_non_nullable
              as String,
      modelUsed: null == modelUsed
          ? _value.modelUsed
          : modelUsed // ignore: cast_nullable_to_non_nullable
              as String,
      tokensUsed: null == tokensUsed
          ? _value.tokensUsed
          : tokensUsed // ignore: cast_nullable_to_non_nullable
              as int,
      responseTimeMs: null == responseTimeMs
          ? _value.responseTimeMs
          : responseTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SendChatResponseImpl implements _SendChatResponse {
  const _$SendChatResponseImpl(
      {required this.success,
      required this.chatId,
      required this.messageText,
      required this.replyText,
      required this.modelUsed,
      required this.tokensUsed,
      required this.responseTimeMs,
      required this.language,
      required this.createdAt});

  factory _$SendChatResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$SendChatResponseImplFromJson(json);

  @override
  final bool success;
  @override
  final int chatId;
  @override
  final String messageText;
  @override
  final String replyText;
  @override
  final String modelUsed;
  @override
  final int tokensUsed;
  @override
  final int responseTimeMs;
  @override
  final String language;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'SendChatResponse(success: $success, chatId: $chatId, messageText: $messageText, replyText: $replyText, modelUsed: $modelUsed, tokensUsed: $tokensUsed, responseTimeMs: $responseTimeMs, language: $language, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendChatResponseImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            (identical(other.messageText, messageText) ||
                other.messageText == messageText) &&
            (identical(other.replyText, replyText) ||
                other.replyText == replyText) &&
            (identical(other.modelUsed, modelUsed) ||
                other.modelUsed == modelUsed) &&
            (identical(other.tokensUsed, tokensUsed) ||
                other.tokensUsed == tokensUsed) &&
            (identical(other.responseTimeMs, responseTimeMs) ||
                other.responseTimeMs == responseTimeMs) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, success, chatId, messageText,
      replyText, modelUsed, tokensUsed, responseTimeMs, language, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendChatResponseImplCopyWith<_$SendChatResponseImpl> get copyWith =>
      __$$SendChatResponseImplCopyWithImpl<_$SendChatResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SendChatResponseImplToJson(
      this,
    );
  }
}

abstract class _SendChatResponse implements SendChatResponse {
  const factory _SendChatResponse(
      {required final bool success,
      required final int chatId,
      required final String messageText,
      required final String replyText,
      required final String modelUsed,
      required final int tokensUsed,
      required final int responseTimeMs,
      required final String language,
      required final DateTime createdAt}) = _$SendChatResponseImpl;

  factory _SendChatResponse.fromJson(Map<String, dynamic> json) =
      _$SendChatResponseImpl.fromJson;

  @override
  bool get success;
  @override
  int get chatId;
  @override
  String get messageText;
  @override
  String get replyText;
  @override
  String get modelUsed;
  @override
  int get tokensUsed;
  @override
  int get responseTimeMs;
  @override
  String get language;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$SendChatResponseImplCopyWith<_$SendChatResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationRequest _$NotificationRequestFromJson(Map<String, dynamic> json) {
  return _NotificationRequest.fromJson(json);
}

/// @nodoc
mixin _$NotificationRequest {
  int get chatId => throw _privateConstructorUsedError;
  String? get recipientEmail => throw _privateConstructorUsedError;
  String? get recipientPhone => throw _privateConstructorUsedError;
  String? get messageSubject => throw _privateConstructorUsedError;
  List<String> get channels => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationRequestCopyWith<NotificationRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationRequestCopyWith<$Res> {
  factory $NotificationRequestCopyWith(
          NotificationRequest value, $Res Function(NotificationRequest) then) =
      _$NotificationRequestCopyWithImpl<$Res, NotificationRequest>;
  @useResult
  $Res call(
      {int chatId,
      String? recipientEmail,
      String? recipientPhone,
      String? messageSubject,
      List<String> channels});
}

/// @nodoc
class _$NotificationRequestCopyWithImpl<$Res, $Val extends NotificationRequest>
    implements $NotificationRequestCopyWith<$Res> {
  _$NotificationRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? recipientEmail = freezed,
    Object? recipientPhone = freezed,
    Object? messageSubject = freezed,
    Object? channels = null,
  }) {
    return _then(_value.copyWith(
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      recipientEmail: freezed == recipientEmail
          ? _value.recipientEmail
          : recipientEmail // ignore: cast_nullable_to_non_nullable
              as String?,
      recipientPhone: freezed == recipientPhone
          ? _value.recipientPhone
          : recipientPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      messageSubject: freezed == messageSubject
          ? _value.messageSubject
          : messageSubject // ignore: cast_nullable_to_non_nullable
              as String?,
      channels: null == channels
          ? _value.channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationRequestImplCopyWith<$Res>
    implements $NotificationRequestCopyWith<$Res> {
  factory _$$NotificationRequestImplCopyWith(_$NotificationRequestImpl value,
          $Res Function(_$NotificationRequestImpl) then) =
      __$$NotificationRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int chatId,
      String? recipientEmail,
      String? recipientPhone,
      String? messageSubject,
      List<String> channels});
}

/// @nodoc
class __$$NotificationRequestImplCopyWithImpl<$Res>
    extends _$NotificationRequestCopyWithImpl<$Res, _$NotificationRequestImpl>
    implements _$$NotificationRequestImplCopyWith<$Res> {
  __$$NotificationRequestImplCopyWithImpl(_$NotificationRequestImpl _value,
      $Res Function(_$NotificationRequestImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chatId = null,
    Object? recipientEmail = freezed,
    Object? recipientPhone = freezed,
    Object? messageSubject = freezed,
    Object? channels = null,
  }) {
    return _then(_$NotificationRequestImpl(
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      recipientEmail: freezed == recipientEmail
          ? _value.recipientEmail
          : recipientEmail // ignore: cast_nullable_to_non_nullable
              as String?,
      recipientPhone: freezed == recipientPhone
          ? _value.recipientPhone
          : recipientPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      messageSubject: freezed == messageSubject
          ? _value.messageSubject
          : messageSubject // ignore: cast_nullable_to_non_nullable
              as String?,
      channels: null == channels
          ? _value._channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationRequestImpl implements _NotificationRequest {
  const _$NotificationRequestImpl(
      {required this.chatId,
      required this.recipientEmail,
      required this.recipientPhone,
      required this.messageSubject,
      required final List<String> channels})
      : _channels = channels;

  factory _$NotificationRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationRequestImplFromJson(json);

  @override
  final int chatId;
  @override
  final String? recipientEmail;
  @override
  final String? recipientPhone;
  @override
  final String? messageSubject;
  final List<String> _channels;
  @override
  List<String> get channels {
    if (_channels is EqualUnmodifiableListView) return _channels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_channels);
  }

  @override
  String toString() {
    return 'NotificationRequest(chatId: $chatId, recipientEmail: $recipientEmail, recipientPhone: $recipientPhone, messageSubject: $messageSubject, channels: $channels)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationRequestImpl &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            (identical(other.recipientEmail, recipientEmail) ||
                other.recipientEmail == recipientEmail) &&
            (identical(other.recipientPhone, recipientPhone) ||
                other.recipientPhone == recipientPhone) &&
            (identical(other.messageSubject, messageSubject) ||
                other.messageSubject == messageSubject) &&
            const DeepCollectionEquality().equals(other._channels, _channels));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      chatId,
      recipientEmail,
      recipientPhone,
      messageSubject,
      const DeepCollectionEquality().hash(_channels));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationRequestImplCopyWith<_$NotificationRequestImpl> get copyWith =>
      __$$NotificationRequestImplCopyWithImpl<_$NotificationRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationRequestImplToJson(
      this,
    );
  }
}

abstract class _NotificationRequest implements NotificationRequest {
  const factory _NotificationRequest(
      {required final int chatId,
      required final String? recipientEmail,
      required final String? recipientPhone,
      required final String? messageSubject,
      required final List<String> channels}) = _$NotificationRequestImpl;

  factory _NotificationRequest.fromJson(Map<String, dynamic> json) =
      _$NotificationRequestImpl.fromJson;

  @override
  int get chatId;
  @override
  String? get recipientEmail;
  @override
  String? get recipientPhone;
  @override
  String? get messageSubject;
  @override
  List<String> get channels;
  @override
  @JsonKey(ignore: true)
  _$$NotificationRequestImplCopyWith<_$NotificationRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationResponse _$NotificationResponseFromJson(Map<String, dynamic> json) {
  return _NotificationResponse.fromJson(json);
}

/// @nodoc
mixin _$NotificationResponse {
  bool get success => throw _privateConstructorUsedError;
  int get chatId => throw _privateConstructorUsedError;
  Map<String, dynamic> get notificationResults =>
      throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationResponseCopyWith<NotificationResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationResponseCopyWith<$Res> {
  factory $NotificationResponseCopyWith(NotificationResponse value,
          $Res Function(NotificationResponse) then) =
      _$NotificationResponseCopyWithImpl<$Res, NotificationResponse>;
  @useResult
  $Res call(
      {bool success,
      int chatId,
      Map<String, dynamic> notificationResults,
      DateTime timestamp});
}

/// @nodoc
class _$NotificationResponseCopyWithImpl<$Res,
        $Val extends NotificationResponse>
    implements $NotificationResponseCopyWith<$Res> {
  _$NotificationResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? chatId = null,
    Object? notificationResults = null,
    Object? timestamp = null,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationResults: null == notificationResults
          ? _value.notificationResults
          : notificationResults // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationResponseImplCopyWith<$Res>
    implements $NotificationResponseCopyWith<$Res> {
  factory _$$NotificationResponseImplCopyWith(_$NotificationResponseImpl value,
          $Res Function(_$NotificationResponseImpl) then) =
      __$$NotificationResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool success,
      int chatId,
      Map<String, dynamic> notificationResults,
      DateTime timestamp});
}

/// @nodoc
class __$$NotificationResponseImplCopyWithImpl<$Res>
    extends _$NotificationResponseCopyWithImpl<$Res, _$NotificationResponseImpl>
    implements _$$NotificationResponseImplCopyWith<$Res> {
  __$$NotificationResponseImplCopyWithImpl(_$NotificationResponseImpl _value,
      $Res Function(_$NotificationResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? chatId = null,
    Object? notificationResults = null,
    Object? timestamp = null,
  }) {
    return _then(_$NotificationResponseImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      chatId: null == chatId
          ? _value.chatId
          : chatId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationResults: null == notificationResults
          ? _value._notificationResults
          : notificationResults // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationResponseImpl implements _NotificationResponse {
  const _$NotificationResponseImpl(
      {required this.success,
      required this.chatId,
      required final Map<String, dynamic> notificationResults,
      required this.timestamp})
      : _notificationResults = notificationResults;

  factory _$NotificationResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationResponseImplFromJson(json);

  @override
  final bool success;
  @override
  final int chatId;
  final Map<String, dynamic> _notificationResults;
  @override
  Map<String, dynamic> get notificationResults {
    if (_notificationResults is EqualUnmodifiableMapView)
      return _notificationResults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_notificationResults);
  }

  @override
  final DateTime timestamp;

  @override
  String toString() {
    return 'NotificationResponse(success: $success, chatId: $chatId, notificationResults: $notificationResults, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationResponseImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.chatId, chatId) || other.chatId == chatId) &&
            const DeepCollectionEquality()
                .equals(other._notificationResults, _notificationResults) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, success, chatId,
      const DeepCollectionEquality().hash(_notificationResults), timestamp);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationResponseImplCopyWith<_$NotificationResponseImpl>
      get copyWith =>
          __$$NotificationResponseImplCopyWithImpl<_$NotificationResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationResponseImplToJson(
      this,
    );
  }
}

abstract class _NotificationResponse implements NotificationResponse {
  const factory _NotificationResponse(
      {required final bool success,
      required final int chatId,
      required final Map<String, dynamic> notificationResults,
      required final DateTime timestamp}) = _$NotificationResponseImpl;

  factory _NotificationResponse.fromJson(Map<String, dynamic> json) =
      _$NotificationResponseImpl.fromJson;

  @override
  bool get success;
  @override
  int get chatId;
  @override
  Map<String, dynamic> get notificationResults;
  @override
  DateTime get timestamp;
  @override
  @JsonKey(ignore: true)
  _$$NotificationResponseImplCopyWith<_$NotificationResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

AnalyticsData _$AnalyticsDataFromJson(Map<String, dynamic> json) {
  return _AnalyticsData.fromJson(json);
}

/// @nodoc
mixin _$AnalyticsData {
  int get periodDays => throw _privateConstructorUsedError;
  int get totalSessions => throw _privateConstructorUsedError;
  double get avgSatisfaction => throw _privateConstructorUsedError;
  int get avgResponseTime => throw _privateConstructorUsedError;
  int get totalInteractions => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AnalyticsDataCopyWith<AnalyticsData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnalyticsDataCopyWith<$Res> {
  factory $AnalyticsDataCopyWith(
          AnalyticsData value, $Res Function(AnalyticsData) then) =
      _$AnalyticsDataCopyWithImpl<$Res, AnalyticsData>;
  @useResult
  $Res call(
      {int periodDays,
      int totalSessions,
      double avgSatisfaction,
      int avgResponseTime,
      int totalInteractions});
}

/// @nodoc
class _$AnalyticsDataCopyWithImpl<$Res, $Val extends AnalyticsData>
    implements $AnalyticsDataCopyWith<$Res> {
  _$AnalyticsDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? periodDays = null,
    Object? totalSessions = null,
    Object? avgSatisfaction = null,
    Object? avgResponseTime = null,
    Object? totalInteractions = null,
  }) {
    return _then(_value.copyWith(
      periodDays: null == periodDays
          ? _value.periodDays
          : periodDays // ignore: cast_nullable_to_non_nullable
              as int,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      avgSatisfaction: null == avgSatisfaction
          ? _value.avgSatisfaction
          : avgSatisfaction // ignore: cast_nullable_to_non_nullable
              as double,
      avgResponseTime: null == avgResponseTime
          ? _value.avgResponseTime
          : avgResponseTime // ignore: cast_nullable_to_non_nullable
              as int,
      totalInteractions: null == totalInteractions
          ? _value.totalInteractions
          : totalInteractions // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AnalyticsDataImplCopyWith<$Res>
    implements $AnalyticsDataCopyWith<$Res> {
  factory _$$AnalyticsDataImplCopyWith(
          _$AnalyticsDataImpl value, $Res Function(_$AnalyticsDataImpl) then) =
      __$$AnalyticsDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int periodDays,
      int totalSessions,
      double avgSatisfaction,
      int avgResponseTime,
      int totalInteractions});
}

/// @nodoc
class __$$AnalyticsDataImplCopyWithImpl<$Res>
    extends _$AnalyticsDataCopyWithImpl<$Res, _$AnalyticsDataImpl>
    implements _$$AnalyticsDataImplCopyWith<$Res> {
  __$$AnalyticsDataImplCopyWithImpl(
      _$AnalyticsDataImpl _value, $Res Function(_$AnalyticsDataImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? periodDays = null,
    Object? totalSessions = null,
    Object? avgSatisfaction = null,
    Object? avgResponseTime = null,
    Object? totalInteractions = null,
  }) {
    return _then(_$AnalyticsDataImpl(
      periodDays: null == periodDays
          ? _value.periodDays
          : periodDays // ignore: cast_nullable_to_non_nullable
              as int,
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      avgSatisfaction: null == avgSatisfaction
          ? _value.avgSatisfaction
          : avgSatisfaction // ignore: cast_nullable_to_non_nullable
              as double,
      avgResponseTime: null == avgResponseTime
          ? _value.avgResponseTime
          : avgResponseTime // ignore: cast_nullable_to_non_nullable
              as int,
      totalInteractions: null == totalInteractions
          ? _value.totalInteractions
          : totalInteractions // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AnalyticsDataImpl implements _AnalyticsData {
  const _$AnalyticsDataImpl(
      {required this.periodDays,
      required this.totalSessions,
      required this.avgSatisfaction,
      required this.avgResponseTime,
      required this.totalInteractions});

  factory _$AnalyticsDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$AnalyticsDataImplFromJson(json);

  @override
  final int periodDays;
  @override
  final int totalSessions;
  @override
  final double avgSatisfaction;
  @override
  final int avgResponseTime;
  @override
  final int totalInteractions;

  @override
  String toString() {
    return 'AnalyticsData(periodDays: $periodDays, totalSessions: $totalSessions, avgSatisfaction: $avgSatisfaction, avgResponseTime: $avgResponseTime, totalInteractions: $totalInteractions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsDataImpl &&
            (identical(other.periodDays, periodDays) ||
                other.periodDays == periodDays) &&
            (identical(other.totalSessions, totalSessions) ||
                other.totalSessions == totalSessions) &&
            (identical(other.avgSatisfaction, avgSatisfaction) ||
                other.avgSatisfaction == avgSatisfaction) &&
            (identical(other.avgResponseTime, avgResponseTime) ||
                other.avgResponseTime == avgResponseTime) &&
            (identical(other.totalInteractions, totalInteractions) ||
                other.totalInteractions == totalInteractions));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, periodDays, totalSessions,
      avgSatisfaction, avgResponseTime, totalInteractions);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsDataImplCopyWith<_$AnalyticsDataImpl> get copyWith =>
      __$$AnalyticsDataImplCopyWithImpl<_$AnalyticsDataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AnalyticsDataImplToJson(
      this,
    );
  }
}

abstract class _AnalyticsData implements AnalyticsData {
  const factory _AnalyticsData(
      {required final int periodDays,
      required final int totalSessions,
      required final double avgSatisfaction,
      required final int avgResponseTime,
      required final int totalInteractions}) = _$AnalyticsDataImpl;

  factory _AnalyticsData.fromJson(Map<String, dynamic> json) =
      _$AnalyticsDataImpl.fromJson;

  @override
  int get periodDays;
  @override
  int get totalSessions;
  @override
  double get avgSatisfaction;
  @override
  int get avgResponseTime;
  @override
  int get totalInteractions;
  @override
  @JsonKey(ignore: true)
  _$$AnalyticsDataImplCopyWith<_$AnalyticsDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserSession _$UserSessionFromJson(Map<String, dynamic> json) {
  return _UserSession.fromJson(json);
}

/// @nodoc
mixin _$UserSession {
  int get userId => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  List<ChatSession> get sessions => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserSessionCopyWith<UserSession> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserSessionCopyWith<$Res> {
  factory $UserSessionCopyWith(
          UserSession value, $Res Function(UserSession) then) =
      _$UserSessionCopyWithImpl<$Res, UserSession>;
  @useResult
  $Res call({int userId, int total, List<ChatSession> sessions});
}

/// @nodoc
class _$UserSessionCopyWithImpl<$Res, $Val extends UserSession>
    implements $UserSessionCopyWith<$Res> {
  _$UserSessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? total = null,
    Object? sessions = null,
  }) {
    return _then(_value.copyWith(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      sessions: null == sessions
          ? _value.sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<ChatSession>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserSessionImplCopyWith<$Res>
    implements $UserSessionCopyWith<$Res> {
  factory _$$UserSessionImplCopyWith(
          _$UserSessionImpl value, $Res Function(_$UserSessionImpl) then) =
      __$$UserSessionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int userId, int total, List<ChatSession> sessions});
}

/// @nodoc
class __$$UserSessionImplCopyWithImpl<$Res>
    extends _$UserSessionCopyWithImpl<$Res, _$UserSessionImpl>
    implements _$$UserSessionImplCopyWith<$Res> {
  __$$UserSessionImplCopyWithImpl(
      _$UserSessionImpl _value, $Res Function(_$UserSessionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? total = null,
    Object? sessions = null,
  }) {
    return _then(_$UserSessionImpl(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      sessions: null == sessions
          ? _value._sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<ChatSession>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserSessionImpl implements _UserSession {
  const _$UserSessionImpl(
      {required this.userId,
      required this.total,
      required final List<ChatSession> sessions})
      : _sessions = sessions;

  factory _$UserSessionImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserSessionImplFromJson(json);

  @override
  final int userId;
  @override
  final int total;
  final List<ChatSession> _sessions;
  @override
  List<ChatSession> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  @override
  String toString() {
    return 'UserSession(userId: $userId, total: $total, sessions: $sessions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserSessionImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other._sessions, _sessions));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, userId, total,
      const DeepCollectionEquality().hash(_sessions));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserSessionImplCopyWith<_$UserSessionImpl> get copyWith =>
      __$$UserSessionImplCopyWithImpl<_$UserSessionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserSessionImplToJson(
      this,
    );
  }
}

abstract class _UserSession implements UserSession {
  const factory _UserSession(
      {required final int userId,
      required final int total,
      required final List<ChatSession> sessions}) = _$UserSessionImpl;

  factory _UserSession.fromJson(Map<String, dynamic> json) =
      _$UserSessionImpl.fromJson;

  @override
  int get userId;
  @override
  int get total;
  @override
  List<ChatSession> get sessions;
  @override
  @JsonKey(ignore: true)
  _$$UserSessionImplCopyWith<_$UserSessionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChatHistory _$ChatHistoryFromJson(Map<String, dynamic> json) {
  return _ChatHistory.fromJson(json);
}

/// @nodoc
mixin _$ChatHistory {
  int get userId => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  List<ChatMessage> get chats => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ChatHistoryCopyWith<ChatHistory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatHistoryCopyWith<$Res> {
  factory $ChatHistoryCopyWith(
          ChatHistory value, $Res Function(ChatHistory) then) =
      _$ChatHistoryCopyWithImpl<$Res, ChatHistory>;
  @useResult
  $Res call({int userId, int total, List<ChatMessage> chats});
}

/// @nodoc
class _$ChatHistoryCopyWithImpl<$Res, $Val extends ChatHistory>
    implements $ChatHistoryCopyWith<$Res> {
  _$ChatHistoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? total = null,
    Object? chats = null,
  }) {
    return _then(_value.copyWith(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      chats: null == chats
          ? _value.chats
          : chats // ignore: cast_nullable_to_non_nullable
              as List<ChatMessage>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatHistoryImplCopyWith<$Res>
    implements $ChatHistoryCopyWith<$Res> {
  factory _$$ChatHistoryImplCopyWith(
          _$ChatHistoryImpl value, $Res Function(_$ChatHistoryImpl) then) =
      __$$ChatHistoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int userId, int total, List<ChatMessage> chats});
}

/// @nodoc
class __$$ChatHistoryImplCopyWithImpl<$Res>
    extends _$ChatHistoryCopyWithImpl<$Res, _$ChatHistoryImpl>
    implements _$$ChatHistoryImplCopyWith<$Res> {
  __$$ChatHistoryImplCopyWithImpl(
      _$ChatHistoryImpl _value, $Res Function(_$ChatHistoryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? userId = null,
    Object? total = null,
    Object? chats = null,
  }) {
    return _then(_$ChatHistoryImpl(
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      chats: null == chats
          ? _value._chats
          : chats // ignore: cast_nullable_to_non_nullable
              as List<ChatMessage>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatHistoryImpl implements _ChatHistory {
  const _$ChatHistoryImpl(
      {required this.userId,
      required this.total,
      required final List<ChatMessage> chats})
      : _chats = chats;

  factory _$ChatHistoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatHistoryImplFromJson(json);

  @override
  final int userId;
  @override
  final int total;
  final List<ChatMessage> _chats;
  @override
  List<ChatMessage> get chats {
    if (_chats is EqualUnmodifiableListView) return _chats;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_chats);
  }

  @override
  String toString() {
    return 'ChatHistory(userId: $userId, total: $total, chats: $chats)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatHistoryImpl &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other._chats, _chats));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, userId, total, const DeepCollectionEquality().hash(_chats));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatHistoryImplCopyWith<_$ChatHistoryImpl> get copyWith =>
      __$$ChatHistoryImplCopyWithImpl<_$ChatHistoryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatHistoryImplToJson(
      this,
    );
  }
}

abstract class _ChatHistory implements ChatHistory {
  const factory _ChatHistory(
      {required final int userId,
      required final int total,
      required final List<ChatMessage> chats}) = _$ChatHistoryImpl;

  factory _ChatHistory.fromJson(Map<String, dynamic> json) =
      _$ChatHistoryImpl.fromJson;

  @override
  int get userId;
  @override
  int get total;
  @override
  List<ChatMessage> get chats;
  @override
  @JsonKey(ignore: true)
  _$$ChatHistoryImplCopyWith<_$ChatHistoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
