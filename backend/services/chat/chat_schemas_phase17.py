# ============================================================================
# PHASE 17: Chat Module - Pydantic Schemas
# Request/Response validation schemas
# ============================================================================

from pydantic import BaseModel, Field, validator
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

# ============================================================================
# ENUMS
# ============================================================================

class MessageTypeEnum(str, Enum):
    """Message types for schema"""
    TEXT = "text"
    IMAGE = "image"
    FILE = "file"
    AI_RESPONSE = "ai_response"
    SYSTEM = "system"
    WORK_ORDER_NOTIFICATION = "work_order_notification"
    INSPECTION_NOTIFICATION = "inspection_notification"
    SALES_NOTIFICATION = "sales_notification"


class RoomTypeEnum(str, Enum):
    """Room types for schema"""
    ONE_TO_ONE = "one_to_one"
    GROUP = "group"
    AI_SUPPORT = "ai_support"
    TEAM_DISCUSSION = "team_discussion"
    WORK_ORDER_CHAT = "work_order_chat"


class MessageStatusEnum(str, Enum):
    """Message status for schema"""
    SENT = "sent"
    DELIVERED = "delivered"
    READ = "read"
    FAILED = "failed"


class RoomStatusEnum(str, Enum):
    """Room status for schema"""
    ACTIVE = "active"
    ARCHIVED = "archived"
    CLOSED = "closed"


# ============================================================================
# ATTACHMENT SCHEMAS
# ============================================================================

class ChatAttachmentBase(BaseModel):
    """Base attachment schema"""
    file_name: str = Field(..., min_length=1, max_length=255)
    file_size: int = Field(..., gt=0, le=52428800)  # Max 50MB
    file_type: str = Field(..., min_length=1, max_length=50)
    file_url: str = Field(..., min_length=1, max_length=500)
    thumbnail_url: Optional[str] = None


class ChatAttachmentCreate(ChatAttachmentBase):
    """Create attachment schema"""
    message_id: int
    storage_path: Optional[str] = None


class ChatAttachmentResponse(ChatAttachmentBase):
    """Attachment response schema"""
    id: int
    message_id: int
    uploaded_by_id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# PARTICIPANT SCHEMAS
# ============================================================================

class ChatParticipantBase(BaseModel):
    """Base participant schema"""
    user_id: int
    is_admin: bool = False
    is_muted: bool = False


class ChatParticipantCreate(ChatParticipantBase):
    """Create participant schema"""
    pass


class ChatParticipantUpdate(BaseModel):
    """Update participant schema"""
    is_admin: Optional[bool] = None
    is_muted: Optional[bool] = None


class ChatParticipantResponse(ChatParticipantBase):
    """Participant response schema"""
    id: int
    chat_room_id: int
    last_read_at: Optional[datetime] = None
    unread_count: int
    joined_at: datetime
    left_at: Optional[datetime] = None
    is_active: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# MESSAGE SCHEMAS
# ============================================================================

class ChatMessageBase(BaseModel):
    """Base message schema"""
    content: Optional[str] = None
    message_type: MessageTypeEnum = MessageTypeEnum.TEXT
    
    @validator('content')
    def content_required_for_text(cls, v, values):
        if 'message_type' in values and values['message_type'] == MessageTypeEnum.TEXT:
            if not v or len(v.strip()) == 0:
                raise ValueError('محتوى الرسالة مطلوب | Content is required')
        return v


class ChatMessageCreate(ChatMessageBase):
    """Create message schema"""
    chat_room_id: int
    reply_to_id: Optional[int] = None
    attachment_url: Optional[str] = None
    attachment_name: Optional[str] = None
    attachment_size: Optional[int] = None
    attachment_type: Optional[str] = None
    work_order_id: Optional[int] = None
    inspection_id: Optional[int] = None


class ChatMessageUpdate(BaseModel):
    """Update message schema"""
    content: Optional[str] = Field(None, min_length=1)


class ChatMessageResponse(ChatMessageBase):
    """Message response schema"""
    id: int
    chat_room_id: int
    sender_id: int
    status: MessageStatusEnum
    is_ai_generated: bool
    ai_model: Optional[str] = None
    ai_confidence: Optional[float] = None
    attachment_url: Optional[str] = None
    attachment_name: Optional[str] = None
    reply_to_id: Optional[int] = None
    reactions: Optional[Dict[str, List[int]]] = {}
    edit_count: int
    created_at: datetime
    updated_at: datetime
    edited_by_id: Optional[int] = None
    
    class Config:
        from_attributes = True


class ChatMessageDetailedResponse(ChatMessageResponse):
    """Detailed message response with thread info"""
    read_by_count: Optional[int] = 0
    attachments: List[ChatAttachmentResponse] = []


# ============================================================================
# CHAT ROOM SCHEMAS
# ============================================================================

class ChatRoomBase(BaseModel):
    """Base room schema"""
    name: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = Field(None, max_length=500)
    type: RoomTypeEnum = RoomTypeEnum.ONE_TO_ONE


class ChatRoomCreate(ChatRoomBase):
    """Create room schema"""
    participant_ids: List[int] = []
    work_order_id: Optional[int] = None
    inspection_id: Optional[int] = None
    quote_id: Optional[int] = None


class ChatRoomOneToOneCreate(BaseModel):
    """Create one-to-one room schema"""
    other_user_id: int


class ChatRoomUpdate(BaseModel):
    """Update room schema"""
    name: Optional[str] = Field(None, min_length=1, max_length=255)
    description: Optional[str] = None
    is_pinned: Optional[bool] = None
    is_favorite: Optional[bool] = None


class ChatRoomResponse(ChatRoomBase):
    """Room response schema"""
    id: int
    status: RoomStatusEnum
    created_by_id: int
    participant_count: int
    last_message_at: Optional[datetime] = None
    last_message_text: Optional[str] = None
    is_pinned: bool
    is_favorite: bool
    unread_count: int
    created_at: datetime
    updated_at: datetime
    archived_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True


class ChatRoomDetailedResponse(ChatRoomResponse):
    """Detailed room response"""
    participants: List[ChatParticipantResponse] = []
    latest_messages: List[ChatMessageResponse] = []
    total_messages: int = 0


# ============================================================================
# SETTINGS SCHEMAS
# ============================================================================

class ChatSettingBase(BaseModel):
    """Base settings schema"""
    notifications_enabled: bool = True
    sound_enabled: bool = True
    show_read_receipts: bool = True
    show_typing_indicator: bool = True
    auto_download_media: bool = False
    download_quality: str = "standard"
    allow_screenshots: bool = True


class ChatSettingUpdate(ChatSettingBase):
    """Update settings schema"""
    pass


class ChatSettingResponse(ChatSettingBase):
    """Settings response schema"""
    id: int
    user_id: int
    chat_room_id: int
    
    class Config:
        from_attributes = True


# ============================================================================
# READ RECEIPT SCHEMAS
# ============================================================================

class ReadReceiptResponse(BaseModel):
    """Read receipt response schema"""
    id: int
    message_id: int
    user_id: int
    read_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# BATCH OPERATIONS SCHEMAS
# ============================================================================

class BulkMarkAsReadRequest(BaseModel):
    """Bulk mark as read request"""
    message_ids: List[int] = Field(..., min_items=1, max_items=100)


class BulkAddParticipantsRequest(BaseModel):
    """Bulk add participants request"""
    user_ids: List[int] = Field(..., min_items=1)


class BulkRemoveParticipantsRequest(BaseModel):
    """Bulk remove participants request"""
    user_ids: List[int] = Field(..., min_items=1)


# ============================================================================
# SEARCH & FILTER SCHEMAS
# ============================================================================

class ChatSearchRequest(BaseModel):
    """Search request schema"""
    query: str = Field(..., min_length=1, max_length=255)
    room_id: Optional[int] = None
    message_type: Optional[MessageTypeEnum] = None
    from_date: Optional[datetime] = None
    to_date: Optional[datetime] = None
    sender_id: Optional[int] = None


class ChatMessageFilter(BaseModel):
    """Message filter schema"""
    room_id: int
    message_type: Optional[MessageTypeEnum] = None
    sender_id: Optional[int] = None
    include_deleted: bool = False
    limit: int = Field(50, ge=1, le=100)
    offset: int = Field(0, ge=0)


# ============================================================================
# STATISTICS & ANALYTICS SCHEMAS
# ============================================================================

class ChatRoomStatsResponse(BaseModel):
    """Room statistics response"""
    room_id: int
    participant_count: int
    total_messages: int
    ai_messages: int
    last_activity: Optional[datetime] = None
    creator_messages: int


class UserChatStatsResponse(BaseModel):
    """User chat statistics"""
    total_unread: int
    active_chats: int
    archived_chats: int
    total_sent_messages: int


class ChatActivityResponse(BaseModel):
    """Chat activity response"""
    room_id: int
    activity_type: str  # 'message', 'participant_joined', etc.
    user_id: Optional[int] = None
    timestamp: datetime
    details: Optional[Dict[str, Any]] = None


# ============================================================================
# NOTIFICATION SCHEMAS
# ============================================================================

class ChatNotificationPayload(BaseModel):
    """Chat notification payload"""
    room_id: int
    message_id: int
    sender_id: int
    sender_name: str
    message_preview: str
    notification_type: str  # 'new_message', 'mentioned', etc.
    created_at: datetime


# ============================================================================
# ERROR RESPONSE SCHEMAS
# ============================================================================

class ErrorResponse(BaseModel):
    """Error response schema"""
    error: str
    error_ar: str
    status_code: int
    details: Optional[Dict[str, Any]] = None


class ValidationErrorResponse(BaseModel):
    """Validation error response"""
    error: str = "Validation Error"
    error_ar: str = "خطأ في التحقق"
    errors: List[Dict[str, str]] = []


# ============================================================================
# PAGINATION SCHEMAS
# ============================================================================

class PaginatedMessagesResponse(BaseModel):
    """Paginated messages response"""
    messages: List[ChatMessageResponse]
    total: int
    page: int
    per_page: int
    has_more: bool


class PaginatedRoomsResponse(BaseModel):
    """Paginated rooms response"""
    rooms: List[ChatRoomResponse]
    total: int
    page: int
    per_page: int


# ============================================================================
# COMPLEX OPERATION SCHEMAS
# ============================================================================

class CreateGroupChatRequest(BaseModel):
    """Create group chat request"""
    name: str = Field(..., min_length=1, max_length=255)
    description: Optional[str] = None
    participant_ids: List[int] = Field(..., min_items=2, max_items=100)
    room_type: RoomTypeEnum = RoomTypeEnum.GROUP


class TransferRoomOwnershipRequest(BaseModel):
    """Transfer room ownership request"""
    new_owner_id: int


class ExportChatRequest(BaseModel):
    """Export chat request"""
    format: str = Field("pdf", regex="^(pdf|json|csv)$")
    include_attachments: bool = False


class ImportChatRequest(BaseModel):
    """Import chat request"""
    file_url: str
    format: str


# ============================================================================
# END OF SCHEMAS
# ============================================================================