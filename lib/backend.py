from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from pydantic import BaseModel
import chromadb
from transformers import CLIPProcessor, CLIPModel, BlipProcessor, BlipForConditionalGeneration
import torch
from PIL import Image
import uuid
import numpy as np
import os

# Initialize FastAPI app
app = FastAPI()

# Initialize ChromaDB client (Persistent storage)
client = chromadb.PersistentClient(path="./chroma_db")
collection = client.get_or_create_collection(name="memory_collection")

# Check if ChromaDB initialized
print("ChromaDB Collections:", client.list_collections())

# Load AI models (CPU/GPU)
device = "cuda" if torch.cuda.is_available() else "cpu"

clip_model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32").to(device)
clip_processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

blip_processor = BlipProcessor.from_pretrained("Salesforce/blip-image-captioning-base")
blip_model = BlipForConditionalGeneration.from_pretrained("Salesforce/blip-image-captioning-base").to(device)

# Text storage model
class TextMemory(BaseModel):
    text: str


@app.post("/store_text")
def store_text_memory(memory: TextMemory):
    """Stores a text memory with embeddings in ChromaDB."""
    try:
        inputs = clip_processor(text=[memory.text], images=None, return_tensors="pt", padding=True).to(device)
        text_embedding = clip_model.get_text_features(**inputs).detach().cpu().numpy().flatten().tolist()
        
        unique_id = str(uuid.uuid4())
        collection.add(
            ids=[unique_id],
            documents=[memory.text],
            metadatas=[{"type": "text", "content": memory.text}],
            embeddings=[text_embedding]
        )
        
        return {"message": "Text memory stored", "id": unique_id}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/store_image")
async def store_image_memory(file: UploadFile = File(...), description: str = Form("")):
    """Stores an image memory with an optional description."""
    try:
        image_path = f"uploads/{file.filename}"
        os.makedirs("uploads", exist_ok=True)

        with open(image_path, "wb") as buffer:
            buffer.write(file.file.read())

        image = Image.open(image_path).convert("RGB")

        # Generate description if not provided
        if not description:
            inputs = blip_processor(images=image, return_tensors="pt").to(device)
            out = blip_model.generate(**inputs, max_length=150, num_beams=5, do_sample=True)
            description = blip_processor.decode(out[0], skip_special_tokens=True)

        inputs = clip_processor(text=[description], images=image, return_tensors="pt", padding=True).to(device)
        outputs = clip_model(**inputs)
        image_embedding = outputs.image_embeds.detach().cpu().numpy().flatten().tolist()

        unique_id = str(uuid.uuid4())
        collection.add(
            ids=[unique_id],
            documents=[description],
            metadatas=[{"type": "image", "description": description, "image_path": image_path}],
            embeddings=[image_embedding]
        )

        return {"message": "Image memory stored", "id": unique_id, "description": description}

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/search_memory")
def search_memory(query: str):
    """Searches stored memories based on a query."""
    try:
        inputs = clip_processor(text=[query], images=None, return_tensors="pt", padding=True).to(device)
        query_embedding = clip_model.get_text_features(**inputs).detach().cpu().numpy().flatten().tolist()

        results = collection.query(query_embeddings=[query_embedding], n_results=5)

        return {"results": results}
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if _name_ == "_main_":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)