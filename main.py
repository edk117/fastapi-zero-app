from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
from datetime import datetime

app = FastAPI(
    title="Шаблонное приложение FastAPI",
    description="Приложение FastAPI с поддержкой Docker для развертывания",
    version="1.0.1",
    contact={
        "name": "Поддержка API",
        "email": "support@example.com",
    },
    license_info={
        "name": "MIT Лицензия",
    },
)

# Модели запросов/ответов
class Item(BaseModel):
    name: str
    description: Optional[str] = None
    price: float
    tax: Optional[float] = None

class ItemResponse(BaseModel):
    id: int
    name: str
    description: Optional[str] = None
    price: float
    tax: Optional[float] = None
    created_at: str

# Временное хранилище для демонстрационных целей
items_db = {}
next_id = 1

@app.get("/")
def read_root():
    """Корневой эндпоинт"""
    return {
        "message": "Добро пожаловать в шаблонное приложение FastAPI",
        "status": "работает",
    }

@app.get("/health")
def health_check():
    """Проверка работоспособности"""
    return {
        "status": "здоров",
        "service": "fastapi-шаблон",
    }

@app.get("/getCurrentDate")
def get_current_date():
    """Вернуть текущую дату и время сервера"""
    return {
        "current_date": datetime.utcnow().isoformat(),
        "timezone": "UTC",
    }

@app.get("/items", response_model=list[ItemResponse])
def read_items():
    """Получить все элементы"""
    return list(items_db.values())

@app.get("/items/{item_id}", response_model=ItemResponse)
def read_item(item_id: int):
    """Получить элемент по ID"""
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Элемент не найден")
    return items_db[item_id]

@app.post("/items", response_model=ItemResponse, status_code=201)
def create_item(item: Item):
    """Создать новый элемент"""
    global next_id
    item_id = next_id
    next_id += 1
    
    items_db[item_id] = ItemResponse(
        id=item_id,
        name=item.name,
        description=item.description,
        price=item.price,
        tax=item.tax,
        created_at=datetime.utcnow().isoformat(),
    )
    return items_db[item_id]

@app.put("/items/{item_id}", response_model=ItemResponse)
def update_item(item_id: int, item: Item):
    """Обновить элемент"""
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Элемент не найден")
    
    items_db[item_id] = ItemResponse(
        id=item_id,
        name=item.name,
        description=item.description,
        price=item.price,
        tax=item.tax,
        created_at=items_db[item_id].created_at,
    )
    return items_db[item_id]

@app.delete("/items/{item_id}")
def delete_item(item_id: int):
    """Удалить элемент"""
    if item_id not in items_db:
        raise HTTPException(status_code=404, detail="Элемент не найден")
    del items_db[item_id]
    return {"message": "Элемент успешно удален"}

# Обработка ошибок
from fastapi import HTTPException

@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    return {
        "error": exc.detail,
        "status_code": exc.status_code,
    }
