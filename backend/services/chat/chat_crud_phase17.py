# ============================================================================
# PHASE 17: Chat Module - CRUD Operations
# Database operations for chat system
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, desc, func
from typing import List, Optional, Tuple
from datetime import datetime, timedelta
from .chat_models_phase17 import (
    ChatRoom, ChatParticipant, ChatMessage, MessageReadReceipt,
    ChatAttachment, ChatSetting, ChatSearchHistory,
    ChatMessageTypeEnum, ChatRoomTypeEnum, ChatMessageStatusEnum, ChatRoomStatusEnum
)

# ============================================================================
# CHAT ROOM CRUD
# ============================================================================

class ChatRoomCRUD:
    """CRUD operations for chat rooms"""
    
    @staticmethod
    def create_one_to_one_room(
        db: Session,
        user1_id: int,
        user2_id: int,
        created_by_id: int
    ) -> Optional[ChatRoom]:
        """Create or get existing one-to-one chat room"""
        # Check if room already exists
        existing_room = db.query(ChatRoom).filter(
            ChatRoom.type == ChatRoomTypeEnum.ONE_TO_ONE,
            ChatRoom.participants.any(ChatParticipant.user_id == user1_id),
            ChatRoom.participants.any(ChatParticipant.user_id == user2_id)
        ).first()
        
        if existing_room:
            return existing_room
        
        # Create new room
        room = ChatRoom(
            name=f"Direct Message {user1_id} - {user2_id}",
            type=ChatRoomTypeEnum.ONE_TO_ONE,
            created_by_id=created_by_id,
            participant_count=2
        )
        db.add(room)
        db.flush()
        
        # Add participants
        ChatParticipantCRUD.add_participant(db, room.id, user1_id, is_admin=True)
        ChatParticipantCRUD.add_participant(db, room.id, user2_id, is_admin=False)
        
        db.commit()
        return room
    
    @staticmethod
    def create_group_room(
        db: Session,
        name: str,
        description: str,
        room_type: ChatRoomTypeEnum,
        created_by_id: int,
        participant_ids: List[int]
    ) -> Optional[ChatRoom]:
        """Create a new group chat room"""
        room = ChatRoom(
            name=name,
            description=description,
            type=room_type,
            created_by_id=created_by_id,
            participant_count=len(participant_ids)
        )
        db.add(room)
        db.flush()
        
        # Add creator as admin
        ChatParticipantCRUD.add_participant(db, room.id, created_by_id, is_admin=True)
        
        # Add other participants
        for participant_id in participant_ids:
            if participant_id != created_by_id:
                ChatParticipantCRUD.add_participant(db, room.id, participant_id)
        
        db.commit()
        return room
    
    @staticmethod
    def get_room_by_id(db: Session, room_id: int) -> Optional[ChatRoom]:
        """Get room by ID"""
        return db.query(ChatRoom).filter(ChatRoom.id == room_id).first()
    
    @staticmethod
    def get_user_rooms(db: Session, user_id: int, limit: int = 50) -> List[ChatRoom]:
        """Get all active chat rooms for user"""
        return db.query(ChatRoom).join(ChatParticipant).filter(
            ChatParticipant.user_id == user_id,
            ChatParticipant.is_active == True,
            ChatRoom.status != ChatRoomStatusEnum.CLOSED
        ).order_by(desc(ChatRoom.last_message_at)).limit(limit).all()
    
    @staticmethod
    def get_room_with_unread_count(db: Session, room_id: int, user_id: int) -> Tuple[Optional[ChatRoom], int]:
        """Get room and unread message count for user"""
        room = ChatRoomCRUD.get_room_by_id(db, room_id)
        if not room:
            return None, 0
        
        participant = db.query(ChatParticipant).filter(
            ChatParticipant.chat_room_id == room_id,
            ChatParticipant.user_id == user_id
        ).first()
        
        unread_count = participant.unread_count if participant else 0
        return room, unread_count
    
    @staticmethod
    def update_room(db: Session, room_id: int, **kwargs) -> Optional[ChatRoom]:
        """Update room properties"""
        room = ChatRoomCRUD.get_room_by_id(db, room_id)
        if room:
            for key, value in kwargs.items():
                if hasattr(room, key):
                    setattr(room, key, value)
            room.updated_at = datetime.utcnow()
            db.commit()
        return room
    
    @staticmethod
    def archive_room(db: Session, room_id: int) -> Optional[ChatRoom]:
        """Archive a room"""
        return ChatRoomCRUD.update_room(
            db,
            room_id,
            status=ChatRoomStatusEnum.ARCHIVED,
            archived_at=datetime.utcnow()
        )
    
    @staticmethod
    def close_room(db: Session, room_id: int) -> Optional[ChatRoom]:
        """Close a room"""
        return ChatRoomCRUD.update_room(db, room_id, status=ChatRoomStatusEnum.CLOSED)
    
    @staticmethod
    def search_rooms(db: Session, user_id: int, query: str) -> List[ChatRoom]:
        """Search rooms by name or description"""
        return db.query(ChatRoom).join(ChatParticipant).filter(
            ChatParticipant.user_id == user_id,
            or_(
                ChatRoom.name.ilike(f"%{query}%"),
                ChatRoom.description.ilike(f"%{query}%")
            )
        ).all()


# ============================================================================
# CHAT PARTICIPANT CRUD
# ============================================================================

class ChatParticipantCRUD:
    """CRUD operations for chat participants"""
    
    @staticmethod
    def add_participant(
        db: Session,
        room_id: int,
        user_id: int,
        is_admin: bool = False
    ) -> Optional[ChatParticipant]:
        """Add user to chat room"""
        # Check if already participant
        existing = db.query(ChatParticipant).filter(
            ChatParticipant.chat_room_id == room_id,
            ChatParticipant.user_id == user_id
        ).first()
        
        if existing:
            if not existing.is_active:
                existing.is_active = True
                existing.left_at = None
                existing.joined_at = datetime.utcnow()
            return existing
        
        participant = ChatParticipant(
            chat_room_id=room_id,
            user_id=user_id,
            is_admin=is_admin
        )
        db.add(participant)
        
        # Update room participant count
        room = ChatRoomCRUD.get_room_by_id(db, room_id)
        if room:
            room.participant_count = db.query(func.count(ChatParticipant.id)).filter(
                ChatParticipant.chat_room_id == room_id,
                ChatParticipant.is_active == True
            ).scalar() + 1
        
        db.commit()
        return participant
    
    @staticmethod
    def remove_participant(db: Session, room_id: int, user_id: int) -> bool:
        """Remove user from chat room"""
        participant = db.query(ChatParticipant).filter(
            ChatParticipant.chat_room_id == room_id,
            ChatParticipant.user_id == user_id
        ).first()
        
        if participant:
            participant.is_active = False
            participant.left_at = datetime.utcnow()
            
            # Update room participant count
            room = ChatRoomCRUD.get_room_by_id(db, room_id)
            if room:
                room.participant_count = db.query(func.count(ChatParticipant.id)).filter(
                    ChatParticipant.chat_room_id == room_id,
                    ChatParticipant.is_active == True
                ).scalar()
            
            db.commit()
            return True
        
        return False
    
    @staticmethod
    def get_room_participants(db: Session, room_id: int, active_only: bool = True) -> List[ChatParticipant]:
        """Get all participants in room"""
        query = db.query(ChatParticipant).filter(ChatParticipant.chat_room_id == room_id)
        if active_only:
            query = query.filter(ChatParticipant.is_active == True)
        return query.all()
    
    @staticmethod
    def update_participant(db: Session, room_id: int, user_id: int, **kwargs) -> Optional[ChatParticipant]:
        """Update participant settings"""
        participant = db.query(ChatParticipant).filter(
            ChatParticipant.chat_room_id == room_id,
            ChatParticipant.user_id == user_id
        ).first()
        
        if participant:
            for key, value in kwargs.items():
                if hasattr(participant, key):
                    setattr(participant, key, value)
            db.commit()
        
        return participant


# ============================================================================
# CHAT MESSAGE CRUD
# ============================================================================

class ChatMessageCRUD:
    """CRUD operations for chat messages"""
    
    @staticmethod
    def create_message(
        db: Session,
        room_id: int,
        sender_id: int,
        content: str,
        message_type: ChatMessageTypeEnum = ChatMessageTypeEnum.TEXT,
        **kwargs
    ) -> Optional[ChatMessage]:
        """Create new message"""
        message = ChatMessage(
            chat_room_id=room_id,
            sender_id=sender_id,
            content=content,
            message_type=message_type,
            **kwargs
        )
        db.add(message)
        db.commit()
        return message
    
    @staticmethod
    def get_message_by_id(db: Session, message_id: int) -> Optional[ChatMessage]:
        """Get message by ID"""
        return db.query(ChatMessage).filter(
            ChatMessage.id == message_id,
            ChatMessage.deleted_at == None
        ).first()
    
    @staticmethod
    def get_room_messages(
        db: Session,
        room_id: int,
        limit: int = 50,
        offset: int = 0
    ) -> List[ChatMessage]:
        """Get messages in room (newest first)"""
        return db.query(ChatMessage).filter(
            ChatMessage.chat_room_id == room_id,
            ChatMessage.deleted_at == None
        ).order_by(desc(ChatMessage.created_at)).limit(limit).offset(offset).all()
    
    @staticmethod
    def get_messages_since(
        db: Session,
        room_id: int,
        since: datetime
    ) -> List[ChatMessage]:
        """Get messages since specific timestamp"""
        return db.query(ChatMessage).filter(
            ChatMessage.chat_room_id == room_id,
            ChatMessage.created_at > since,
            ChatMessage.deleted_at == None
        ).order_by(ChatMessage.created_at).all()
    
    @staticmethod
    def update_message(
        db: Session,
        message_id: int,
        edited_by_id: int,
        **kwargs
    ) -> Optional[ChatMessage]:
        """Update message content"""
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message:
            for key, value in kwargs.items():
                if hasattr(message, key) and key not in ['id', 'created_at', 'sender_id']:
                    setattr(message, key, value)
            message.edited_by_id = edited_by_id
            message.updated_at = datetime.utcnow()
            db.commit()
        return message
    
    @staticmethod
    def delete_message(db: Session, message_id: int) -> bool:
        """Soft delete message"""
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message:
            message.deleted_at = datetime.utcnow()
            db.commit()
            return True
        return False
    
    @staticmethod
    def update_message_status(
        db: Session,
        message_id: int,
        status: ChatMessageStatusEnum
    ) -> Optional[ChatMessage]:
        """Update message delivery/read status"""
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message:
            message.status = status
            db.commit()
        return message
    
    @staticmethod
    def get_ai_messages(db: Session, room_id: int) -> List[ChatMessage]:
        """Get AI-generated messages in room"""
        return db.query(ChatMessage).filter(
            ChatMessage.chat_room_id == room_id,
            ChatMessage.is_ai_generated == True,
            ChatMessage.deleted_at == None
        ).order_by(desc(ChatMessage.created_at)).all()
    
    @staticmethod
    def add_reaction(db: Session, message_id: int, user_id: int, emoji: str) -> Optional[ChatMessage]:
        """Add emoji reaction to message"""
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message:
            if message.reactions is None:
                message.reactions = {}
            
            if emoji not in message.reactions:
                message.reactions[emoji] = []
            
            if user_id not in message.reactions[emoji]:
                message.reactions[emoji].append(user_id)
            
            db.commit()
        return message
    
    @staticmethod
    def remove_reaction(db: Session, message_id: int, user_id: int, emoji: str) -> Optional[ChatMessage]:
        """Remove emoji reaction from message"""
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message and message.reactions and emoji in message.reactions:
            if user_id in message.reactions[emoji]:
                message.reactions[emoji].remove(user_id)
                if not message.reactions[emoji]:
                    del message.reactions[emoji]
            db.commit()
        return message


# ============================================================================
# READ RECEIPT CRUD
# ============================================================================

class ReadReceiptCRUD:
    """CRUD operations for message read receipts"""
    
    @staticmethod
    def mark_as_read(db: Session, message_id: int, user_id: int) -> Optional[MessageReadReceipt]:
        """Mark message as read by user"""
        receipt = db.query(MessageReadReceipt).filter(
            MessageReadReceipt.message_id == message_id,
            MessageReadReceipt.user_id == user_id
        ).first()
        
        if not receipt:
            receipt = MessageReadReceipt(
                message_id=message_id,
                user_id=user_id,
                read_at=datetime.utcnow()
            )
            db.add(receipt)
        
        # Update message status
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if message and message.status != ChatMessageStatusEnum.READ:
            message.status = ChatMessageStatusEnum.READ
        
        db.commit()
        return receipt
    
    @staticmethod
    def mark_room_as_read(db: Session, room_id: int, user_id: int) -> int:
        """Mark all messages in room as read"""
        messages = db.query(ChatMessage).filter(
            ChatMessage.chat_room_id == room_id,
            ChatMessage.status != ChatMessageStatusEnum.READ,
            ChatMessage.deleted_at == None
        ).all()
        
        count = 0
        for message in messages:
            ReadReceiptCRUD.mark_as_read(db, message.id, user_id)
            count += 1
        
        # Update participant unread count
        ChatParticipantCRUD.update_participant(db, room_id, user_id, unread_count=0, last_read_at=datetime.utcnow())
        
        db.commit()
        return count
    
    @staticmethod
    def get_message_read_count(db: Session, message_id: int) -> int:
        """Get number of users who read message"""
        return db.query(func.count(MessageReadReceipt.id)).filter(
            MessageReadReceipt.message_id == message_id
        ).scalar()


# ============================================================================
# ATTACHMENT CRUD
# ============================================================================

class AttachmentCRUD:
    """CRUD operations for chat attachments"""
    
    @staticmethod
    def create_attachment(
        db: Session,
        message_id: int,
        file_name: str,
        file_size: int,
        file_type: str,
        file_url: str,
        uploaded_by_id: int,
        **kwargs
    ) -> Optional[ChatAttachment]:
        """Create attachment record"""
        attachment = ChatAttachment(
            message_id=message_id,
            file_name=file_name,
            file_size=file_size,
            file_type=file_type,
            file_url=file_url,
            uploaded_by_id=uploaded_by_id,
            **kwargs
        )
        db.add(attachment)
        db.commit()
        return attachment
    
    @staticmethod
    def get_message_attachments(db: Session, message_id: int) -> List[ChatAttachment]:
        """Get all attachments for a message"""
        return db.query(ChatAttachment).filter(
            ChatAttachment.message_id == message_id
        ).all()
    
    @staticmethod
    def get_room_attachments(db: Session, room_id: int) -> List[ChatAttachment]:
        """Get all attachments in a room"""
        return db.query(ChatAttachment).join(ChatMessage).filter(
            ChatMessage.chat_room_id == room_id
        ).all()


# ============================================================================
# CHAT SETTING CRUD
# ============================================================================

class ChatSettingCRUD:
    """CRUD operations for chat settings"""
    
    @staticmethod
    def get_or_create_settings(db: Session, user_id: int, room_id: int) -> ChatSetting:
        """Get or create user settings for room"""
        settings = db.query(ChatSetting).filter(
            ChatSetting.user_id == user_id,
            ChatSetting.chat_room_id == room_id
        ).first()
        
        if not settings:
            settings = ChatSetting(user_id=user_id, chat_room_id=room_id)
            db.add(settings)
            db.commit()
        
        return settings
    
    @staticmethod
    def update_settings(db: Session, user_id: int, room_id: int, **kwargs) -> Optional[ChatSetting]:
        """Update user settings"""
        settings = ChatSettingCRUD.get_or_create_settings(db, user_id, room_id)
        
        for key, value in kwargs.items():
            if hasattr(settings, key):
                setattr(settings, key, value)
        
        db.commit()
        return settings


# ============================================================================
# ANALYTICS & UTILITIES
# ============================================================================

class ChatAnalyticsCRUD:
    """Analytics and utility operations"""
    
    @staticmethod
    def get_user_unread_count(db: Session, user_id: int) -> int:
        """Get total unread messages count for user"""
        return db.query(func.sum(ChatParticipant.unread_count)).filter(
            ChatParticipant.user_id == user_id,
            ChatParticipant.is_active == True
        ).scalar() or 0
    
    @staticmethod
    def get_room_message_count(db: Session, room_id: int) -> int:
        """Get total messages in room"""
        return db.query(func.count(ChatMessage.id)).filter(
            ChatMessage.chat_room_id == room_id,
            ChatMessage.deleted_at == None
        ).scalar()
    
    @staticmethod
    def archive_old_messages(db: Session, days_old: int = 90) -> int:
        """Soft delete messages older than N days"""
        cutoff_date = datetime.utcnow() - timedelta(days=days_old)
        
        messages = db.query(ChatMessage).filter(
            ChatMessage.created_at < cutoff_date,
            ChatMessage.deleted_at == None
        ).all()
        
        count = len(messages)
        for message in messages:
            message.deleted_at = datetime.utcnow()
        
        db.commit()
        return count
    
    @staticmethod
    def get_active_chats_count(db: Session, user_id: int) -> int:
        """Get count of active chats for user"""
        return db.query(func.count(ChatRoom.id)).join(ChatParticipant).filter(
            ChatParticipant.user_id == user_id,
            ChatParticipant.is_active == True,
            ChatRoom.status == ChatRoomStatusEnum.ACTIVE
        ).scalar()


# ============================================================================
# END OF CRUD OPERATIONS
# ============================================================================