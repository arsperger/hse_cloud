from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse
import psycopg2
from psycopg2.extras import RealDictCursor
import boto3
from botocore.client import Config
import os
from datetime import datetime

app = FastAPI(title="HSE Web Service", version="1.0.0")

# Database configuration
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT", "6432")
DB_NAME = os.getenv("DB_NAME")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")

# S3 configuration
S3_ENDPOINT = os.getenv("S3_ENDPOINT", "https://storage.yandexcloud.net")
S3_ACCESS_KEY = os.getenv("S3_ACCESS_KEY")
S3_SECRET_KEY = os.getenv("S3_SECRET_KEY")
S3_BUCKET = os.getenv("S3_BUCKET")

# Validate required environment variables
required_vars = {
    "DB_HOST": DB_HOST,
    "DB_NAME": DB_NAME,
    "DB_USER": DB_USER,
    "DB_PASSWORD": DB_PASSWORD,
    "S3_ACCESS_KEY": S3_ACCESS_KEY,
    "S3_SECRET_KEY": S3_SECRET_KEY,
    "S3_BUCKET": S3_BUCKET
}

missing_vars = [var for var, value in required_vars.items() if not value]
if missing_vars:
    raise ValueError(f"Missing required environment variables: {', '.join(missing_vars)}")


def get_db_connection():
    """Create database connection"""
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            port=DB_PORT,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD,
            cursor_factory=RealDictCursor
        )
        return conn
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Database connection error: {str(e)}")


def get_s3_client():
    """Create S3 client"""
    try:
        s3 = boto3.client(
            's3',
            endpoint_url=S3_ENDPOINT,
            aws_access_key_id=S3_ACCESS_KEY,
            aws_secret_access_key=S3_SECRET_KEY,
            config=Config(signature_version='s3v4'),
            region_name='ru-central1'
        )
        return s3
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"S3 client error: {str(e)}")


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "service": "HSE Web Service",
        "version": "1.0.0",
        "status": "running",
        "timestamp": datetime.now().isoformat()
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    health_status = {
        "service": "healthy",
        "database": "unknown",
        "storage": "unknown",
        "timestamp": datetime.now().isoformat()
    }

    # Check database connection
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT 1")
            result = cur.fetchone()
            if result:
                health_status["database"] = "healthy"
        conn.close()
    except Exception as e:
        health_status["database"] = f"unhealthy: {str(e)}"

    # Check S3 connection
    try:
        s3 = get_s3_client()
        s3.head_bucket(Bucket=S3_BUCKET)
        health_status["storage"] = "healthy"
    except Exception as e:
        health_status["storage"] = f"unhealthy: {str(e)}"

    return health_status


@app.get("/db/test")
async def test_database():
    """Test database connection and query"""
    try:
        conn = get_db_connection()
        with conn.cursor() as cur:
            cur.execute("SELECT version()")
            version = cur.fetchone()

            cur.execute("SELECT NOW()")
            current_time = cur.fetchone()

        conn.close()

        return {
            "status": "success",
            "database_version": version['version'] if version else "unknown",
            "database_time": str(current_time['now']) if current_time else "unknown"
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/storage/test")
async def test_storage():
    """Test S3 storage connection"""
    try:
        s3 = get_s3_client()

        # List objects in bucket
        response = s3.list_objects_v2(Bucket=S3_BUCKET, MaxKeys=10)

        objects = []
        if 'Contents' in response:
            for obj in response['Contents']:
                objects.append({
                    "key": obj['Key'],
                    "size": obj['Size'],
                    "last_modified": obj['LastModified'].isoformat()
                })

        return {
            "status": "success",
            "bucket": S3_BUCKET,
            "objects_count": len(objects),
            "objects": objects
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/storage/upload-test")
async def upload_test_file():
    """Upload a test file to S3"""
    try:
        s3 = get_s3_client()

        test_content = f"Test file uploaded at {datetime.now().isoformat()}"
        filename = f"test_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt"

        s3.put_object(
            Bucket=S3_BUCKET,
            Key=filename,
            Body=test_content.encode('utf-8'),
            ContentType='text/plain'
        )

        return {
            "status": "success",
            "message": "Test file uploaded",
            "filename": filename,
            "bucket": S3_BUCKET
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
