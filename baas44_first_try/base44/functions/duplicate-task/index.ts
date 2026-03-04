import { createClientFromRequest } from "npm:@base44/sdk";

Deno.serve(async (req) => {
  try {
    const base44 = createClientFromRequest(req);
    const payload = await req.json().catch(() => ({}));
    const taskId = payload?.taskId;

    if (!taskId) {
      return Response.json(
        { error: "taskId is required" },
        { status: 400 }
      );
    }

    const task = await base44.asServiceRole.entities.Task.get(taskId);
    if (!task) {
      return Response.json(
        { error: "Task not found" },
        { status: 404 }
      );
    }

    const duplicatedTask = await base44.asServiceRole.entities.Task.create({
      title: payload.title ?? `${task.title} (copy)`,
      completed: task.completed,
    });

    return Response.json({ success: true, task: duplicatedTask });
  } catch (error) {
    const message = error instanceof Error ? error.message : "An unexpected error occurred";
    return Response.json({ error: message }, { status: 500 });
  }
});
