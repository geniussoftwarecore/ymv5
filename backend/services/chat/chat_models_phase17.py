# ============================================================================
# PHASE 17: Chat Module - SQLAlchemy Models
# Complete ORM models for chat system
# ============================================================================

from sqlalchemy import (
    Column, Integer, String, Text, DateTime, Boolean, ForeignKey,
    Enum, JSONB, Float, UniqueConstraint, CheckConstraint, Index
)
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
from enum import Enum as PyEnum

Base = declarative_base()

# ============================================================================
# ENUMS
# ============================================================================

class ChatMessageTypeEnum(str, PyEnum):
    """Types of chat messages"""
    TEXT = "text"
    IMAGE = "image"
    FILE = "file"
    AI_RESPONSE = "ai_response"
    SYSTEM = "system"
    WORK_ORDER_NOTIFICATION = "work_order_notification"
    INSPECTION_NOTIFICATION = "inspection_notification"
    SALES_NOTIFICATION = "sales_notification"


class ChatRoomTypeEnum(str, PyEnum):
    """Types of chat rooms"""
    ONE_TO_ONE = "one_to_one"
    GROUP = "group"
    AI_SUPPORT = "ai_support"
    TEAM_DISCUSSION = "team_discussion"
    WORK_ORDER_CHAT = "work_order_chat"


class ChatMessageStatusEnum(str, PyEnum):
    """Status of messages"""
    SENT = "sent"
    DELIVERED = "delivered"
    READ = "read"
    FAILED = "failed"


class ChatRoomStatusEnum(str, PyEnum):
    """Status of chat rooms"""
    ACTIVE = "active"
    ARCHIVED = "archived"
    CLOSED = "closed"


# ============================================================================
# MODELS
# ============================================================================

class ChatRoom(Base):
    """Chat room model - represents a conversation space"""
    __tablename__ = "chat_rooms"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    type = Column(Enum(ChatRoomTypeEnum), default=ChatRoomTypeEnum.ONE_TO_ONE)
    status = Column(Enum(ChatRoomStatusEnum), default=ChatRoomStatusEnum.ACTIVE)
    
    # Creator
    created_by_id = Column(Integer, ForeignKey('users.id', ondelete='SET NULL'), nullable=True)
    participant_count = Column(Integer, default=2)
    
    # Related entities
    work_order_id = Column(Integer, ForeignKey('work_orders.id', ondelete='SET NULL'), nullable=True)
    inspection_id = Column(Integer, ForeignKey('inspections.id', ondelete='SET NULL'), nullable=True)
    quote_id = Column(Integer, nullable=True)
    
    # Metadata
    last_message_at = Column(DateTime, default=datetime.utcnow)
    last_message_text = Column(Text, nullable=True)
    is_pinned = Column(Boolean, default=False)
    is_favorite = Column(Boolean, default=False)
    unread_count = Column(Integer, default=0)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    archived_at = Column(DateTime, nullable=True)
    
    # Relationships
    participants = relationship("ChatParticipant", back_populates="chat_room", cascade="all, delete-orphan")
    messages = relationship("ChatMessage", back_populates="chat_room", cascade="all, delete-orphan")
    settings = relationship("ChatSetting", back_populates="chat_room", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index('idx_chat_rooms_created_by', 'created_by_id'),
        Index('idx_chat_rooms_work_order', 'work_order_id'),
        Index('idx_chat_rooms_inspection', 'inspection_id'),
        Index('idx_chat_rooms_status', 'status'),
        Index('idx_chat_rooms_type', 'type'),
        Index('idx_chat_rooms_updated_at', 'updated_at'),
    )


class ChatParticipant(Base):
    """Chat participant model - user membership in a room"""
    __tablename__ = "chat_participants"
    
    id = Column(Integer, primary_key=True, index=True)
    chat_room_id = Column(Integer, ForeignKey('chat_rooms.id', ondelete='CASCADE'), nullable=False)
    user_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    
    # Roles
    is_admin = Column(Boolean, default=False)
    is_muted = Column(Boolean, default=False)
    
    # Read tracking
    last_read_at = Column(DateTime, nullable=True)
    unread_count = Column(Integer, default=0)
    
    # Timestamps
    joined_at = Column(DateTime, default=datetime.utcnow)
    left_at = Column(DateTime, nullable=True)
    is_active = Column(Boolean, default=True)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    chat_room = relationship("ChatRoom", back_populates="participants")
    
    __table_args__ = (
        UniqueConstraint('chat_room_id', 'user_id', name='uq_chat_room_user'),
        Index('idx_chat_participants_room', 'chat_room_id'),
        Index('idx_chat_participants_user', 'user_id'),
        Index('idx_chat_participants_active', 'chat_room_id'),
        Index('idx_chat_participants_unread', 'user_id', 'unread_count'),
    )


class ChatMessage(Base):
    """Chat message model - individual messages in a room"""
    __tablename__ = "chat_messages"
    
    id = Column(Integer, primary_key=True, index=True)
    chat_room_id = Column(Integer, ForeignKey('chat_rooms.id', ondelete='CASCADE'), nullable=False)
    sender_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    
    # Content
    message_type = Column(Enum(ChatMessageTypeEnum), default=ChatMessageTypeEnum.TEXT)
    content = Column(Text, nullable=True)
    
    # AI response
    is_ai_generated = Column(Boolean, default=False)
    ai_model = Column(String(100), nullable=True)
    ai_confidence = Column(Float, nullable=True)
    
    # File attachments
    attachment_url = Column(String(500), nullable=True)
    attachment_name = Column(String(255), nullable=True)
    attachment_size = Column(Integer, nullable=True)
    attachment_type = Column(String(50), nullable=True)
    
    # Status
    status = Column(Enum(ChatMessageStatusEnum), default=ChatMessageStatusEnum.SENT)
    
    # Threading
    reply_to_id = Column(Integer, ForeignKey('chat_messages.id', ondelete='SET NULL'), nullable=True)
    
    # Reactions
    reactions = Column(JSONB, default={})
    
    # Related entities
    work_order_id = Column(Integer, ForeignKey('work_orders.id', ondelete='SET NULL'), nullable=True)
    inspection_id = Column(Integer, ForeignKey('inspections.id', ondelete='SET NULL'), nullable=True)
    quote_id = Column(Integer, nullable=True)
    
    # Edit tracking
    edited_by_id = Column(Integer, ForeignKey('users.id', ondelete='SET NULL'), nullable=True)
    edit_count = Column(Integer, default=0)
    edit_history = Column(JSONB, default=[])
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    deleted_at = Column(DateTime, nullable=True)
    
    # Relationships
    chat_room = relationship("ChatRoom", back_populates="messages")
    read_receipts = relationship("MessageReadReceipt", back_populates="message", cascade="all, delete-orphan")
    attachments = relationship("ChatAttachment", back_populates="message", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index('idx_chat_messages_room', 'chat_room_id'),
        Index('idx_chat_messages_sender', 'sender_id'),
        Index('idx_chat_messages_created_at', 'chat_room_id', 'created_at'),
        Index('idx_chat_messages_type', 'message_type'),
        Index('idx_chat_messages_ai', 'chat_room_id'),
        Index('idx_chat_messages_status', 'status'),
        Index('idx_chat_messages_work_order', 'work_order_id'),
        Index('idx_chat_messages_reply_to', 'reply_to_id'),
    )


class MessageReadReceipt(Base):
    """Read receipt model - tracks who read which messages"""
    __tablename__ = "message_read_receipts"
    
    id = Column(Integer, primary_key=True, index=True)
    message_id = Column(Integer, ForeignKey('chat_messages.id', ondelete='CASCADE'), nullable=False)
    user_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    
    read_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    message = relationship("ChatMessage", back_populates="read_receipts")
    
    __table_args__ = (
        UniqueConstraint('message_id', 'user_id', name='uq_message_user_receipt'),
        Index('idx_message_receipts_message', 'message_id'),
        Index('idx_message_receipts_user', 'user_id'),
    )


class ChatAttachment(Base):
    """Attachment model - file uploads in chat"""
    __tablename__ = "chat_attachments"
    
    id = Column(Integer, primary_key=True, index=True)
    message_id = Column(Integer, ForeignKey('chat_messages.id', ondelete='CASCADE'), nullable=False)
    
    # File info
    file_name = Column(String(255), nullable=False)
    file_size = Column(Integer, nullable=False)
    file_type = Column(String(50), nullable=False)
    file_url = Column(String(500), nullable=False)
    storage_path = Column(String(500), nullable=True)
    
    # Metadata
    uploaded_by_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    thumbnail_url = Column(String(500), nullable=True)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    message = relationship("ChatMessage", back_populates="attachments")
    
    __table_args__ = (
        Index('idx_attachments_message', 'message_id'),
        Index('idx_attachments_uploaded_by', 'uploaded_by_id'),
    )


class ChatSetting(Base):
    """User chat settings per room"""
    __tablename__ = "chat_settings"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    chat_room_id = Column(Integer, ForeignKey('chat_rooms.id', ondelete='CASCADE'), nullable=False)
    
    # Notifications
    notifications_enabled = Column(Boolean, default=True)
    sound_enabled = Column(Boolean, default=True)
    
    # Display
    show_read_receipts = Column(Boolean, default=True)
    show_typing_indicator = Column(Boolean, default=True)
    
    # Storage
    auto_download_media = Column(Boolean, default=False)
    download_quality = Column(String(20), default='standard')
    
    # Privacy
    allow_screenshots = Column(Boolean, default=True)
    
    # Relationships
    chat_room = relationship("ChatRoom", back_populates="settings")
    
    __table_args__ = (
        UniqueConstraint('user_id', 'chat_room_id', name='uq_user_room_settings'),
        Index('idx_chat_settings_user', 'user_id'),
        Index('idx_chat_settings_room', 'chat_room_id'),
    )


class ChatSearchHistory(Base):
    """Search history for quick lookup"""
    __tablename__ = "chat_search_history"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey('users.id', ondelete='CASCADE'), nullable=False)
    chat_room_id = Column(Integer, ForeignKey('chat_rooms.id', ondelete='CASCADE'), nullable=True)
    
    search_term = Column(String(255), nullable=False)
    searched_at = Column(DateTime, default=datetime.utcnow)
    
    __table_args__ = (
        Index('idx_search_history_user', 'user_id'),
        Index('idx_search_history_room', 'chat_room_id'),
    )


# ============================================================================
# END OF MODELS
# ============================================================================