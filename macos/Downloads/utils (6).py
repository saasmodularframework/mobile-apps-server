
# --- graphviz ---
# ~/mysite/ads/utils.py
from graphviz import Digraph

def generate_certificate_graph():
    """
    Generates the Certificate of Origin structure graph.
    Returns a raw SVG XML string.
    """
    # 1. Initialize directed graph
    dot = Digraph("Q", comment="Certificate Structure")
    dot.attr('node', shape='record')

    # 2. Add nodes with individual explicit IDs and labels
    dot.node("nd_1", label="Module 1")
    dot.node("nd_2_a", label="Above Right Module 2")
    dot.node("nd_2_l", label="Left of Module 2")
    dot.node("nd_2", label="Module 2")
    dot.node("nd_2_r", label="Right of Module 2")
    dot.node("nd_2", label="Module 2")
    dot.node("nd_2_a", label="Above Right Module 2")
    dot.node("nd_2_l", label="Left of Module 2")
    dot.node("nd_2", label="Module 2")
    dot.node("nd_2_r", label="Right of Module 2")
    dot.node("nd_3", label="Module 3")
    dot.node("nd_4", label="Module 4")
    dot.node("nd_5", label="Module 5")
    dot.node("nd_6", label="Module 6")
    dot.node("nd_7_a", label="Above Right Module 7")
    dot.node("nd_7_l", label="Left of Module 7")
    dot.node("nd_7", label="Module 7")
    dot.node("nd_7_r", label="Right of Module 7")
    dot.node("nd_7", label="Module 7")
    dot.node("nd_7_a", label="Above Right Module 7")
    dot.node("nd_7_l", label="Left of Module 7")
    dot.node("nd_7", label="Module 7")
    dot.node("nd_7_r", label="Right of Module 7")

    # 3. Establish structural edges using node IDs
    dot.edge("nd_2_a", "nd_2_r")
    dot.edge("nd_7_a", "nd_7_r")
    dot.edge("nd_1", "nd_2")
    dot.edge("nd_2", "nd_3")
    dot.edge("nd_3", "nd_4")
    dot.edge("nd_4", "nd_5")
    dot.edge("nd_5", "nd_6")
    dot.edge("nd_6", "nd_7")

    # 4. Create your Subgraph cluster
    with dot.subgraph(name="cluster_R") as sub_g:
        sub_g.attr(rank='same')
        sub_g.edge("nd_2_l", "nd_2", color="grey", arrowhead="none")
        sub_g.edge("nd_2", "nd_2_r", color="grey", arrowhead="none")
        sub_g.edge("nd_7_l", "nd_7", color="grey", arrowhead="none")
        sub_g.edge("nd_7", "nd_7_r", color="grey", arrowhead="none")

    # 5. Compile and pipe straight to an SVG string format
    return dot.pipe(format='svg').decode('utf-8')

def generate_blazor_components_graph():
    """
    Generates the .NET Blazor Components dependency graph using safe HTML label matrices.
    Returns a raw SVG XML string.
    """
    # 1. Initialize directed graph with your specification 'R'
    dot = Digraph("R", comment="Blazor Components Layout")

    # DO NOT use shape='record' globally. We use HTML labels instead.
    dot.attr('node', shape='none', margin='0')

    # 2. Declare explicit HTML-based Node tables (Looks exactly like records, but doesn't crash)
    def make_html_label(text):
        return f'''<<TABLE BORDER="1" CELLBORDER="0" CELLSPACING="0" CELLPADDING="8">
                    <TR><TD>{text}</TD></TR>
                  </TABLE>>'''

    dot.node("rA", label=make_html_label("RenderTreeBuilder (rA)"))
    dot.node("sA", label=make_html_label("StateHasChanged (sA)"))
    dot.node("tA", label=make_html_label("TemplateParameters (tA)"))

    dot.node("uB", label=make_html_label("UIComponentBase (uB)"))
    dot.node("vB", label=make_html_label("VirtualDOM_Node (vB)"))
    dot.node("wB", label=make_html_label("WebAssemblyRender (wB)"))

    dot.node("u", label=make_html_label("UserInterface (u)"))
    dot.node("t", label=make_html_label("TaskScheduler (t)"))

    # 3. Apply your explicitly defined rank groupings safely
    with dot.subgraph() as s1:
        s1.attr(rank='same')
        s1.node("rA")
        s1.node("sA")
        s1.node("tA")

    with dot.subgraph() as s2:
        s2.attr(rank='same')
        s2.node("uB")
        s2.node("vB")
        s2.node("wB")

    # 4. Establish structural edges/relationships from your schema
    dot.edge("rA", "sA")
    dot.edge("sA", "vB")
    dot.edge("t", "rA")
    dot.edge("uB", "vB")
    dot.edge("wB", "u")
    dot.edge("wB", "tA")

    # 5. Compile and pipe straight to an SVG string format
    return dot.pipe(format='svg').decode('utf-8')


# def generate_java_rmi_graph():
#     """
#     Generates the Java RMI Node Type Comparison graph.
#     Returns a raw SVG XML string.
#     """
#     # 1. Initialize directed graph matching your specification 'D'
#     dot = Digraph("D", comment="Java RMI Layout")

#     # Set the global font property requested in your schema
#     dot.attr('node', fontname="Arial")

#     # 2. Add node_A using native record shape layout rules
#     dot.node(
#         "node_A",
#         shape="record",
#         label="shape=record|{above|middle|below}|right"
#     )

#     # 3. Add node_B using plaintext layout rules
#     # Note: Braces and bars don't split records in plaintext mode, they render as raw text
#     dot.node(
#         "node_B",
#         shape="plaintext",
#         label="shape=plaintext|{curly|braces and|bars without}|effect"
#     )

#     # 4. Compile and pipe straight to an SVG string format
#     return dot.pipe(format='svg').decode('utf-8')


def generate_java_rmi_architecture_graph():
    """
    Generates a unified blueprint mapping out the full Java RMI Architectural Ecosystem.
    Uses safe HTML tables to handle same-rank layout edges smoothly.
    """
    # 1. Initialize directed graph layout
    dot = Digraph("JavaRMI_Arch", comment="Java RMI Unified Architecture Blueprint")

    # Switch globally to 'none' shape so our HTML tables define the borders safely
    dot.attr('node', fontname="Arial", fontsize="5", shape="none", margin="0")
    dot.attr(rankdir="TB", splines="true")

    # 2. Define a clean helper to generate record-like boxes using HTML syntax
    def make_component_box(title, port1_id, port1_txt, port2_id, port2_txt):
        return f'''<<TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="6" STYLE="ROUNDED">
                    <TR><TD COLSPAN="2" BGCOLOR="#1e293b"><FONT COLOR="white"><B>{title}</B></FONT></TD></TR>
                    <TR>
                        <TD PORT="{port1_id}" BGCOLOR="#f8fafc">{port1_txt}</TD>
                        <TD PORT="{port2_id}" BGCOLOR="#f8fafc">{port2_txt}</TD>
                    </TR>
                  </TABLE>>'''

    # 3. Create Subcomponents with clear HTML ports
    dot.node("client_app", label=make_component_box(
        "Client Application Layer", "lookup", "Object Lookup", "invoke", "Method Invocation"
    ))

    dot.node("client_stub", label=make_component_box(
        "Client Proxy Stub", "marshal", "Modified Params", "receive", "Constant Returns"
    ))

    dot.node("server_impl", label=make_component_box(
        "Server Remote Object Implementation", "execute", "Execute Logic", "state", "Maintain State"
    ))

    dot.node("server_skel", label=make_component_box(
        "Server Skeleton Dispatcher", "unmarshal", "Constant Params", "marshal_ret", "Modified Params Returns"
    ))

    dot.node("rmi_registry", label=make_component_box(
        "RMI Naming Registry Server", "bind", "bind() / rebind()", "lookup_op", "lookup()"
    ))

    # Single cell configurations for infrastructure layers
    dot.node("remote_ref", label='''<<TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="8">
                                    <TR><TD PORT="client_rrl" BGCOLOR="#f1f5f9">Client-Side RRL</TD>
                                        <TD PORT="server_rrl" BGCOLOR="#f1f5f9">Server-Side RRL</TD></TR>
                                   </TABLE>>''')

    dot.node("transport_layer", label='''<<TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="8">
                                        <TR><TD PORT="connection" BGCOLOR="#e2e8f0"><B>Transport Layer</B><BR/>(JRMP / TCP/IP Streams)</TD></TR>
                                       </TABLE>>''')

    # 4. Joint Architectural Execution Pathways

    # The Registration & Discovery Registry Phase (Fixed Horizontal Edges)
    dot.edge("server_impl:execute", "rmi_registry:bind", label="1. Register Object", color="darkgreen", fontsize="5", fontcolor="darkgreen")
    dot.edge("client_app:lookup", "rmi_registry:lookup_op", label=" ", color="blue", fontsize="5", fontcolor="blue")
    dot.edge("rmi_registry:lookup_op", "client_app:lookup", label="2-3. Query&Return Stub Reference", color="blue", fontsize="5", fontcolor="blue", style="dashed")

    # The Client-to-Server Execution Pipeline Loop
    dot.edge("client_app:invoke", "client_stub:marshal", label="4. Call Method", fontsize="5")
    dot.edge("client_stub:marshal", "remote_ref:client_rrl", label="5. Pass Stream", fontsize="5")
    dot.edge("remote_ref:client_rrl", "transport_layer:connection", label="6. Open Socket", fontsize="5")

    # Network Boundary Interface Transit Crossing
    dot.edge("transport_layer:connection", "remote_ref:server_rrl", label="7. TCP Transit", color="red", fontcolor="red", fontsize="5")

    dot.edge("remote_ref:server_rrl", "server_skel:unmarshal", label="8. Route to Skeleton", fontsize="5")
    dot.edge("server_skel:unmarshal", "server_impl:execute", label="9. Invoke Target Implementation", fontsize="5")

    # The Server Response Loop
    dot.edge("server_impl:execute", "server_skel:marshal_ret", label="10. Process Return", fontsize="5", style="dashed")
    dot.edge("server_skel:marshal_ret", "remote_ref:server_rrl", label="11. Serialize Data", fontsize="5", style="dashed")
    dot.edge("remote_ref:server_rrl", "transport_layer:connection", label="12. Stream Response", fontsize="5", style="dashed")
    dot.edge("transport_layer:connection", "remote_ref:client_rrl", label="13. Network Return", color="red", fontsize="5", style="dashed")
    dot.edge("remote_ref:client_rrl", "client_stub:receive", label="14. Forward to Proxy", fontsize="5", style="dashed")
    dot.edge("client_stub:receive", "client_app:invoke", label="15. Unpack to App", fontsize="5", style="dashed")

    # 5. Group systems cleanly along identical horizontal row matrices
    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("client_app")
        s.node("server_impl")
        s.node("rmi_registry")

    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("client_stub")
        s.node("server_skel")

    # 6. Compile and pipe straight to an SVG string format
    return dot.pipe(format='svg').decode('utf-8')


# to fix: only fontsize="5" enlarge
def generate_db_socket_architecture_graph():
    """
    Generates a unified blueprint mapping out TypeScript-to-Python SDK TCP Socket
    pipelines alongside Psycopg PostgreSQL DB API 2.0 execution lifecycles.
    Optimized to be twice as tall (height) and half as wide (width).
    """
    dot = Digraph("D", comment="TCP Socket and Database Architecture Pipeline")

    # 1. Establish core rendering options.
    # TB (Top-to-Bottom) cuts the horizontal width in half and doubles the vertical layout path.
    dot.attr('node', fontname="Arial", shape="none", margin="0")
    dot.attr(rankdir="TB", splines="true")

    # Helper function modified to stack cells vertically (<TR> layout layers) instead of horizontally CELLPADDING="8"
    def make_vertical_node(title, port1, txt1, port2, txt2, bg_header="#1e3a8a"):
        return f'''<<TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="0" STYLE="ROUNDED">
                    <TR><TD ALIGN="CENTER" BGCOLOR="{bg_header}"><FONT COLOR="white"><B>{title}</B></FONT></TD></TR>
                    <TR><TD ALIGN="CENTER" PORT="{port1}" BGCOLOR="#f8fafc">{port1.upper()}: {txt1}</TD></TR>
                    <TR><TD ALIGN="CENTER" PORT="{port2}" BGCOLOR="#f8fafc">{port2.upper()}: {txt2}</TD></TR>
                  </TABLE>>'''

    # 2. Add structural node blocks stacked vertically
    dot.node("ts_client", label=make_vertical_node(
        "TypeScript Frontend Client",
        "app", "App Component Container",
        "sock", "Net.Socket (Client Engine)",
        "#4f46e5"
    ),
    fontsize="8",
    fixedsize="true",
    height="1.0"
)

    dot.node("py_sdk", label=make_vertical_node(
        "Python SDK Service Core",
        "listener", "asyncio TCP Server Listener",
        "engine", "Business Logic Middleware Layer",
        "#0284c7"
    ),
    fontsize="8",
    fixedsize="true",
    height="1.0"
)

    dot.node("psycopg_adapter", label=make_vertical_node(
        "Psycopg Adapter (DB API 2.0)",
        "conn", "psycopg.connect() Registry",
        "cursor", "cursor.execute() Pipeline",
        "#0d9488"
    ),
    fontsize="8",
    fixedsize="true",
    height="1.0"
)

    dot.node("postgres_db", label=make_vertical_node(
        "PostgreSQL Database Server",
        "daemon", "Postmaster Network Port (5432)",
        "storage", "WAL / Transaction Tables",
        "#15803d"
    ),
    fontsize="8",
    fixedsize="true",
    height="1.0"
)

    # 3. Apply your custom style mechanics into the vertical transactional layers

    # Mechanics Block A -> B (Dashed, Grey Inter-Process Pipe)
    dot.edge("ts_client:sock", "py_sdk:listener",
             label="TCP Stream Socket Tunnel", fontsize="5",
             style="dashed", color="grey", fontcolor="grey")

    # Mechanics Block A -> C (Multi-Colored Parallel Channel Boundary)
    dot.edge("py_sdk:engine", "psycopg_adapter:conn",
             label="DB API 2.0 Direct Hook", fontsize="5",
             color="black:invis:black")

    # Mechanics Block A -> D (Thick, Bold Structural Backbone Connection)
    dot.edge("psycopg_adapter:cursor", "postgres_db:daemon",
             label="Native PG Wire Protocol", fontsize="5",
             penwidth="5", arrowhead="none", color="#0f172a")

    # Reverse feedback loops following the vertical sequence upward
    dot.edge("postgres_db:storage", "psycopg_adapter:cursor", label="Fetch Tuple Data", fontsize="5", style="dotted", color="#15803d")
    dot.edge("psycopg_adapter:conn", "py_sdk:engine", label="Return Dictionary Payload", fontsize="5", style="dotted", color="#0284c7")
    dot.edge("py_sdk:listener", "ts_client:sock", label="Async Emit JSON Buffer", fontsize="5", style="dotted", color="#4f46e5")

    return dot.pipe(format='svg').decode('utf-8')



def generate_websocket_rpc_architecture_graph():
    """
    Generates a high-density, two-tier WebSocket Streaming RPC Architecture blueprint.
    Compressed horizontally by 1/5th (20% less width) using tight node separation rules.
    Uses the exact user-specified template format (shape=plaintext, cellborder=0).
    """
    dot = Digraph("H", comment="WebSocket Streaming RPC Compact Pipeline")

    # 1. Set global layout properties
    dot.attr('node', shape="plaintext", fontsize="8", fontname="Arial")
    dot.attr(rankdir="LR", splines="true")

    # Structural compression tweaks:
    # nodesep pushes the components 20% closer together horizontally.
    dot.attr(nodesep="0.30")
    dot.attr(ranksep="0.45")

    # --- TOP ROW: CLIENT ARCHITECTURE CONDUITS ---
    dot.node("rpc_client", label='''<
     <table border='1' cellborder='0' style='rounded'>
       <tr><td bgcolor="#334155"><font color="white"><b>Client RPC Subsystem</b></font></td></tr>
       <tr><td port="app" align="left">App Consumer UI Loop</td></tr>
       <tr><td port="stub" align="left">Streaming Stub Proxy</td></tr>
       <tr><td port="frame" align="left">Binary Framer Engine</td></tr>
     </table>
    >''')

    dot.node("ws_client_transport", label='''<
     <table border='1' cellborder='0' style='rounded'>
       <tr><td bgcolor="#475569"><font color="white"><b>WebSocket Transport (Client)</b></font></td></tr>
       <tr><td port="ws_api" align="left">W3C WebSocket API Layer</td></tr>
       <tr><td port="buffer" align="left">Writable Stream Buffer</td></tr>
     </table>
    >''')

    # --- BOTTOM ROW: SERVER ARCHITECTURE CONDUITS ---
    dot.node("ws_server_transport", label='''<
     <table border='1' cellborder='0' style='rounded'>
       <tr><td bgcolor="#475569"><font color="white"><b>WebSocket Transport (Server)</b></font></td></tr>
       <tr><td port="ws_proto" align="left">Node.js 'ws' / Event Engine</td></tr>
       <tr><td port="stream" align="left">Duplex Stream Transformer</td></tr>
     </table>
    >''')

    dot.node("rpc_server", label='''<
     <table border='1' cellborder='0' style='rounded'>
       <tr><td bgcolor="#334155"><font color="white"><b>Server RPC Routing Core</b></font></td></tr>
       <tr><td port="demux" align="left">Inbound Multiplexer Decoder</td></tr>
       <tr><td port="router" align="left">Service Method Router Map</td></tr>
       <tr><td port="handler" align="left">Asynchronous Handlers</td></tr>
     </table>
    >''')

    # --- ARCHITECTURAL EXECUTION PATHWAYS ---

    # Tier 1: Internal Client Processing Flow
    dot.edge("rpc_client:app", "rpc_client:stub", label="1-2. Chunk & Trigger", fontsize="8")
    dot.edge("rpc_client:stub", "rpc_client:frame", label=" ")
    dot.edge("rpc_client:frame", "ws_client_transport:ws_api", label="3. Emit", fontsize="8")
    dot.edge("ws_client_transport:ws_api", "ws_client_transport:buffer", label="4. Push", fontsize="8")

    # Tier Transgression Cross-Drop (Forces vertical depth while drawing lines closer together)
    dot.edge("ws_client_transport:buffer", "ws_server_transport:ws_proto",
             label="5. TCP Connection Stream",
             color="#475569", penwidth="2.5", fontsize="8")

    # Tier 2: Server Gateway Handshake to RPC Routing Core
    dot.edge("ws_server_transport:ws_proto", "ws_server_transport:stream", label="6. Catch", fontsize="8")
    dot.edge("ws_server_transport:stream", "rpc_server:demux", label="7. Forward", fontsize="8")
    dot.edge("rpc_server:demux", "rpc_server:router", label="8-9. Decode & Invoke", fontsize="8")
    dot.edge("rpc_server:router", "rpc_server:handler", label=" ")

    # Full Duplex Streaming Feedback Loops (Compact ascending tracking vectors)
    dot.edge("rpc_server:handler", "ws_server_transport:stream", label="10. Yield", style="dashed", color="#64748b")
    dot.edge("ws_server_transport:ws_proto", "ws_client_transport:buffer", label="11. Net Return", style="dashed", color="#475569")
    dot.edge("ws_client_transport:ws_api", "rpc_client:stub", label="12. Client Event", style="dashed", color="#64748b")

    # --- STRUCTURAL MATRIX ALIGNMENT MARKS ---
    # Enforces perfect vertical alignment grids while respecting the 20% width compression
    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("rpc_client")
        s.node("ws_server_transport")

    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("ws_client_transport")
        s.node("rpc_server")

    return dot.pipe(format='svg').decode('utf-8')



def generate_swiftui_udp_architecture_graph():
    """
    Generates an ultra-narrow vertical stack blueprint of a SwiftUI UDP Engine.
    Forces a 1/5th width reduction by dropping all horizontal sibling ranks,
    aligning every single component into a absolute single vertical line.
    """
    dot = Digraph("D", comment="SwiftUI Native UDP Single Column Architecture")

    # Global template formatting attributes
    dot.attr('node', shape="plaintext", fontname="Sans serif", fontsize="8")
    dot.attr(rankdir="TB", splines="true")

    # Maximum compression spacing for a narrow profile
    dot.attr(nodesep="0.15")
    dot.attr(ranksep="0.25")

    # --- VERTICALLY STACKED COMPONENT NODES ---
    dot.node("ui_view", label='''<
   <table border="1" cellborder="0" cellspacing="1">
     <tr><td align="left"><b>SwiftUI View</b></td></tr>
     <tr><td align="left">Button("Send Datagram")</td></tr>
     <tr><td align="left"><font color="darkgreen">@StateObject Active</font></td></tr>
   </table>>''')

    dot.node("udp_client", label='''<
   <table border="1" cellborder="0" cellspacing="1">
     <tr><td align="left"><b>UDP Transmit Engine</b></td></tr>
     <tr><td align="left">NWConnection (.udp)</td></tr>
     <tr><td align="left"><font color="darkgreen">state: .ready</font></td></tr>
   </table>>''')

    dot.node("nw_parameters", label='''<
   <table border="1" cellborder="1" cellspacing="0" cellpadding="4" style="rounded">
     <tr><td align="left" bgcolor="#475569"><font color="white"><b>NWParameters Config</b></font></td></tr>
     <tr><td port="allow_fast" align="left">allowFastOpen = true</td></tr>
     <tr><td port="prohibited" align="left">prohibitedInterfaceTypes</td></tr>
     <tr><td port="required_type" align="left">requiredInterfaceType = .wifi</td></tr>
     <tr><td port="qos_class" align="left">qosClass = .background</td></tr>
   </table>>''')

    dot.node("udp_listener", label='''<
   <table border="1" cellborder="0" cellspacing="1">
     <tr><td align="left"><b>UDP Inbound Process</b></td></tr>
     <tr><td align="left">NWListener (Port: 5001)</td></tr>
     <tr><td align="left"><font color="red">listening</font></td></tr>
   </table>>''')

    dot.node("data_handler", label='''<
   <table border="1" cellborder="0" cellspacing="1">
     <tr><td align="left"><b>Message Pipeline</b></td></tr>
     <tr><td align="left">Data &rarr; String Parser</td></tr>
     <tr><td align="left"><font color="red">async worker</font></td></tr>
   </table>>''')

    dot.node("ui_update", label='''<
   <table border="1" cellborder="0" cellspacing="1">
     <tr><td align="left"><b>DispatchQueue.main.async Update</b></td></tr>
     <tr><td align="left">Publish to Client Log UI</td></tr>
     <tr><td align="left"><font color="red">todo</font></td></tr>
   </table>>''')

    # --- ARCHITECTURAL DATA FLOW EDGES (COMPACT STRINGS) ---

    # Client Init Sequence
    dot.edge("ui_view", "udp_client", label=" ") # 1. Invoke
    dot.edge("nw_parameters:allow_fast", "udp_client", label="2.Inject Opt 1.Invoke 7.Flush Cache", style="dashed", color="grey")

    # Wire Transit Route
    dot.edge("udp_client", "udp_listener", label="3.MTU Payload", color="#334155", penwidth="2.0")

    # Configuration Hooks into 3rd, 4th, and 5th Phases
    dot.edge("nw_parameters:prohibited", "udp_listener", label=" ", style="dotted", color="blue") # [3] Limit IF
    dot.edge("nw_parameters:required_type", "udp_listener", label=" ", style="dotted", color="purple") # [3] Wi-Fi Val

    dot.edge("udp_listener", "data_handler", label="4.Inbound Connection")
    dot.edge("nw_parameters:allow_fast", "udp_listener", label="[4] FastOpen Hook [3] Wi-Fi Val [3] Limit IF", style="dotted", color="blue")

    dot.edge("data_handler", "ui_update", label="5.Stream Yield")
    dot.edge("nw_parameters:prohibited", "data_handler", label="[5] Secure Check", style="dotted", color="blue")
    dot.edge("nw_parameters:qos_class", "data_handler", label="[5] QoS Class", style="dotted", color="purple")

    # Bottom-to-Top Ascending Return Loops (Leveraging tall vertical lines)
    dot.edge("ui_update", "ui_view", label="6.DispatchQueue.main.async Render", color="darkgreen")
    dot.edge("ui_view", "udp_client", label=" ", style="dashed", color="darkgreen") # 7. Flush Cache

    return dot.pipe(format='svg').decode('utf-8')


def generate_rtsp_rtp_streaming_graph():
    """
    Generates a high-density, vertical blueprint mapping RTSP and RTP streaming pipelines.
    Adheres exactly to the user-supplied 3-port master/child table template format.
    """
    dot = Digraph("H", comment="JavaScript RTSP and RTP Video Streaming Pipeline")

    # Global template formatting attributes
    dot.attr('node', shape="plaintext", fontname="Arial", fontsize="9")
    dot.attr(rankdir="TB", splines="true")

    # High-density horizontal and vertical compression metrics
    dot.attr(nodesep="0.20")
    dot.attr(ranksep="0.30")

    # --- MAIN PARENT ENGINE: JAVASCRIPT STREAMING GATEWAY ---
    # Implements the exact 3-port multi-column layout from your template
    dot.node("parent_engine", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="6" style="rounded">
       <tr><td colspan="3" bgcolor="#1e293b"><font color="white"><b>JS Streaming Media Gateway (Node.js/WebRTC)</b></font></td></tr>
       <tr>
         <td port="rtsp_cmd" bgcolor="#f8fafc"><b>Streaming Server 3</b><br/>Signaling &amp; Control</td>
         <td port="rtp_video" bgcolor="#f8fafc"><b>Server Port 1</b><br/>Video H.264 Stream</td>
         <td port="rtp_audio" bgcolor="#f8fafc"><b>Server Port 2</b><br/>Audio Opus Stream</td>
       </tr>
     </table>
    >''')

    # --- CHILD SUBCOMPONENTS (Using template cellborder='0' formatting) ---
    dot.node("child_rtsp", label='''<
     <table border="1" cellborder="0" cellspacing="2">
       <tr><td bgcolor="#475569"><font color="white"><b>Streaming Controller (TCP 554)</b></font></td></tr>
       <tr><td align="left">&bull; SETUP / PLAY Commands</td></tr>
       <tr><td align="left">&bull; Session Description (SDP)</td></tr>
       <tr><td><font color="darkgreen">State: Session Active</font></td></tr>
     </table>
    >''')

    dot.node("child_video", label='''<
     <table border="1" cellborder="0" cellspacing="2">
       <tr><td bgcolor="#0284c7"><font color="white"><b>Video Packetizer (UDP)</b></font></td></tr>
       <tr><td align="left">&bull; Timestamp Synchronization</td></tr>
       <tr><td align="left">&bull; H.264 NAL Unit Payload</td></tr>
       <tr><td><font color="blue">Jitter Buffer Linked</font></td></tr>
     </table>
    >''')

    dot.node("child_audio", label='''<
     <table border="1" cellborder="0" cellspacing="2">
       <tr><td bgcolor="#0d9488"><font color="white"><b>Audio Packetizer (UDP)</b></font></td></tr>
       <tr><td align="left">&bull; Sequence Packet Counter</td></tr>
       <tr><td align="left">&bull; Opus Frame Encoders</td></tr>
       <tr><td><font color="blue">PCM Decode Ready</font></td></tr>
     </table>
    >''')

    # --- DATA FLOW EDGES (MAPPED EXACTLY FROM PORT IDS) ---

    # Downstream routing pipes mapping parent ports to child cells
    dot.edge("parent_engine:rtsp_cmd", "child_rtsp", label="1. RTSP Handshake", color="#475569")
    dot.edge("parent_engine:rtp_video", "child_video", label="2. RTP Video Frames", color="#0284c7", penwidth="1.5")
    dot.edge("parent_engine:rtp_audio", "child_audio", label="3. RTP Audio Chunks", color="#0d9488", penwidth="1.5")

    # Feedback Quality Control Path (RTCP Synchronization Vector Loops)
    dot.edge("child_video", "parent_engine:rtp_video", label="4. RTCP Receiver Report", style="dashed", color="#ef4444")
    dot.edge("child_audio", "parent_engine:rtp_audio", label="5. RTCP Feedback Loop", style="dashed", color="#ef4444")

    return dot.pipe(format='svg').decode('utf-8')


def generate_php_mongodb_socket_graph():
    """
    Generates an unlabeled PHP-to-MongoDB TCP Socket network architecture layout.
    Uses descriptive component names mapped to distinct geometric templates.
    """
    dot = Digraph("D", comment="PHP MongoDB Geometric Component Pipeline")

    # Establish high-density vertical tower layout parameters
    dot.attr(rankdir="TB", splines="true")
    dot.attr(nodesep="0.20")
    dot.attr(ranksep="0.35")

    # --- DESCRIPTIVE GEOMETRIC NODES ---
    dot.node("php_app", shape="diamond", label="php webapp", style="filled", fillcolor="#167CCD", color="#334155") # #f8fafc
    dot.node("mongodb_driver", shape="box", label="driver extension", style="filled", fillcolor="#C2E3D4", color="#334155")
    dot.node("conn_pool", shape="cylinder", label="connection pool", style="filled", fillcolor="#9E7FF5", color="#334155")
    dot.node("tcp_socket", shape="cylinder", label="tcp socket", style="filled", fillcolor="#F2C2C4", color="#334155")
    dot.node("bson_encoder", shape="parallelogram", label="binary encoder", style="filled", fillcolor="#315BE6", color="#334155") #bson encoder
    dot.node("mongod_server", shape="hexagon", label="mongod server", style="filled", fillcolor="#6E8FAE", color="#334155")

    # --- UNLABELED PIPELINE EDGES (Exact Template Styles Applied) ---

    # App initiates extension setup (Dashed Grey)
    dot.edge("php_app", "mongodb_driver", style="dashed", color="grey")

    # Driver talks to Pool Manager (Multi-Channel Connection Boundary)
    dot.edge("mongodb_driver", "conn_pool", color="black:invis:black")

    # Pool Manager selects a persistent TCP Socket (Thick Backbone, No Arrow)
    dot.edge("conn_pool", "tcp_socket", penwidth="5", arrowhead="none", color="#334155")

    # Socket pipes raw data to BSON Encoder (Dashed Grey)
    dot.edge("tcp_socket", "bson_encoder", style="dashed", color="grey")

    # Packets stream straight into the Database Server Process Daemon (Thick Backbone)
    dot.edge("bson_encoder", "mongod_server", penwidth="5", arrowhead="none", color="#334155")

    return dot.pipe(format='svg').decode('utf-8')



def generate_java_rest_api_cluster_graph():
    """
    Generates a high-density vertical Java REST API layout using nested clusters.
    Adheres exactly to the user-supplied subgraph nesting template syntax.
    """
    # Initialize the main Root Directed Graph
    dot = Digraph("D", comment="Java RESTful API Architecture Grid")

    # Establish strict high-density vertical layout constraints
    dot.attr(rankdir="TB", splines="true")
    dot.attr(nodesep="0.25")
    dot.attr(ranksep="0.35")

    # Set default styling for the layout components
    dot.attr('node', shape="box", fontname="Arial", fontsize="9", style="filled", fillcolor="#f8fafc")

    # --- PARENT CLUSTER: THE JAVA SERVICE BOUNDARY ---
    with dot.subgraph(name="cluster_p") as cluster_p:
        cluster_p.attr(label="Java Application Runtime (Spring Boot Container)",
                       fontname="Arial-Bold", fontsize="10", color="#1e293b", style="dashed")

        # --- CHILD CLUSTER 1: BUSINESS LOGIC CORE SUBSYSTEM ---
        with cluster_p.subgraph(name="cluster_c1") as cluster_c1:
            cluster_c1.attr(label="Business Logic Subsystem",
                            fontname="Arial-Bold", fontsize="9", color="#334155", style="filled", fillcolor="#f1f5f9")

            # Node 'a': Layer Entry Component Point
            cluster_c1.node("a", label="Core Business Service\n(@Service Layer Component)")

            # --- GRAND-CHILD CLUSTER 1.1: SECURE DATA INFRASTRUCTURE ---
            with cluster_c1.subgraph(name="cluster_gc_1") as cluster_gc_1:
                cluster_gc_1.attr(label="Data Abstraction Unit",
                                  fontname="Arial", fontsize="9", color="#475569", style="solid")

                # Node 'b': Inner Domain Execution Unit Component
                cluster_gc_1.node("b", label="Spring Data JPA Repository\n(@Repository Base Component)")

            # --- GRAND-CHILD CLUSTER 1.2: STORAGE PLATFORM ---
            with cluster_c1.subgraph(name="cluster_gc_2") as cluster_gc_2:
                cluster_gc_2.attr(label="Persistent Storage Unit",
                                  fontname="Arial", fontsize="9", color="#475569", style="solid")

                # Nodes 'c' and 'd': Native Underlying Storage Relational Drivers
                cluster_gc_2.node("c", label="Hibernate Core Engine Context")
                cluster_gc_2.node("d", label="HikariCP Connection Pool Manager")

        # --- CHILD CLUSTER 2: INBOUND WEB CONTROLLER ROUTER ---
        with cluster_p.subgraph(name="cluster_c2") as cluster_c2:
            cluster_c2.attr(label="Web Presentation Subsystem",
                            fontname="Arial-Bold", fontsize="9", color="#334155", style="filled", fillcolor="#e2e8f0")

            # Node 'e': Edge API Gateway Routing Router
            cluster_c2.node("e", label="REST Endpoint Controller\n(@RestController Routing Module)")

    # --- ARCHITECTURAL DATA ROUTING CONNECTIONS ---

    # 1. Routing Traffic: Client HTTP Requests route to Web Controller Gateway
    dot.edge("e", "a", label=" Inbound Dispatch")

    # 2. Business Flow: Core Business Service talks down to Abstraction Layer
    dot.edge("a", "b", label=" Invoke Tx")

    # 3. Data Flow: Abstraction Layer communicates with DB Engine and Connection Pool
    dot.edge("b", "c")
    dot.edge("b", "d")

    return dot.pipe(format='svg').decode('utf-8')


def generate_flutter_ajax_nested_table_graph():
    """
    Generates an asynchronous Flutter client-to-server AJAX data cycle
    using the exact user-specified nested HTML table layout template.
    """
    dot = Digraph("D", comment="Flutter AJAX Async Data Loop Subsystem")

    # Establish structural formatting parameters
    dot.attr('node', shape="plaintext", fontname="Arial", fontsize="9")
    dot.attr(rankdir="TB") # Vertical structural alignment pipeline

    # Single master node wrapping the nested layout architecture
    dot.node("tbl", label='''<
      <table border='0' cellborder='1' color='#1e293b' cellspacing='0' cellpadding='6'>

        <tr>
          <td bgcolor="#1e293b"><font color="white"><b>Flutter Mobile Engine</b></font></td>
          <td bgcolor="#334155"><font color="white"><b>Asynchronous Transport</b></font></td>
          <td bgcolor="#475569"><font color="white"><b>Remote Backend Server</b></font></td>
        </tr>

        <tr>
          <td cellpadding='4' bgcolor="#f8fafc">
            <table color='#64748b' cellspacing='0' cellborder='1' cellpadding='3'>
              <tr><td colspan="3" bgcolor="#e2e8f0"><b>UI State Engine</b></td></tr>
              <tr><td><font point-size="8">Widget Tree</font></td><td><font point-size="8">@override Build</font></td><td><font point-size="8">Stateful Context</font></td></tr>
              <tr><td><font point-size="8">User Tap Event</font></td><td><b><font point-size="8">http.post() Dispatch</font></b></td><td><font point-size="8">FutureBuilder</font></td></tr>
              <tr><td><font point-size="8">Local Cache</font></td><td><font point-size="8">JSON Model Map</font></td><td><font point-size="8">MainActor Render</font></td></tr>
            </table>
          </td>

          <td colspan='2' rowspan='2' cellpadding='8' bgcolor="#f8fafc">
            <table color='#94a3b8' border='0' cellborder='1' cellpadding='6' cellspacing='0'>
              <tr>
                <td bgcolor="#cbd5e1"><b>Over-The-Wire Stream<br/>(AJAX alike)</b></td>
                <td bgcolor="#cbd5e1"><b>REST Endpoint Router</b></td>
                <td rowspan='2' bgcolor="#cbd5e1"><b>Database Storage Engine</b><br/>PostgreSQL / MongoDB<br/><font color="darkgreen">Connection Secure</font></td>
              </tr>
              <tr>
                <td align="left"><font point-size="8">HTTP Header Payload<br/>Content-Type:<br/>application/json</font></td>
                <td align="left"><font point-size="8">Node.js Express / Python Django<br/>Controller Response Handler</font></td>
              </tr>
            </table>
          </td>
        </tr>

        <tr>
          <td bgcolor="#f1f5f9" align="center"><b>JSON Async Stream Callback</b></td> # (Response Code: 200 OK)
        </tr>

      </table>
    >''')

    return dot.pipe(format='svg').decode('utf-8')


def generate_redux_async_thunk_graph():
    """
    Generates a streamlined, high-density TypeScript Redux Toolkit Async Thunk pipeline.
    Implements the exact branching structure template: A -> {B, C, D} -> {F}
    with a cohesive slate/indigo combined professional color theme.
    """
    dot = Digraph("D", comment="TypeScript Redux Toolkit Async Thunk Pipeline")

    # Establish strict vertical/diagonal grid formatting constraints
    dot.attr(rankdir="TB", splines="true")
    dot.attr(nodesep="0.40")
    dot.attr(ranksep="0.45")

    # Set default styling for layout components
    dot.attr('node', shape="box", fontname="Arial", fontsize="9", style="filled,rounded")

    # --- COMPONENT LAYER NODES (A -> {B, C, D} -> F) ---

    # Node A: The Trigger Origin Point (React Component Lifecycle UI View)
    dot.node("A", label="React Component UI\n(dispatch(fetchDataUser()))",
             fillcolor="#312e81", fontcolor="white", color="#1e1b4b")

    # Nodes B, C, D: The Asynchronous Redux Thunk Action Lifecycle State Branches
    dot.node("B", label="Thunk Lifecycle: .pending\n(Set loading = true,\nerror = null)",
             fillcolor="#f1f5f9", fontcolor="#1e293b", color="#64748b")

    dot.node("C", label="Thunk Lifecycle: .fulfilled\n(Payload Recieved / HTTP 200)",
             fillcolor="#e0f2fe", fontcolor="#0369a1", color="#38bdf8")

    dot.node("D", label="Thunk Lifecycle: .rejected\n(Catch Error / HTTP 500 Context)",
             fillcolor="#fee2e2", fontcolor="#b91c1c", color="#f87171")

    # Node F: The State Convergence Point (Redux Slice Reducer to UI Update Hook)
    dot.node("F", label="Slice ExtraReducers Layer\n(State Synced -> UI Re-renders via useSelector)",
             fillcolor="#4338ca", fontcolor="white", color="#312e81")

    # --- BRANCHING EDGE PIPELINE CONNECTIONS ---

    # Structural Edge Route 1: Action Dispatch Event Branches out to Lifecycle States (A -> {B, C, D})
    dot.edge("A", "B", label=" 1a. Dispatched", color="#64748b", fontname="Arial-Italic", fontsize="8")
    dot.edge("A", "C", label=" 1b. Axios API Fetch Success", color="#0284c7", fontname="Arial-Italic", fontsize="8", penwidth="1.5")
    dot.edge("A", "D", label=" 1c. Network Exception Fail", color="#dc2626", fontname="Arial-Italic", fontsize="8", style="dashed")

    # Structural Edge Route 2: Lifecycle Actions Converge onto Reducer State ( {B, C, D} -> F )
    dot.edge("B", "F", color="#64748b")
    dot.edge("C", "F", color="#0284c7", penwidth="1.5")
    dot.edge("D", "F", color="#dc2626")

    return dot.pipe(format='svg').decode('utf-8')



def generate_dotnet_grpc_protobuf_graph():
    """
    Generates a high-density, rank-grouped .NET gRPC and Protobuf pipeline.
    FIXED: Replaced shape=record with shape=plaintext and HTML labels to prevent
    the flat-edge rank=same layout crash.
    """
    dot = Digraph("R", comment="dotNET gRPC Protobuf Engine Architecture")

    # Use plaintext to let custom HTML table markup define the record boundaries cleanly
    dot.attr('node', shape="plaintext", fontname="Arial", fontsize="9")
    dot.attr(rankdir="TB", splines="true")

    # Global layout compression spacing
    dot.attr(nodesep="0.35")
    dot.attr(ranksep="0.45")

    # --- COMPILATION TIER COMPONENTS (Top Row Matrix - HTML Labels) ---
    dot.node("rA", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#e2e8f0"><b>schema.proto File</b></td></tr>
       <tr><td port="f1">service UserServices</td></tr>
       <tr><td port="f2">message UserRequest</td></tr>
     </table>
    >''')

    dot.node("sA", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#cbd5e1"><b>Protobuf Compiler (protoc)</b></td></tr>
       <tr><td port="f1">MSBuild Integration Core</td></tr>
       <tr><td port="f2">Code Generator Target</td></tr>
     </table>
    >''')

    dot.node("tA", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#cbd5e1"><b>Generated C# Stubs</b></td></tr>
       <tr><td port="f1">UserServiceBase</td></tr>
       <tr><td port="f2">Strongly-Typed Models</td></tr>
     </table>
    >''')

    # --- RUNTIME WIRE TIER COMPONENTS (Bottom Row Matrix) ---
    dot.node("uB", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#bae6fd"><font color="#0369a1"><b>gRPC Client App</b></font></td></tr>
       <tr><td port="f1">Dependency Injection Channel</td></tr>
       <tr><td port="f2">Channel Options Block</td></tr>
     </table>
    >''')

    dot.node("vB", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#0284c7"><font color="white"><b>Kestrel HTTP/2 Server</b></font></td></tr>
       <tr><td port="f1">Binary Framing Protocol Layer</td></tr>
       <tr><td port="f2">TLS Multiplexing Engine</td></tr>
     </table>
    >''')

    dot.node("wB", label='''<
     <table border="1" cellborder="1" cellspacing="0" cellpadding="5" bgcolor="#f8fafc">
       <tr><td port="f0" bgcolor="#6E8FAE"><font color="white"><b>UserService Concrete Impl</b></font></td></tr>
       <tr><td port="f1">Async Stream Channel Provider</td></tr>
       <tr><td port="f2">App Database Worker Context</td></tr>
     </table>
    >''')

    # External contextual nodes
    dot.node("t", label="Developer Spec Entry", shape="box", style="filled", fillcolor="#f1f5f9", color="#cbd5e1")
    dot.node("u", label="Main App Frontend Logger", shape="box", style="filled", fillcolor="#f1f5f9", color="#cbd5e1")

    # --- LOCK HORIZONTAL ROW RANKS ---
    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("rA")
        s.node("sA")
        s.node("tA")

    with dot.subgraph() as s:
        s.attr(rank="same")
        s.node("uB")
        s.node("vB")
        s.node("wB")

    # --- ARCHITECTURAL DATA FLOW CONNECTIONS ---
    dot.edge("rA:f1", "sA:f0", label=" Compile", color="#475569")
    dot.edge("sA:f2", "vB:f1", label=" Code-Gen Bind", color="#475569")
    dot.edge("t", "rA:f0")
    dot.edge("uB:f1", "vB:f0", label=" Stream Call", penwidth="1.5", color="#0284c7")
    dot.edge("wB:f0", "u")
    dot.edge("wB:f1", "tA:f1", label=" Extends", style="dashed", color="#64748b")

    return dot.pipe(format='svg').decode('utf-8')

def generate_expo_fetch_pipeline_graph():
    """
    Generates an Expo / React Native API fetch data pipeline graph.
    Implements the exact structural layout template using HTML-like tables and step dependencies.
    """
    dot = Digraph("D", comment="Expo API Fetch Pipeline Matrix")

    # Establish default layout formatting parameters
    dot.attr('node', shape="plaintext", fontname="Arial", fontsize="7")
    dot.attr(rankdir="LR", splines="true") # Left-to-Right orientation matching the task sequence
    dot.attr(nodesep="0.25")
    dot.attr(ranksep="0.40")

    # --- EXPO FLOW COMPONENT ENTITIES ---

    # Task 1: UI Trigger Interceptor
    dot.node("task_menu", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 1: User Action</b></td></tr>
       <tr><td align="left">Press Refresh Button</td></tr>
       <tr><td align="left"><font color="darkgreen">done</font></td></tr>
     </table>>''')

    # Task 2: Async Lifecycle Initializer
    dot.node("task_ingredients", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 2: State Update</b></td></tr>
       <tr><td align="left">Set isLoading = true</td></tr>
       <tr><td align="left"><font color="darkgreen">done</font></td></tr>
     </table>>''')

    # Task 4: Inbound Network Parameters Configuration (Parallel Anchor)
    dot.node("task_invitation", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 4: Setup Request</b></td></tr>
       <tr><td align="left">Attach Token Auth JWT</td></tr>
       <tr><td align="left"><font color="darkgreen">done</font></td></tr>
     </table>>''')

    # Task 5: Core JavaScript Network Request Execution
    dot.node("task_cook", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 5: Native Networking</b></td></tr>
       <tr><td align="left">Expo.Network HTTP Fetch</td></tr>
       <tr><td align="left"><font color="red">todo</font></td></tr>
     </table>>''')

    # Task 3: Local LocalStorage Cache Pre-loader (Independent Parallel Dependency)
    dot.node("task_table", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 3: Cache Read</b></td></tr>
       <tr><td align="left">Load Stale-While-Revalidate</td></tr>
       <tr><td align="left"><font color="red">todo</font></td></tr>
     </table>>''')

    # Task 6: Terminal Interface Output State Re-rendering
    dot.node("task_eat", label='''<
     <table border="1" cellborder="0" cellspacing="1" cellpadding="4" bgcolor="#f8fafc">
       <tr><td align="left"><b>Task 6: Finalize View</b></td></tr>
       <tr><td align="left">Render FlatList Content</td></tr>
       <tr><td align="left"><font color="red">todo</font></td></tr>
     </table>>''')

    # --- ARCHITECTURAL DATA FLOW DEPENDENCIES ---
    dot.edge("task_menu", "task_ingredients", color="#475569")
    dot.edge("task_ingredients", "task_cook", color="#475569")
    dot.edge("task_invitation", "task_cook", color="#475569")
    dot.edge("task_table", "task_eat", color="#94a3b8", style="dashed")
    dot.edge("task_cook", "task_eat", color="#0284c7", penwidth="1.5")

    return dot.pipe(format='svg').decode('utf-8')

# import gv

# def create_pure_python_graph():
#     # graph_handle gv.digraph (name);
#     g = gv.digraph("Q")

#     # Establish global default node settings
#     # Obtain handles of proto node/edge for setting default attribute values
#     proto_node = gv.protonode(g)
#     gv.setv(proto_node, "shape", "record")

#     # Create explicit node instances
#     # node_handle gv.node (graph_handle,name);
#     nd_1   = gv.node(g, "nd_1")
#     nd_2   = gv.node(g, "nd_2")
#     nd_3_a = gv.node(g, "nd_3_a")
#     nd_3_l = gv.node(g, "nd_3_l")
#     nd_3   = gv.node(g, "nd_3")
#     nd_3_r = gv.node(g, "nd_3_r")
#     nd_4   = gv.node(g, "nd_4")

#     # Set custom label values on individual handles
#     gv.setv(nd_1, "label", "Node 1")
#     gv.setv(nd_2, "label", "Node 2")
#     gv.setv(nd_3_a, "label", "Above Right Node 3")
#     gv.setv(nd_3_l, "label", "Left of Node 3")
#     gv.setv(nd_3, "label", "Node 3")
#     gv.setv(nd_3_r, "label", "Right of Node 3")
#     gv.setv(nd_4, "label", "Node 4")

#     # Create directional edges
#     # edge_handle gv.edge (tail_node_handle,head_node_handle);
#     gv.edge(nd_3_a, nd_3_r)
#     gv.edge(nd_1, nd_2)
#     gv.edge(nd_2, nd_3)
#     gv.edge(nd_3, nd_4)

#     # Create Cluster Subgraph
#     # graph_handle gv.graph (graph_handle,name);
#     sub_g = gv.graph(g, "cluster_R")

#     # Add nodes to sub-graph structure and format specific relationships
#     nd_3_l_sub = gv.node(sub_g, "nd_3_l")
#     nd_3_sub   = gv.node(sub_g, "nd_3")
#     nd_3_r_sub = gv.node(sub_g, "nd_3_r")

#     # Configure connecting metrics inside sub-graph bounds
#     e1 = gv.edge(nd_3_l_sub, nd_3_sub)
#     e2 = gv.edge(nd_3_sub, nd_3_r_sub)

#     # Apply special styling rules on specific edge sub-handles
#     gv.setv(e1, "color", "grey")
#     gv.setv(e1, "arrowhead", "none")
#     gv.setv(e2, "color", "grey")
#     gv.setv(e2, "arrowhead", "none")

#     # Layout generation process
#     gv.layout(g, "dot")
#     svg_output = gv.renderresult(g, "svg")
#     gv.rm(g)

#     return svg_output
#     return render(request, 'terminal.html', {'names': names, 'index': idx})