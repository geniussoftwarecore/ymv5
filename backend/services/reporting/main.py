from fastapi import FastAPI, HTTPException, Depends, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime, timedelta
import os
from dotenv import load_dotenv
import logging
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

load_dotenv()

# إعداد السجل
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# إعدادات قاعدة البيانات
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://user:password@localhost:5433/yaman_hybrid")
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(bind=engine)

def get_db():
    """الحصول على جلسة قاعدة البيانات"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI(
    title="Reporting Service",
    description="خدمة التقارير - Reports Service",
    version="2.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ================================
# نماذج Pydantic
# ================================

class RatingDistribution(BaseModel):
    """توزيع التقييمات"""
    rating_level: str
    count: int
    percentage: float

class CustomerRatingReport(BaseModel):
    """تقرير تقييم العملاء"""
    report_name: str = "تقرير تقييم العملاء للخدمة"
    total_ratings: int
    average_rating: float
    rating_period: Dict[str, str]
    distribution: List[RatingDistribution]
    detailed_stats: Dict[str, Any]
    generated_at: datetime

class DailyRatingsReport(BaseModel):
    """تقرير التقييمات اليومي"""
    report_date: str
    total_ratings: int
    average_rating: float
    excellent: int
    good: int
    fair: int
    poor: int
    very_poor: int

class MonthlyRatingsReport(BaseModel):
    """تقرير التقييمات الشهري"""
    report_month: str
    total_ratings: int
    average_rating: float
    excellent: int
    good: int
    fair: int
    poor: int
    very_poor: int

# ================================
# Endpoints - الصحة والمعلومات
# ================================

@app.get("/health", tags=["Health"])
async def health_check():
    """فحص صحة الخدمة - Health check"""
    return {
        "status": "healthy",
        "service": "reporting_service",
        "timestamp": datetime.utcnow().isoformat()
    }

@app.get("/", tags=["Info"])
async def root():
    return {
        "message": "Reporting Service",
        "version": "2.0.0",
        "endpoints": {
            "ratings_report": "/api/v1/reports/customer-ratings",
            "daily_ratings": "/api/v1/reports/daily-ratings",
            "monthly_ratings": "/api/v1/reports/monthly-ratings"
        }
    }

# ================================
# Endpoints - التقارير
# Reports Endpoints
# ================================

@app.get("/api/v1/reports/customer-ratings", 
         response_model=CustomerRatingReport,
         tags=["Reports"])
async def get_customer_ratings_report(
    start_date: Optional[datetime] = Query(None, description="تاريخ البداية (YYYY-MM-DD)"),
    end_date: Optional[datetime] = Query(None, description="تاريخ النهاية (YYYY-MM-DD)"),
    db = Depends(get_db)
):
    """
    تقرير تقييم العملاء للخدمة (التقرير السادس)
    Customer Service Rating Report
    
    يعرض:
    - إجمالي التقييمات
    - متوسط التقييم
    - توزيع التقييمات حسب المستويات
    - إحصائيات تفصيلية
    """
    try:
        # تحديد الفترة الزمنية (30 يوم افتراضي)
        if not end_date:
            end_date = datetime.utcnow()
        if not start_date:
            start_date = end_date - timedelta(days=30)
        
        # استعلام البيانات من قاعدة البيانات
        query = """
        SELECT 
            rating_level,
            COUNT(*) as count,
            overall_rating
        FROM work_orders.customer_ratings
        WHERE created_at BETWEEN :start_date AND :end_date
            AND is_verified = TRUE
        GROUP BY rating_level, overall_rating
        ORDER BY overall_rating DESC
        """
        
        result = db.execute(
            text(query),
            {
                "start_date": start_date,
                "end_date": end_date
            }
        ).fetchall()
        
        # معالجة النتائج
        total_ratings = sum(row[1] for row in result)
        distribution = []
        
        rating_mapping = {
            'excellent': 5,
            'good': 4,
            'fair': 3,
            'poor': 2,
            'very_poor': 1
        }
        
        ratings_by_level = {}
        for row in result:
            level = row[0]
            count = row[1]
            if level not in ratings_by_level:
                ratings_by_level[level] = 0
            ratings_by_level[level] += count
        
        for level, numeric_rating in rating_mapping.items():
            count = ratings_by_level.get(level, 0)
            percentage = (count / total_ratings * 100) if total_ratings > 0 else 0
            distribution.append(RatingDistribution(
                rating_level=level,
                count=count,
                percentage=round(percentage, 2)
            ))
        
        # حساب متوسط التقييم
        query_avg = """
        SELECT 
            COUNT(*) as total,
            AVG(overall_rating) as avg_rating,
            AVG(service_quality_rating) as avg_service_quality,
            AVG(staff_behavior_rating) as avg_staff_behavior,
            AVG(time_efficiency_rating) as avg_time_efficiency,
            AVG(price_value_rating) as avg_price_value
        FROM work_orders.customer_ratings
        WHERE created_at BETWEEN :start_date AND :end_date
            AND is_verified = TRUE
        """
        
        stats_result = db.execute(
            text(query_avg),
            {
                "start_date": start_date,
                "end_date": end_date
            }
        ).fetchone()
        
        avg_rating = float(stats_result[1]) if stats_result[1] else 0
        
        detailed_stats = {
            "total_verified_ratings": total_ratings,
            "average_overall_rating": round(avg_rating, 2),
            "average_service_quality": round(float(stats_result[2]), 2) if stats_result[2] else 0,
            "average_staff_behavior": round(float(stats_result[3]), 2) if stats_result[3] else 0,
            "average_time_efficiency": round(float(stats_result[4]), 2) if stats_result[4] else 0,
            "average_price_value": round(float(stats_result[5]), 2) if stats_result[5] else 0,
        }
        
        return CustomerRatingReport(
            report_name="تقرير تقييم العملاء للخدمة",
            total_ratings=total_ratings,
            average_rating=round(avg_rating, 2),
            rating_period={
                "start_date": start_date.date().isoformat(),
                "end_date": end_date.date().isoformat()
            },
            distribution=distribution,
            detailed_stats=detailed_stats,
            generated_at=datetime.utcnow()
        )
        
    except Exception as e:
        logger.error(f"خطأ في إنشاء تقرير التقييمات: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/reports/daily-ratings",
         response_model=List[DailyRatingsReport],
         tags=["Reports"])
async def get_daily_ratings_report(
    start_date: Optional[datetime] = Query(None, description="تاريخ البداية"),
    end_date: Optional[datetime] = Query(None, description="تاريخ النهاية"),
    db = Depends(get_db)
):
    """
    التقارير اليومية للتقييمات
    Daily ratings reports
    """
    try:
        if not end_date:
            end_date = datetime.utcnow()
        if not start_date:
            start_date = end_date - timedelta(days=7)
        
        query = """
        SELECT 
            DATE(created_at) as rating_date,
            COUNT(*) as total_ratings,
            AVG(overall_rating) as avg_rating,
            COUNT(CASE WHEN rating_level = 'excellent' THEN 1 END) as excellent,
            COUNT(CASE WHEN rating_level = 'good' THEN 1 END) as good,
            COUNT(CASE WHEN rating_level = 'fair' THEN 1 END) as fair,
            COUNT(CASE WHEN rating_level = 'poor' THEN 1 END) as poor,
            COUNT(CASE WHEN rating_level = 'very_poor' THEN 1 END) as very_poor
        FROM work_orders.customer_ratings
        WHERE created_at BETWEEN :start_date AND :end_date
            AND is_verified = TRUE
        GROUP BY DATE(created_at)
        ORDER BY rating_date DESC
        """
        
        results = db.execute(
            text(query),
            {
                "start_date": start_date,
                "end_date": end_date
            }
        ).fetchall()
        
        daily_reports = []
        for row in results:
            daily_reports.append(DailyRatingsReport(
                report_date=row[0].isoformat() if row[0] else "",
                total_ratings=row[1] or 0,
                average_rating=round(float(row[2]), 2) if row[2] else 0,
                excellent=row[3] or 0,
                good=row[4] or 0,
                fair=row[5] or 0,
                poor=row[6] or 0,
                very_poor=row[7] or 0
            ))
        
        return daily_reports
        
    except Exception as e:
        logger.error(f"خطأ في إنشاء التقارير اليومية: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/reports/monthly-ratings",
         response_model=List[MonthlyRatingsReport],
         tags=["Reports"])
async def get_monthly_ratings_report(
    start_date: Optional[datetime] = Query(None, description="تاريخ البداية"),
    end_date: Optional[datetime] = Query(None, description="تاريخ النهاية"),
    db = Depends(get_db)
):
    """
    التقارير الشهرية للتقييمات
    Monthly ratings reports
    """
    try:
        if not end_date:
            end_date = datetime.utcnow()
        if not start_date:
            start_date = end_date - timedelta(days=180)
        
        query = """
        SELECT 
            DATE_TRUNC('month', created_at) as rating_month,
            COUNT(*) as total_ratings,
            AVG(overall_rating) as avg_rating,
            COUNT(CASE WHEN rating_level = 'excellent' THEN 1 END) as excellent,
            COUNT(CASE WHEN rating_level = 'good' THEN 1 END) as good,
            COUNT(CASE WHEN rating_level = 'fair' THEN 1 END) as fair,
            COUNT(CASE WHEN rating_level = 'poor' THEN 1 END) as poor,
            COUNT(CASE WHEN rating_level = 'very_poor' THEN 1 END) as very_poor
        FROM work_orders.customer_ratings
        WHERE created_at BETWEEN :start_date AND :end_date
            AND is_verified = TRUE
        GROUP BY DATE_TRUNC('month', created_at)
        ORDER BY rating_month DESC
        """
        
        results = db.execute(
            text(query),
            {
                "start_date": start_date,
                "end_date": end_date
            }
        ).fetchall()
        
        monthly_reports = []
        for row in results:
            monthly_reports.append(MonthlyRatingsReport(
                report_month=row[0].isoformat() if row[0] else "",
                total_ratings=row[1] or 0,
                average_rating=round(float(row[2]), 2) if row[2] else 0,
                excellent=row[3] or 0,
                good=row[4] or 0,
                fair=row[5] or 0,
                poor=row[6] or 0,
                very_poor=row[7] or 0
            ))
        
        return monthly_reports
        
    except Exception as e:
        logger.error(f"خطأ في إنشاء التقارير الشهرية: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))