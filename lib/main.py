from fastapi import FastAPI, HTTPException, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, JSONResponse
from pydantic import BaseModel
from sentence_transformers import SentenceTransformer
import chromadb
import uuid
import shutil
import os

# Initialize FastAPI
app = FastAPI()

# Enable CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load Sentence Transformer Model
embedding_model = SentenceTransformer("all-MiniLM-L6-v2")

# Initialize ChromaDB
chroma_client = chromadb.PersistentClient(path="./chroma_db")
collection = chroma_client.get_or_create_collection(name="my_memory")

# Directory to store images
IMAGE_DIR = "stored_images"
os.makedirs(IMAGE_DIR, exist_ok=True)

# Request models
class StoreTextRequest(BaseModel):
    text: str

class SearchQueryRequest(BaseModel):
    query: str

# Store text memory
@app.post("/store_text")
def store_text(request: StoreTextRequest):
    try:
        embedding = embedding_model.encode(request.text).tolist()
        collection.add(
            ids=[str(uuid.uuid4())],
            documents=[request.text],
            embeddings=[embedding],
            metadatas=[{"type": "text"}]
        )
        return {"message": "Text stored successfully!", "text": request.text}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error storing text: {str(e)}")

# Store image with description
@app.post("/store_image")
async def store_image(description: str = Form(...), image: UploadFile = File(...)):
    try:
        image_id = str(uuid.uuid4())
        image_filename = f"{image_id}_{image.filename}"
        image_path = os.path.join(IMAGE_DIR, image_filename)

        with open(image_path, "wb") as buffer:
            shutil.copyfileobj(image.file, buffer)

        embedding = embedding_model.encode(description).tolist()

        # Make sure the URL is correct
        base_url = "http://127.0.0.1:8000"  # Define it once
        image_url = f"{base_url}/images/{image_filename}"  # Correct URL formation

        collection.add(
            ids=[image_id],
            documents=[description],
            embeddings=[embedding],
            metadatas=[{"type": "image", "image_url": image_url}]
        )

        return {"message": "Image stored successfully!", "image_url": image_url}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error storing image: {str(e)}")

# Retrieve memories (both text & images)
@app.post("/recall_memory")
def recall_memory(request: SearchQueryRequest, relevance_threshold: float = 0.47):
    try:
        query_embedding = embedding_model.encode(request.query).tolist()
        results = collection.query(query_embeddings=[query_embedding], n_results=10)

        relevant_memories = []
        for i, doc in enumerate(results["documents"][0]):
            similarity = 1 / (1 + results["distances"][0][i])
            metadata = results["metadatas"][0][i]

            if similarity >= relevance_threshold:
                memory_data = {
                    "id": results["ids"][0][i],
                    "memory": doc,
                    "similarity_score": similarity,
                }
                if metadata["type"] == "image":
                    memory_data["image_url"] = metadata.get("image_url", "")

                relevant_memories.append(memory_data)

        return {"relevant_memories": relevant_memories}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error retrieving memory: {str(e)}")

# Serve stored images
@app.get("/images/{image_filename}")
async def get_image(image_filename: str):
    image_path = os.path.join(IMAGE_DIR, image_filename)

    if os.path.exists(image_path):
        return FileResponse(image_path)
    
    return JSONResponse(content={"error": "Image not found"}, status_code=404)

@app.get("/")
def root():
    return {"message": "ChromaDB Memory Search is Running!"}
