# ============================================================================
# PHASE 17: Chat Module - FastAPI Endpoints
# REST API endpoints for chat system
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, Query, UploadFile, File, Form
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime

from .chat_models_phase17 import (
    ChatMessageTypeEnum, ChatRoomTypeEnum, ChatMessageStatusEnum, ChatRoomStatusEnum
)
from .chat_schemas_phase17 import (
    ChatRoomResponse, ChatRoomCreate, ChatRoomUpdate, ChatRoomDetailedResponse,
    ChatMessageResponse, ChatMessageCreate, ChatMessageUpdate, ChatMessageDetailedResponse,
    ChatParticipantResponse, ChatParticipantCreate, ChatParticipantUpdate,
    ChatSettingResponse, ChatSettingUpdate,
    BulkMarkAsReadRequest, BulkAddParticipantsRequest, BulkRemoveParticipantsRequest,
    PaginatedMessagesResponse, PaginatedRoomsResponse,
    CreateGroupChatRequest, ErrorResponse, ChatRoomStatsResponse
)
from .chat_crud_phase17 import (
    ChatRoomCRUD, ChatParticipantCRUD, ChatMessageCRUD, ReadReceiptCRUD,
    AttachmentCRUD, ChatSettingCRUD, ChatAnalyticsCRUD
)

# ============================================================================
# ROUTER SETUP
# ============================================================================

router = APIRouter(
    prefix="/api/v1/chat",
    tags=["chat"],
    responses={
        404: {"model": ErrorResponse, "description": "Not found"},
        403: {"model": ErrorResponse, "description": "Forbidden"},
        401: {"model": ErrorResponse, "description": "Unauthorized"}
    }
)

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def get_current_user(token: str = Depends(...)) -> int:
    """Extract user ID from token (simplified)"""
    # In production, verify JWT token and extract user_id
    return 1  # Placeholder


async def get_db() -> Session:
    """Get database session"""
    # Implementation depends on your DB setup
    pass


def check_room_access(user_id: int, room_id: int, db: Session):
    """Check if user is participant in room"""
    participant = db.query(ChatParticipantCRUD).filter(
        ChatParticipantCRUD.chat_room_id == room_id,
        ChatParticipantCRUD.user_id == user_id,
        ChatParticipantCRUD.is_active == True
    ).first()
    
    if not participant:
        raise HTTPException(
            status_code=403,
            detail="ليس لديك وصول إلى هذه الغرفة | You don't have access to this room"
        )


# ============================================================================
# CHAT ROOMS ENDPOINTS
# ============================================================================

@router.post("/rooms/create", response_model=ChatRoomResponse, status_code=201)
async def create_chat_room(
    room_data: ChatRoomCreate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a new chat room
    
    - **name**: Room name
    - **type**: Room type (one_to_one, group, ai_support, etc.)
    - **participant_ids**: List of user IDs to add
    """
    try:
        if room_data.type == RoomTypeEnum.ONE_TO_ONE and len(room_data.participant_ids) != 1:
            raise HTTPException(
                status_code=400,
                detail="غرفة واحد لواحد يجب أن تحتوي على مستخدم واحد فقط | One-to-one room must have exactly one participant"
            )
        
        if room_data.type == RoomTypeEnum.ONE_TO_ONE:
            room = ChatRoomCRUD.create_one_to_one_room(
                db,
                current_user_id,
                room_data.participant_ids[0],
                current_user_id
            )
        else:
            room = ChatRoomCRUD.create_group_room(
                db,
                room_data.name,
                room_data.description,
                room_data.type,
                current_user_id,
                room_data.participant_ids
            )
        
        if room_data.work_order_id:
            room.work_order_id = room_data.work_order_id
        if room_data.inspection_id:
            room.inspection_id = room_data.inspection_id
        
        db.commit()
        return room
    
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/rooms/one-to-one", response_model=ChatRoomResponse)
async def create_one_to_one_room(
    room_data: ChatRoomOneToOneCreate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Create or get existing one-to-one chat room"""
    try:
        room = ChatRoomCRUD.create_one_to_one_room(
            db,
            current_user_id,
            room_data.other_user_id,
            current_user_id
        )
        return room
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/rooms", response_model=PaginatedRoomsResponse)
async def get_user_rooms(
    page: int = Query(1, ge=1),
    per_page: int = Query(20, ge=1, le=100),
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all chat rooms for current user"""
    try:
        offset = (page - 1) * per_page
        
        rooms = ChatRoomCRUD.get_user_rooms(db, current_user_id)
        total = len(rooms)
        paginated_rooms = rooms[offset:offset + per_page]
        
        return PaginatedRoomsResponse(
            rooms=[ChatRoomResponse.from_orm(r) for r in paginated_rooms],
            total=total,
            page=page,
            per_page=per_page,
            has_more=(offset + per_page) < total
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/rooms/{room_id}", response_model=ChatRoomDetailedResponse)
async def get_room_details(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get detailed room information"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        room = ChatRoomCRUD.get_room_by_id(db, room_id)
        if not room:
            raise HTTPException(status_code=404, detail="الغرفة غير موجودة | Room not found")
        
        participants = ChatParticipantCRUD.get_room_participants(db, room_id)
        messages = ChatMessageCRUD.get_room_messages(db, room_id, limit=20)
        
        return ChatRoomDetailedResponse(
            **{**room.__dict__},
            participants=[ChatParticipantResponse.from_orm(p) for p in participants],
            latest_messages=[ChatMessageResponse.from_orm(m) for m in messages],
            total_messages=ChatAnalyticsCRUD.get_room_message_count(db, room_id)
        )
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/rooms/{room_id}", response_model=ChatRoomResponse)
async def update_room(
    room_id: int,
    room_update: ChatRoomUpdate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update room properties"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        room = ChatRoomCRUD.update_room(db, room_id, **room_update.dict(exclude_unset=True))
        if not room:
            raise HTTPException(status_code=404, detail="الغرفة غير موجودة | Room not found")
        
        return room
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/rooms/{room_id}/archive", response_model=ChatRoomResponse)
async def archive_room(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Archive a room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        room = ChatRoomCRUD.archive_room(db, room_id)
        if not room:
            raise HTTPException(status_code=404, detail="الغرفة غير موجودة | Room not found")
        
        return room
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/rooms/search", response_model=List[ChatRoomResponse])
async def search_rooms(
    query: str = Query(..., min_length=1),
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Search chat rooms by name"""
    try:
        rooms = ChatRoomCRUD.search_rooms(db, current_user_id, query)
        return [ChatRoomResponse.from_orm(r) for r in rooms]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# CHAT MESSAGES ENDPOINTS
# ============================================================================

@router.post("/rooms/{room_id}/messages", response_model=ChatMessageResponse, status_code=201)
async def send_message(
    room_id: int,
    message_data: ChatMessageCreate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Send a new message to room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        message = ChatMessageCRUD.create_message(
            db,
            room_id,
            current_user_id,
            message_data.content,
            message_data.message_type,
            reply_to_id=message_data.reply_to_id,
            attachment_url=message_data.attachment_url,
            attachment_name=message_data.attachment_name,
            attachment_size=message_data.attachment_size,
            attachment_type=message_data.attachment_type,
            work_order_id=message_data.work_order_id,
            inspection_id=message_data.inspection_id
        )
        
        return ChatMessageResponse.from_orm(message)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/rooms/{room_id}/messages", response_model=PaginatedMessagesResponse)
async def get_room_messages(
    room_id: int,
    page: int = Query(1, ge=1),
    per_page: int = Query(50, ge=1, le=100),
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get messages in room with pagination"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        offset = (page - 1) * per_page
        messages = ChatMessageCRUD.get_room_messages(db, room_id, limit=per_page, offset=offset)
        total = ChatAnalyticsCRUD.get_room_message_count(db, room_id)
        
        return PaginatedMessagesResponse(
            messages=[ChatMessageResponse.from_orm(m) for m in messages],
            total=total,
            page=page,
            per_page=per_page,
            has_more=(offset + per_page) < total
        )
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/messages/{message_id}", response_model=ChatMessageDetailedResponse)
async def get_message_details(
    message_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get detailed message information"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        check_room_access(current_user_id, message.chat_room_id, db)
        
        read_count = ReadReceiptCRUD.get_message_read_count(db, message_id)
        attachments = AttachmentCRUD.get_message_attachments(db, message_id)
        
        message_dict = ChatMessageResponse.from_orm(message).dict()
        message_dict['read_by_count'] = read_count
        message_dict['attachments'] = [ChatAttachmentResponse.from_orm(a) for a in attachments]
        
        return ChatMessageDetailedResponse(**message_dict)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/messages/{message_id}", response_model=ChatMessageResponse)
async def edit_message(
    message_id: int,
    message_update: ChatMessageUpdate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Edit a message (only sender can edit)"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        if message.sender_id != current_user_id:
            raise HTTPException(status_code=403, detail="لا يمكنك تعديل رسالة شخص آخر | Cannot edit someone else's message")
        
        updated_message = ChatMessageCRUD.update_message(
            db,
            message_id,
            current_user_id,
            content=message_update.content
        )
        
        return ChatMessageResponse.from_orm(updated_message)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/messages/{message_id}", status_code=204)
async def delete_message(
    message_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Delete a message (soft delete)"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        if message.sender_id != current_user_id:
            raise HTTPException(status_code=403, detail="لا يمكنك حذف رسالة شخص آخر | Cannot delete someone else's message")
        
        ChatMessageCRUD.delete_message(db, message_id)
        
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/messages/{message_id}/read", response_model=ChatMessageResponse)
async def mark_message_as_read(
    message_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Mark message as read"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        ReadReceiptCRUD.mark_as_read(db, message_id, current_user_id)
        updated_message = ChatMessageCRUD.update_message_status(
            db,
            message_id,
            ChatMessageStatusEnum.READ
        )
        
        return ChatMessageResponse.from_orm(updated_message)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/rooms/{room_id}/mark-all-read", status_code=200)
async def mark_room_as_read(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Mark all messages in room as read"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        count = ReadReceiptCRUD.mark_room_as_read(db, room_id, current_user_id)
        
        return {"message": f"تم وضع علامة على {count} رسائل | Marked {count} messages as read"}
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/messages/{message_id}/reactions/{emoji}", status_code=200)
async def add_reaction(
    message_id: int,
    emoji: str,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Add emoji reaction to message"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        ChatMessageCRUD.add_reaction(db, message_id, current_user_id, emoji)
        
        return {"message": "تم إضافة التفاعل | Reaction added"}
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/messages/{message_id}/reactions/{emoji}", status_code=204)
async def remove_reaction(
    message_id: int,
    emoji: str,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Remove emoji reaction from message"""
    try:
        message = ChatMessageCRUD.get_message_by_id(db, message_id)
        if not message:
            raise HTTPException(status_code=404, detail="الرسالة غير موجودة | Message not found")
        
        ChatMessageCRUD.remove_reaction(db, message_id, current_user_id, emoji)
        
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# PARTICIPANTS ENDPOINTS
# ============================================================================

@router.get("/rooms/{room_id}/participants", response_model=List[ChatParticipantResponse])
async def get_room_participants(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all participants in room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        participants = ChatParticipantCRUD.get_room_participants(db, room_id)
        return [ChatParticipantResponse.from_orm(p) for p in participants]
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/rooms/{room_id}/participants", response_model=ChatParticipantResponse, status_code=201)
async def add_participant(
    room_id: int,
    participant_data: ChatParticipantCreate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Add participant to room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        participant = ChatParticipantCRUD.add_participant(
            db,
            room_id,
            participant_data.user_id,
            participant_data.is_admin
        )
        
        return ChatParticipantResponse.from_orm(participant)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/rooms/{room_id}/participants/{user_id}", status_code=204)
async def remove_participant(
    room_id: int,
    user_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Remove participant from room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        if not ChatParticipantCRUD.remove_participant(db, room_id, user_id):
            raise HTTPException(status_code=404, detail="المشارك غير موجود | Participant not found")
    
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/rooms/{room_id}/participants/{user_id}", response_model=ChatParticipantResponse)
async def update_participant(
    room_id: int,
    user_id: int,
    participant_update: ChatParticipantUpdate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update participant settings"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        participant = ChatParticipantCRUD.update_participant(
            db,
            room_id,
            user_id,
            **participant_update.dict(exclude_unset=True)
        )
        
        if not participant:
            raise HTTPException(status_code=404, detail="المشارك غير موجود | Participant not found")
        
        return ChatParticipantResponse.from_orm(participant)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# SETTINGS ENDPOINTS
# ============================================================================

@router.get("/rooms/{room_id}/settings", response_model=ChatSettingResponse)
async def get_room_settings(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get user's settings for room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        settings = ChatSettingCRUD.get_or_create_settings(db, current_user_id, room_id)
        return ChatSettingResponse.from_orm(settings)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/rooms/{room_id}/settings", response_model=ChatSettingResponse)
async def update_room_settings(
    room_id: int,
    settings_update: ChatSettingUpdate,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update user's settings for room"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        settings = ChatSettingCRUD.update_settings(
            db,
            current_user_id,
            room_id,
            **settings_update.dict(exclude_unset=True)
        )
        
        return ChatSettingResponse.from_orm(settings)
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# STATISTICS ENDPOINTS
# ============================================================================

@router.get("/stats/user")
async def get_user_stats(
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get user's chat statistics"""
    try:
        unread = ChatAnalyticsCRUD.get_user_unread_count(db, current_user_id)
        active_chats = ChatAnalyticsCRUD.get_active_chats_count(db, current_user_id)
        
        return {
            "total_unread": unread,
            "active_chats": active_chats
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/stats/room/{room_id}", response_model=ChatRoomStatsResponse)
async def get_room_stats(
    room_id: int,
    current_user_id: int = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get room statistics"""
    try:
        check_room_access(current_user_id, room_id, db)
        
        room = ChatRoomCRUD.get_room_by_id(db, room_id)
        if not room:
            raise HTTPException(status_code=404, detail="الغرفة غير موجودة | Room not found")
        
        message_count = ChatAnalyticsCRUD.get_room_message_count(db, room_id)
        ai_messages = len(ChatMessageCRUD.get_ai_messages(db, room_id))
        
        return ChatRoomStatsResponse(
            room_id=room_id,
            participant_count=room.participant_count,
            total_messages=message_count,
            ai_messages=ai_messages,
            last_activity=room.last_message_at,
            creator_messages=0  # Calculate from DB
        )
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ============================================================================
# HEALTH CHECK
# ============================================================================

@router.get("/health", status_code=200)
async def health_check():
    """Check chat service health"""
    return {
        "status": "operational",
        "service": "chat_service_phase17",
        "version": "1.0",
        "timestamp": datetime.utcnow()
    }


# ============================================================================
# END OF ENDPOINTS
# ============================================================================