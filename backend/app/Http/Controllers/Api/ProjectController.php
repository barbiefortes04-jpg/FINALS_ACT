<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Project;
use App\Models\ActivityLog;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ProjectController extends Controller
{
    /**
     * Get all projects (filtered by role)
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Project::with(['student', 'teacher']);

        // Apply role-based filtering
        if ($user->isStudent()) {
            $query->where('student_id', $user->id);
        } elseif ($user->isTeacher()) {
            $query->where('teacher_id', $user->id);
        }
        // Admin sees all projects (no filter)

        // Optional status filter
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $projects = $query->orderBy('created_at', 'desc')->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $projects
        ]);
    }

    /**
     * Get a single project
     */
    public function show(Request $request, $id)
    {
        $user = $request->user();
        $project = Project::with(['student', 'teacher', 'submissions', 'comments.user'])->find($id);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        // Check if user can view this project
        if (!$project->canBeViewedBy($user)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to view this project'
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $project
        ]);
    }

    /**
     * Create a new project (students only)
     */
    public function store(Request $request)
    {
        $user = $request->user();

        if (!$user->isStudent()) {
            return response()->json([
                'success' => false,
                'message' => 'Only students can create projects'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:500',
            'description' => 'nullable|string',
            'research_field' => 'nullable|string|max:200',
            'keywords' => 'nullable|string',
            'submission_deadline' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $project = Project::create([
            'title' => $request->title,
            'description' => $request->description,
            'student_id' => $user->id,
            'research_field' => $request->research_field,
            'keywords' => $request->keywords,
            'submission_deadline' => $request->submission_deadline,
            'status' => 'draft',
        ]);

        // Log activity
        ActivityLog::log('project_created', 'project', $project->id, [
            'title' => $project->title,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Project created successfully',
            'data' => $project
        ], 201);
    }

    /**
     * Update a project
     */
    public function update(Request $request, $id)
    {
        $user = $request->user();
        $project = Project::find($id);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        // Check if user can edit this project
        if (!$project->canBeEditedBy($user)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to edit this project'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'title' => 'sometimes|string|max:500',
            'description' => 'nullable|string',
            'research_field' => 'nullable|string|max:200',
            'keywords' => 'nullable|string',
            'submission_deadline' => 'nullable|date',
            'status' => 'sometimes|in:draft,pending_proposal,in_progress',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $project->update($request->only([
            'title',
            'description',
            'research_field',
            'keywords',
            'submission_deadline',
            'status'
        ]));

        // Log activity
        ActivityLog::log('project_updated', 'project', $project->id);

        return response()->json([
            'success' => true,
            'message' => 'Project updated successfully',
            'data' => $project
        ]);
    }

    /**
     * Assign teacher to project (admin only)
     */
    public function assignTeacher(Request $request, $id)
    {
        $project = Project::find($id);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'teacher_id' => 'required|exists:users,id',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $project->update(['teacher_id' => $request->teacher_id]);

        // Log activity
        ActivityLog::log('teacher_assigned', 'project', $project->id, [
            'teacher_id' => $request->teacher_id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Teacher assigned successfully',
            'data' => $project->load('teacher')
        ]);
    }

    /**
     * Update project status (teacher/admin only)
     */
    public function updateStatus(Request $request, $id)
    {
        $project = Project::find($id);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'status' => 'required|in:pending_proposal,proposal_approved,proposal_rejected,in_progress,pending_review,revision_required,final_paper_submitted,approved,completed',
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $project->update(['status' => $request->status]);

        // Log activity
        ActivityLog::log('project_status_updated', 'project', $project->id, [
            'status' => $request->status,
            'notes' => $request->notes,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Project status updated successfully',
            'data' => $project
        ]);
    }

    /**
     * Delete a project (admin only)
     */
    public function destroy(Request $request, $id)
    {
        $project = Project::find($id);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        // Log activity before deletion
        ActivityLog::log('project_deleted', 'project', $project->id, [
            'title' => $project->title,
        ]);

        $project->delete();

        return response()->json([
            'success' => true,
            'message' => 'Project deleted successfully'
        ]);
    }
}
