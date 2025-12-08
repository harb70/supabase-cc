import { serve } from "https://deno.land/std@0.177.0/http/server.ts";

const functionHandlers = new Map<string, (req: Request) => Promise<Response>>();

// Register function handlers dynamically
// Add new functions by importing them here
import { handler as helloHandler } from "../hello/index.ts";
functionHandlers.set("hello", helloHandler);

serve(
  async (req: Request) => {
    const url = new URL(req.url);
    const pathParts = url.pathname.split("/").filter(Boolean);

    // Health check endpoint
    if (url.pathname === "/" || url.pathname === "/health") {
      return new Response(JSON.stringify({ status: "ok", version: "1.0.0" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    // Route to function handler
    const functionName = pathParts[0];

    if (!functionName) {
      return new Response(JSON.stringify({ error: "Function name required" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    const handler = functionHandlers.get(functionName);

    if (!handler) {
      return new Response(
        JSON.stringify({ error: `Function '${functionName}' not found` }),
        {
          status: 404,
          headers: { "Content-Type": "application/json" },
        },
      );
    }

    try {
      return await handler(req);
    } catch (error) {
      console.error(`Error in function '${functionName}':`, error);
      return new Response(JSON.stringify({ error: "Internal server error" }), {
        status: 500,
        headers: { "Content-Type": "application/json" },
      });
    }
  },
  { port: 9000 },
);

console.log("Edge Functions server running on port 9000");
