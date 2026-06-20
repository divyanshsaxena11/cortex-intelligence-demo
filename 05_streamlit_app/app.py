"""
Project Intelligence Agent - Streamlit Demo App
====================================================
IMPORTANT: This app requires CONTAINER RUNTIME in Streamlit-in-Snowflake.
When creating the app in Snowsight, select "Container" runtime (not Warehouse).

Cortex Agents APIs are NOT supported from warehouse-runtime SiS apps.
See: https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-agents
"""

import json
import streamlit as st
from snowflake.snowpark.context import get_active_session

# Configuration
AGENT_NAME = "PROJECT_INTELLIGENCE_AGENT"
DATABASE = "BCG_PROJECT_MGMT"
SCHEMA = "TOOLS"

# Page config
st.set_page_config(
    page_title="Project Intelligence",
    page_icon="🏢",
    layout="wide"
)

# Custom CSS
st.markdown("""
<style>
    .main-header {
        background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
        padding: 20px 30px;
        border-radius: 10px;
        margin-bottom: 20px;
        color: white;
    }
    .main-header h1 { color: white; margin: 0; font-size: 28px; }
    .main-header p { color: #a0a0a0; margin: 5px 0 0 0; font-size: 14px; }
    .tool-badge {
        display: inline-block;
        padding: 3px 10px;
        border-radius: 12px;
        font-size: 11px;
        font-weight: 600;
        margin: 2px;
    }
    .tool-analyst { background: #e3f2fd; color: #1565c0; }
    .tool-search { background: #f3e5f5; color: #7b1fa2; }
    .tool-email { background: #fce4ec; color: #c62828; }
    .tool-ppt { background: #e8f5e9; color: #2e7d32; }
    .tool-risk { background: #fff3e0; color: #e65100; }
    .tool-budget { background: #e0f7fa; color: #00695c; }
    .tool-slack { background: #f9fbe7; color: #558b2f; }
    .stChatMessage { border-radius: 12px; }
</style>
""", unsafe_allow_html=True)

# Header
st.markdown("""
<div class="main-header">
    <h1>🏢 Project Intelligence Agent</h1>
    <p>Powered by Snowflake Cortex Intelligence • Custom Tools Demo</p>
</div>
""", unsafe_allow_html=True)

# Get Snowflake session
session = get_active_session()


def call_agent(messages):
    """Call the Cortex Agent via _snowflake REST API (Container Runtime only)."""
    import _snowflake
    
    payload = json.dumps({
        "messages": messages,
        "stream": False
    })
    
    endpoint = f"/api/v2/databases/{DATABASE}/schemas/{SCHEMA}/agents/{AGENT_NAME}:run"
    
    resp = _snowflake.send_snow_api_request(
        "POST",     # method
        endpoint,   # path
        {},         # headers
        {},         # params
        payload,    # body
        {}          # all_headers
    )
    
    if hasattr(resp, 'text'):
        return json.loads(resp.text)
    elif isinstance(resp, str):
        return json.loads(resp)
    return resp


def extract_response_text(result):
    """Extract text from agent response."""
    text = ""
    
    if isinstance(result, dict):
        # Standard format: messages array with assistant role
        for msg in result.get("messages", []):
            if msg.get("role") == "assistant":
                for block in msg.get("content", []):
                    if isinstance(block, dict) and block.get("type") == "text":
                        text += block.get("text", "")
        
        # Alternative: choices format
        if not text:
            for choice in result.get("choices", []):
                content = choice.get("message", {}).get("content", "")
                if isinstance(content, list):
                    for b in content:
                        if isinstance(b, dict) and b.get("type") == "text":
                            text += b.get("text", "")
                elif isinstance(content, str):
                    text += content
        
        if not text:
            text = json.dumps(result, indent=2)
    
    return text or "Received empty response."


# Sidebar
with st.sidebar:
    st.markdown("### 🛠️ Available Tools")
    st.markdown("""
    <span class="tool-badge tool-analyst">📊 Cortex Analyst</span>
    <span class="tool-badge tool-search">🔍 Cortex Search</span>
    <span class="tool-badge tool-email">📧 Email Alert</span>
    <span class="tool-badge tool-ppt">📑 PPT Reports</span>
    <span class="tool-badge tool-risk">⚠️ Risk Scoring</span>
    <span class="tool-badge tool-budget">💰 Budget Forecast</span>
    <span class="tool-badge tool-slack">💬 Slack Notify</span>
    """, unsafe_allow_html=True)
    
    st.markdown("---")
    st.markdown("### 💡 Try These Prompts")
    
    sample_prompts = [
        "What are our total revenues by practice area this quarter?",
        "Which projects are at risk and why?",
        "Calculate the risk score for PRJ017",
        "Will the Energy Transition project stay within budget?",
        "Generate a portfolio review presentation",
        "Alert the partner about the Mining Digital Twin delays",
        "Find meeting notes about the payments platform",
        "Post a Slack update about Supply Chain milestone",
        "Compare partner profitability rankings",
        "Create an executive report for Acme Global",
    ]
    
    for prompt in sample_prompts:
        if st.button(prompt, key=f"btn_{hash(prompt)}", use_container_width=True):
            st.session_state.pending_prompt = prompt
    
    st.markdown("---")
    st.markdown("### 📈 Portfolio Snapshot")
    
    try:
        stats = session.sql("""
            SELECT 
                COUNT(*) as total_projects,
                SUM(CASE WHEN STATUS = 'Active' THEN 1 ELSE 0 END) as active,
                SUM(CASE WHEN STATUS = 'At Risk' THEN 1 ELSE 0 END) as at_risk,
                SUM(BUDGET_AMOUNT) as total_budget
            FROM BCG_PROJECT_MGMT.ANALYTICS.DIM_PROJECTS
        """).to_pandas().iloc[0]
        
        col1, col2 = st.columns(2)
        col1.metric("Active Projects", int(stats['ACTIVE']))
        col2.metric("At Risk", int(stats['AT_RISK']), delta=None)
        st.metric("Total Portfolio Value", f"${stats['TOTAL_BUDGET']:,.0f}")
    except Exception:
        st.info("Connect to Snowflake to see portfolio stats")

# Initialize chat history
if "messages" not in st.session_state:
    st.session_state.messages = []

# Display chat history
for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

# Handle pending prompt from sidebar button
if "pending_prompt" in st.session_state:
    prompt = st.session_state.pending_prompt
    del st.session_state.pending_prompt
    st.session_state.messages.append({"role": "user", "content": prompt})
    st.rerun()

# Chat input
if prompt := st.chat_input("Ask about your project portfolio..."):
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user"):
        st.markdown(prompt)
    
    with st.chat_message("assistant"):
        with st.spinner("Thinking..."):
            try:
                # Build messages for the agent
                agent_messages = []
                for msg in st.session_state.messages[-10:]:
                    agent_messages.append({
                        "role": msg["role"],
                        "content": [{"type": "text", "text": msg["content"]}]
                    })
                
                # Call agent
                result = call_agent(agent_messages)
                response_text = extract_response_text(result)
                
                st.markdown(response_text)
                st.session_state.messages.append({"role": "assistant", "content": response_text})
                
            except ImportError:
                error_msg = (
                    "**Error: This app requires Container Runtime.**\n\n"
                    "The `_snowflake` module is only available in Container Runtime. "
                    "Please recreate this Streamlit app with Container Runtime selected.\n\n"
                    "Alternatively, test the agent directly in:\n"
                    "**Snowsight → AI & ML → Agents → PROJECT_INTELLIGENCE_AGENT → Playground**"
                )
                st.error(error_msg)
                st.session_state.messages.append({"role": "assistant", "content": error_msg})
            except Exception as e:
                error_msg = f"Error calling agent: {str(e)}"
                st.error(error_msg)
                st.session_state.messages.append({"role": "assistant", "content": error_msg})

# Footer
st.markdown("---")
st.markdown(
    "<p style='text-align:center; color:#888; font-size:12px;'>"
    "Built with Snowflake Cortex Intelligence | Custom Tools Demo"
    "</p>",
    unsafe_allow_html=True
)
