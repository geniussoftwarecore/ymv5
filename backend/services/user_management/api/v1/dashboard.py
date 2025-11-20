"""
Dashboard API endpoints - لوحة التحكم
Provides statistics, analytics, and key metrics based on user role
توفير الإحصائيات والتحليلات والمؤشرات الرئيسية حسب دور المستخدم
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import text, func
from datetime import datetime, timedelta
from typing import List, Dict, Any, Optional
from pydantic import BaseModel

from db.session import get_db
from db.models import User, UserRole, UserStatus
from api.deps import get_current_user
from schemas.user import UserResponse

# ==================== Schemas ====================

class DashboardStatistic(BaseModel):
    """إحصائية فردية - Individual Statistic"""
    title: str
    value: int | float | str
    icon: str
    color: str  # color code مثل 'success', 'warning', 'danger'
    trend: Optional[str] = None  # 'up', 'down', 'stable'
    trend_value: Optional[float] = None  # نسبة التغيير

class RecentActivity(BaseModel):
    """نشاط حديث - Recent Activity"""
    id: int
    title: str
    description: str
    timestamp: datetime
    user_name: str
    activity_type: str
    icon: str

class PerformanceMetric(BaseModel):
    """مقياس أداء - Performance Metric"""
    name: str
    value: float
    target: Optional[float] = None
    status: str  # 'excellent', 'good', 'fair', 'poor'
    trend: Optional[str] = None

class ChartData(BaseModel):
    """بيانات الرسم البياني - Chart Data"""
    labels: List[str]
    datasets: List[Dict[str, Any]]

class AdminDashboard(BaseModel):
    """لوحة التحكم الإدارية - Admin Dashboard"""
    statistics: List[DashboardStatistic]
    recent_activities: List[RecentActivity]
    technician_performance: List[PerformanceMetric]
    daily_work_orders_chart: ChartData
    fault_distribution_chart: ChartData
    revenue_chart: ChartData
    weekly_heatmap: ChartData

class TechnicianDashboard(BaseModel):
    """لوحة تحكم الفني - Technician Dashboard"""
    statistics: List[DashboardStatistic]
    today_tasks: List[Dict[str, Any]]
    pending_tasks: List[Dict[str, Any]]
    performance_metrics: List[PerformanceMetric]

class CustomerDashboard(BaseModel):
    """لوحة تحكم العميل - Customer Dashboard"""
    statistics: List[DashboardStatistic]
    active_orders: List[Dict[str, Any]]
    completed_orders: List[Dict[str, Any]]
    recent_payments: List[Dict[str, Any]]

# ==================== Router ====================

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])

# ==================== Helper Functions ====================

async def get_admin_statistics(db) -> List[DashboardStatistic]:
    """الحصول على إحصائيات المسؤول"""
    try:
        # عدد المستخدمين النشطين
        active_users = db.execute(
            text("SELECT COUNT(*) FROM user_management.users WHERE status = 'Active' AND is_active = true")
        ).scalar()
        
        # عدد أوامر العمل المفتوحة
        open_orders = db.execute(
            text("SELECT COUNT(*) FROM work_orders.work_orders WHERE status IN ('Assigned', 'In Progress')")
        ).scalar()
        
        # عدد الفحوصات المعلقة
        pending_inspections = db.execute(
            text("""
                SELECT COUNT(*) FROM work_orders.work_order_tasks 
                WHERE status IN ('Pending', 'In Progress') AND task_type = 'Inspection'
            """)
        ).scalar()
        
        # إجمالي الإيرادات (هذا الشهر)
        current_month_revenue = db.execute(
            text("""
                SELECT COALESCE(SUM(amount), 0) FROM analytics.revenue_records 
                WHERE EXTRACT(MONTH FROM invoice_date) = EXTRACT(MONTH FROM CURRENT_DATE)
                AND EXTRACT(YEAR FROM invoice_date) = EXTRACT(YEAR FROM CURRENT_DATE)
                AND status = 'Paid'
            """)
        ).scalar() or 0
        
        return [
            DashboardStatistic(
                title="المستخدمون النشطون",
                value=active_users or 0,
                icon="👥",
                color="success",
                trend="up",
                trend_value=5.2
            ),
            DashboardStatistic(
                title="أوامر العمل المفتوحة",
                value=open_orders or 0,
                icon="📋",
                color="warning",
                trend="down",
                trend_value=2.1
            ),
            DashboardStatistic(
                title="الفحوصات المعلقة",
                value=pending_inspections or 0,
                icon="🔍",
                color="danger",
                trend="stable"
            ),
            DashboardStatistic(
                title="إجمالي الإيرادات (هذا الشهر)",
                value=f"YER {float(current_month_revenue):,.0f}",
                icon="💰",
                color="success",
                trend="up",
                trend_value=12.5
            )
        ]
    except Exception as e:
        print(f"Error in get_admin_statistics: {e}")
        return []

async def get_recent_activities(db, limit: int = 10) -> List[RecentActivity]:
    """الحصول على الأنشطة الحديثة"""
    try:
        activities = db.execute(
            text("""
                SELECT 
                    al.id,
                    al.activity_title as title,
                    al.activity_description as description,
                    al.created_at as timestamp,
                    u.full_name as user_name,
                    al.activity_type,
                    'info' as icon
                FROM analytics.activity_logs al
                JOIN user_management.users u ON u.id = al.user_id
                ORDER BY al.created_at DESC
                LIMIT :limit
            """),
            {"limit": limit}
        ).fetchall()
        
        return [
            RecentActivity(
                id=act[0],
                title=act[1] or "نشاط",
                description=act[2] or "",
                timestamp=act[3],
                user_name=act[4],
                activity_type=act[5],
                icon=act[6]
            )
            for act in activities
        ]
    except Exception as e:
        print(f"Error in get_recent_activities: {e}")
        return []

async def get_technician_performance(db, limit: int = 5) -> List[PerformanceMetric]:
    """الحصول على أداء الفنيين"""
    try:
        technicians = db.execute(
            text("""
                SELECT 
                    u.full_name,
                    COALESCE(tp.completion_rate, 0),
                    COALESCE(tp.avg_rating, 0),
                    COALESCE(tp.customer_satisfaction_score, 0)
                FROM user_management.users u
                LEFT JOIN analytics.technician_performance tp ON u.id = tp.technician_id
                WHERE u.role = 'Engineer'
                ORDER BY COALESCE(tp.completion_rate, 0) DESC
                LIMIT :limit
            """),
            {"limit": limit}
        ).fetchall()
        
        return [
            PerformanceMetric(
                name=tech[0],
                value=float(tech[1]),
                target=100.0,
                status="excellent" if float(tech[1]) >= 90 else "good" if float(tech[1]) >= 70 else "fair",
                trend="up"
            )
            for tech in technicians
        ]
    except Exception as e:
        print(f"Error in get_technician_performance: {e}")
        return []

async def get_daily_work_orders_chart(db, days: int = 7) -> ChartData:
    """الحصول على مخطط أوامر العمل اليومية"""
    try:
        end_date = datetime.now().date()
        start_date = end_date - timedelta(days=days)
        
        data = db.execute(
            text("""
                SELECT 
                    DATE(created_at) as date,
                    COUNT(*) as count
                FROM work_orders.work_orders
                WHERE DATE(created_at) >= :start_date
                GROUP BY DATE(created_at)
                ORDER BY date
            """),
            {"start_date": start_date}
        ).fetchall()
        
        labels = []
        values = []
        for record in data:
            labels.append(record[0].strftime("%Y-%m-%d"))
            values.append(record[1])
        
        return ChartData(
            labels=labels or ["لا توجد بيانات"],
            datasets=[
                {
                    "label": "أوامر العمل",
                    "data": values or [0],
                    "borderColor": "rgb(46, 125, 50)",
                    "backgroundColor": "rgba(46, 125, 50, 0.1)"
                }
            ]
        )
    except Exception as e:
        print(f"Error in get_daily_work_orders_chart: {e}")
        return ChartData(labels=[], datasets=[])

async def get_fault_distribution_chart(db) -> ChartData:
    """الحصول على مخطط توزيع الأعطال"""
    try:
        faults = db.execute(
            text("""
                SELECT 
                    fault_category,
                    COUNT(*) as count
                FROM analytics.fault_logs
                GROUP BY fault_category
                ORDER BY count DESC
                LIMIT 10
            """)
        ).fetchall()
        
        labels = []
        values = []
        colors = [
            "rgba(255, 99, 132, 0.8)",
            "rgba(54, 162, 235, 0.8)",
            "rgba(255, 206, 86, 0.8)",
            "rgba(75, 192, 192, 0.8)",
            "rgba(153, 102, 255, 0.8)"
        ]
        
        for idx, (category, count) in enumerate(faults):
            labels.append(category or "غير محدد")
            values.append(count)
        
        return ChartData(
            labels=labels or ["لا توجد بيانات"],
            datasets=[
                {
                    "label": "الأعطال",
                    "data": values or [0],
                    "backgroundColor": colors[:len(values)]
                }
            ]
        )
    except Exception as e:
        print(f"Error in get_fault_distribution_chart: {e}")
        return ChartData(labels=[], datasets=[])

async def get_revenue_chart(db, days: int = 30) -> ChartData:
    """الحصول على مخطط الإيرادات"""
    try:
        end_date = datetime.now().date()
        start_date = end_date - timedelta(days=days)
        
        data = db.execute(
            text("""
                SELECT 
                    DATE(invoice_date) as date,
                    COALESCE(SUM(amount), 0) as revenue
                FROM analytics.revenue_records
                WHERE DATE(invoice_date) >= :start_date AND status = 'Paid'
                GROUP BY DATE(invoice_date)
                ORDER BY date
            """),
            {"start_date": start_date}
        ).fetchall()
        
        labels = []
        values = []
        for record in data:
            labels.append(record[0].strftime("%Y-%m-%d"))
            values.append(float(record[1]))
        
        return ChartData(
            labels=labels or ["لا توجد بيانات"],
            datasets=[
                {
                    "label": "الإيرادات (YER)",
                    "data": values or [0],
                    "borderColor": "rgb(46, 125, 50)",
                    "backgroundColor": "rgba(46, 125, 50, 0.1)",
                    "fill": True
                }
            ]
        )
    except Exception as e:
        print(f"Error in get_revenue_chart: {e}")
        return ChartData(labels=[], datasets=[])

async def get_weekly_heatmap(db) -> ChartData:
    """الحصول على خريطة الحرارة الأسبوعية"""
    try:
        data = db.execute(
            text("""
                SELECT 
                    day_of_week,
                    hour_of_day,
                    work_orders_count
                FROM analytics.weekly_heatmap
                ORDER BY day_of_week, hour_of_day
            """)
        ).fetchall()
        
        days = ["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
        hours = [f"{i:02d}:00" for i in range(24)]
        
        # Create heatmap matrix
        heatmap = [[0] * 24 for _ in range(7)]
        
        for day, hour, count in data:
            if 0 <= day < 7 and 0 <= hour < 24:
                heatmap[day][hour] = count
        
        return ChartData(
            labels=days,
            datasets=[
                {
                    "label": "النشاط",
                    "data": heatmap,
                    "hours": hours
                }
            ]
        )
    except Exception as e:
        print(f"Error in get_weekly_heatmap: {e}")
        return ChartData(labels=[], datasets=[])

# ==================== Endpoints ====================

@router.get("/admin", response_model=AdminDashboard)
async def get_admin_dashboard(
    db = Depends(get_db),
    current_user: UserResponse = Depends(get_current_user)
):
    """
    الحصول على لوحة تحكم المسؤول
    Get Admin Dashboard - يتطلب صلاحية Admin
    """
    # التحقق من الصلاحيات
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=403,
            detail="لا توجد صلاحيات كافية - Insufficient permissions"
        )
    
    try:
        # جمع جميع البيانات
        statistics = await get_admin_statistics(db)
        activities = await get_recent_activities(db, limit=10)
        technician_perf = await get_technician_performance(db, limit=5)
        daily_orders = await get_daily_work_orders_chart(db, days=7)
        faults = await get_fault_distribution_chart(db)
        revenue = await get_revenue_chart(db, days=30)
        heatmap = await get_weekly_heatmap(db)
        
        return AdminDashboard(
            statistics=statistics,
            recent_activities=activities,
            technician_performance=technician_perf,
            daily_work_orders_chart=daily_orders,
            fault_distribution_chart=faults,
            revenue_chart=revenue,
            weekly_heatmap=heatmap
        )
    except Exception as e:
        print(f"Error in admin dashboard: {e}")
        raise HTTPException(status_code=500, detail="خطأ في جلب بيانات لوحة التحكم")

@router.get("/technician", response_model=TechnicianDashboard)
async def get_technician_dashboard(
    db = Depends(get_db),
    current_user: UserResponse = Depends(get_current_user)
):
    """
    الحصول على لوحة تحكم الفني
    Get Technician Dashboard - يتطلب صلاحية Engineer/Technician
    """
    if current_user.role not in [UserRole.ENGINEER, UserRole.SUPERVISOR]:
        raise HTTPException(status_code=403, detail="Insufficient permissions")
    
    try:
        # مهام اليوم
        today_start = datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)
        today_tasks = db.execute(
            text("""
                SELECT 
                    wo.id,
                    wo.order_number,
                    wo.title,
                    wo.status,
                    wo.scheduled_date
                FROM work_orders.work_orders wo
                WHERE wo.assigned_to = :technician_id
                AND DATE(wo.scheduled_date) = CURRENT_DATE
                LIMIT 10
            """),
            {"technician_id": current_user.id}
        ).fetchall()
        
        # المهام المعلقة
        pending_tasks = db.execute(
            text("""
                SELECT 
                    wo.id,
                    wo.order_number,
                    wo.title,
                    wo.priority,
                    wo.estimated_completion
                FROM work_orders.work_orders wo
                WHERE wo.assigned_to = :technician_id
                AND wo.status IN ('Assigned', 'In Progress')
                ORDER BY wo.priority DESC, wo.estimated_completion ASC
                LIMIT 10
            """),
            {"technician_id": current_user.id}
        ).fetchall()
        
        # الإحصائيات الشخصية
        tech_stats = db.execute(
            text("""
                SELECT 
                    COUNT(*) as total,
                    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) as completed,
                    SUM(CASE WHEN status IN ('Assigned', 'In Progress') THEN 1 ELSE 0 END) as pending
                FROM work_orders.work_orders
                WHERE assigned_to = :technician_id
            """),
            {"technician_id": current_user.id}
        ).fetchone()
        
        statistics = [
            DashboardStatistic(
                title="إجمالي المهام",
                value=tech_stats[0] or 0,
                icon="📋",
                color="info"
            ),
            DashboardStatistic(
                title="المهام المكتملة",
                value=tech_stats[1] or 0,
                icon="✅",
                color="success"
            ),
            DashboardStatistic(
                title="المهام المعلقة",
                value=tech_stats[2] or 0,
                icon="⏳",
                color="warning"
            )
        ]
        
        return TechnicianDashboard(
            statistics=statistics,
            today_tasks=[dict(zip(['id', 'order_number', 'title', 'status', 'scheduled_date'], task)) for task in today_tasks],
            pending_tasks=[dict(zip(['id', 'order_number', 'title', 'priority', 'estimated_completion'], task)) for task in pending_tasks],
            performance_metrics=[
                PerformanceMetric(
                    name="معدل الإنجاز",
                    value=(tech_stats[1] / tech_stats[0] * 100) if tech_stats[0] else 0,
                    target=100.0,
                    status="good"
                )
            ]
        )
    except Exception as e:
        print(f"Error in technician dashboard: {e}")
        raise HTTPException(status_code=500, detail="خطأ في جلب بيانات لوحة التحكم")

@router.get("/customer", response_model=CustomerDashboard)
async def get_customer_dashboard(
    db = Depends(get_db),
    current_user: UserResponse = Depends(get_current_user)
):
    """
    الحصول على لوحة تحكم العميل
    Get Customer Dashboard
    """
    if current_user.role != UserRole.CUSTOMER:
        raise HTTPException(status_code=403, detail="Insufficient permissions")
    
    try:
        # الطلبات النشطة
        active_orders = db.execute(
            text("""
                SELECT 
                    id, order_number, title, status, 
                    estimated_completion, total_amount
                FROM work_orders.work_orders
                WHERE customer_id = :customer_id
                AND status IN ('Draft', 'Assigned', 'In Progress', 'Pending Final Inspection')
                ORDER BY created_at DESC
                LIMIT 10
            """),
            {"customer_id": current_user.id}
        ).fetchall()
        
        # الطلبات المكتملة
        completed_orders = db.execute(
            text("""
                SELECT 
                    id, order_number, title, 
                    completed_at, total_amount
                FROM work_orders.work_orders
                WHERE customer_id = :customer_id
                AND status = 'Completed'
                ORDER BY completed_at DESC
                LIMIT 10
            """),
            {"customer_id": current_user.id}
        ).fetchall()
        
        # الدفعات الأخيرة
        recent_payments = db.execute(
            text("""
                SELECT 
                    id, amount, currency, status, payment_date
                FROM analytics.revenue_records
                WHERE customer_id = :customer_id
                ORDER BY invoice_date DESC
                LIMIT 5
            """),
            {"customer_id": current_user.id}
        ).fetchall()
        
        # الإحصائيات
        stats = db.execute(
            text("""
                SELECT 
                    COUNT(*) as total,
                    COALESCE(SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END), 0) as completed,
                    COALESCE(SUM(total_amount), 0) as total_spent
                FROM work_orders.work_orders
                WHERE customer_id = :customer_id
            """),
            {"customer_id": current_user.id}
        ).fetchone()
        
        statistics = [
            DashboardStatistic(
                title="إجمالي الطلبات",
                value=stats[0] or 0,
                icon="📋",
                color="info"
            ),
            DashboardStatistic(
                title="الطلبات المكتملة",
                value=stats[1] or 0,
                icon="✅",
                color="success"
            ),
            DashboardStatistic(
                title="إجمالي الإنفاق",
                value=f"YER {float(stats[2]):,.0f}",
                icon="💰",
                color="warning"
            )
        ]
        
        return CustomerDashboard(
            statistics=statistics,
            active_orders=[dict(zip(['id', 'order_number', 'title', 'status', 'estimated_completion', 'total_amount'], order)) for order in active_orders],
            completed_orders=[dict(zip(['id', 'order_number', 'title', 'completed_at', 'total_amount'], order)) for order in completed_orders],
            recent_payments=[dict(zip(['id', 'amount', 'currency', 'status', 'payment_date'], payment)) for payment in recent_payments]
        )
    except Exception as e:
        print(f"Error in customer dashboard: {e}")
        raise HTTPException(status_code=500, detail="خطأ في جلب بيانات لوحة التحكم")

@router.get("/stats")
async def get_quick_stats(
    db = Depends(get_db),
    current_user: UserResponse = Depends(get_current_user)
):
    """
    الحصول على الإحصائيات السريعة
    Get Quick Statistics
    """
    try:
        if current_user.role == UserRole.ADMIN:
            stats = await get_admin_statistics(db)
        else:
            stats = []
        
        return {"data": stats}
    except Exception as e:
        print(f"Error in quick stats: {e}")
        raise HTTPException(status_code=500, detail="خطأ في جلب الإحصائيات")