"""
F1 Agent API Service
FastAPI wrapper around the F1 multi-agent system.
Replaces the Gradio UI with a REST API for Spring Boot integration.
"""
import os
import glob
import base64
import asyncio
from contextlib import asynccontextmanager
from concurrent.futures import ThreadPoolExecutor

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from dotenv import load_dotenv

load_dotenv()

# ── LangChain / smolagents imports ──
from langchain_community.document_loaders import PyPDFLoader
from langchain.text_splitter import RecursiveCharacterTextSplitter
from langchain_huggingface import HuggingFaceEmbeddings
from smolagents import CodeAgent, GoogleSearchTool, VisitWebpageTool, LiteLLMModel

from data_agent_tools import (
    get_telemetry_fastest_lap,
    get_fastest_lap,
    get_session_results,
    get_all_laps,
)
from tools import (
    plot_fastest_lap_telemetry,
    plot_race_pace,
    RetrieverTool,
    analize_graph,
    plot_race_strategy,
)
from langchain_community.vectorstores import FAISS
from langchain_community.vectorstores.utils import DistanceStrategy

# ── Global agent instance ──
f1_agent: CodeAgent = None
executor = ThreadPoolExecutor(max_workers=3)

# ── Pydantic models ──
class ChatRequest(BaseModel):
    question: str

class ChatResponse(BaseModel):
    reply: str
    image_base64: str | None = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Initialize F1 Agent on startup, cleanup on shutdown."""
    global f1_agent
    print("🚀 Initializing F1 Agent...")

    # Run blocking init in thread pool
    loop = asyncio.get_event_loop()
    f1_agent = await loop.run_in_executor(executor, init_agent)

    print("✅ F1 Agent ready!")
    yield
    print("🛑 Shutting down F1 Agent...")
    executor.shutdown(wait=False)


app = FastAPI(title="F1 Agent API", version="1.0.0", lifespan=lifespan)


def init_agent() -> CodeAgent:
    """Create and configure the F1 multi-agent system (same as main.py)."""
    # ── Model ──
    model = LiteLLMModel(
        model_id="openrouter/openai/gpt-4o-mini",
        api_base="https://openrouter.ai/api/v1",
        api_key=os.environ["OPENROUTER_API_KEY"],
        max_new_tokens=2000,
    )

    # ── Vector DB + Retriever Tools ──
    pdf_master_directory = "pdfs"
    pdf_directories = [
        "Spanish", "Monaco", "Emilia%20Romagna", "Miami",
        "Saudi%20Arabian", "Bahrain", "Japanese", "Chinese",
        "Australian", "sporting_regulations",
    ]

    text_splitter = RecursiveCharacterTextSplitter(
        chunk_size=1000,
        chunk_overlap=200,
        add_start_index=True,
        strip_whitespace=True,
        separators=["\n\n", "\n", ".", " ", ""],
    )

    embedding_model = HuggingFaceEmbeddings(
        model_name="thenlper/gte-base",
        encode_kwargs={"normalize_embeddings": True},
    )

    retriever_tools = []
    for pdf_directory in pdf_directories:
        dir_path = os.path.join(pdf_master_directory, pdf_directory)
        if not os.path.isdir(dir_path):
            print(f"⚠️  Skipping missing directory: {dir_path}")
            continue

        pdf_files = [
            os.path.join(dir_path, f)
            for f in os.listdir(dir_path)
            if f.endswith(".pdf")
        ]
        source_docs = []
        for file_path in pdf_files:
            try:
                loader = PyPDFLoader(file_path)
                source_docs.extend(loader.load())
            except Exception as e:
                print(f"⚠️  Failed to load {file_path}: {e}")

        docs_processed = text_splitter.split_documents(source_docs)
        vectordb = FAISS.from_documents(
            documents=docs_processed,
            embedding=embedding_model,
            distance_strategy=DistanceStrategy.COSINE,
        )
        retriever_tool = RetrieverTool(vectordb)
        if pdf_directory == "sporting_regulations":
            retriever_tool.set_description_for_regulations()
        else:
            retriever_tool.set_description_for_race(pdf_directory)
        retriever_tools.append(retriever_tool)

    # ── Sub-agents ──
    data_agent = CodeAgent(
        tools=[get_fastest_lap, get_telemetry_fastest_lap, get_session_results, get_all_laps],
        model=model,
        name="data_agent",
        description="Gets F1 lap data and session results from an F1 API updated until 2025 (included)",
        additional_authorized_imports=["pandas", "numpy"],
        max_steps=7,
        verbosity_level=1,
    )
    data_agent.prompt_templates["system_prompt"] = (
        data_agent.prompt_templates["system_prompt"]
        + (
            "\nIf you are given a task that includes ALL the drivers, "
            "first use the get_session_results tool to extract their abbreviations.\n"
            "To retrieve the fastest lap of a session, use the get_fastest_lap tool.\n"
            "To retrieve all the laps of a session, use the get_all_laps tool.\n"
            "If a task involves getting lap data for multiple drivers, save their "
            "data in separate parquet files\n"
            "Only use the get_telemetry_fastest_lap_telemetry tool if the word telemetry"
            "is included in the task.\n"
            "You can open the parquet files to check if they have the information needed,"
            "however, ALWAYS return only as your final answer the names of the parquet files, "
            "DO NOT include their contents\n"
            "DO NOT simulate any data"
        )
    )

    retriever_agent = CodeAgent(
        tools=retriever_tools,
        model=model,
        name="retriever_agent",
        description="Retrieves information about penalties, technical changes, and sporting regulations from the 2025 season",
        max_steps=7,
        verbosity_level=1,
    )
    retriever_agent.prompt_templates["system_prompt"] = (
        retriever_agent.prompt_templates["system_prompt"]
        + (
            "\nOnly use your available tools to retrieve information\n"
            "If your task is penalty related, consider checking the sporting"
            "regulations for additional information of the article breached"
        )
    )

    web_search_agent = CodeAgent(
        tools=[GoogleSearchTool(provider="serper"), VisitWebpageTool()],
        model=model,
        name="web_search_agent",
        description="Performs web search to retrieve F1 related data such as driver standings or circuit information",
        max_steps=5,
    )

    # ── Main Agent ──
    agent = CodeAgent(
        model=model,
        tools=[plot_fastest_lap_telemetry, plot_race_pace, analize_graph, plot_race_strategy],
        managed_agents=[data_agent, retriever_agent, web_search_agent],
        additional_authorized_imports=["pandas", "numpy", "matplotlib.pyplot"],
        verbosity_level=2,
        max_steps=10,
    )

    agent.prompt_templates["system_prompt"] = (
        agent.prompt_templates["system_prompt"]
        + (
            "\n DO NOT answer questions unrelated to Formula 1. \n"
            "You can answer questions related to circuit information \n"
            "You can answer questions related to drivers' personal information \n"
            "You can answer questions related to F1 data, and perform detailed analysis\n"
            "You can answer any question that is F1-related \n "
            "If you are given a task not related to Formula 1, use the final_answer "
            "tool to answer kindly that you cannot do it. \n"
            "If you are given a greeting, use the final_answer tool to answer kindly. \n"
            "If you need additional information from the user to accurately perform"
            "the tasks (driver name, year or name of the grand prix), use the"
            "final_answer tool to ask about that information. \n"
            "If you try to access a parquet file, ALWAYS check the columns first using the"
            "columns attribute to understand its structure \n"
            "If you need to generate a plot, save it with plt.savefig() in the same "
            "directory you are being executed, DO NOT save it in subdirectories"
        )
    )

    return agent


def _cleanup_temp_files():
    """Remove temporary files generated by the agent."""
    for pattern in ["*.parquet", "output.png", "*.jpg"]:
        for f in glob.glob(pattern):
            try:
                os.remove(f)
            except OSError:
                pass


@app.post("/api/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """Handle a chat request. Runs the F1 agent and returns text + optional chart."""
    global f1_agent
    if f1_agent is None:
        raise HTTPException(status_code=503, detail="Agent not initialized yet")

    # Record existing .png files before the agent runs
    png_before = set(glob.glob("*.png"))

    try:
        # Run the agent in a thread pool (blocking call)
        loop = asyncio.get_event_loop()
        result = await loop.run_in_executor(executor, f1_agent.run, request.question)

        # The agent returns a FinalAnswerStep; extract the text
        if hasattr(result, 'output'):
            reply = str(result.output)
        elif isinstance(result, str):
            reply = result
        else:
            reply = str(result)

        # Check for newly generated images
        png_after = set(glob.glob("*.png"))
        new_images = png_after - png_before

        image_base64 = None
        if new_images:
            # Take the first new image (most likely "output.png")
            image_path = sorted(new_images)[0]
            with open(image_path, "rb") as f:
                image_base64 = base64.b64encode(f.read()).decode("utf-8")

        return ChatResponse(reply=reply, image_base64=image_base64)

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Agent error: {str(e)}")

    finally:
        _cleanup_temp_files()


@app.get("/api/health")
async def health():
    """Health check endpoint."""
    global f1_agent
    return {
        "status": "ready" if f1_agent else "initializing",
        "agent": "F1 Multi-Agent System",
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
