<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Comment;
use App\Models\Project;
use App\Models\ActivityLog;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CommentController extends Controller
{
    /**
     * Get all comments for a project
     */
    public function index(Request $request, $projectId)
    {
        $user = $request->user();
        $project = Project::find($projectId);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        if (!$project->canBeViewedBy($user)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to view comments'
            ], 403);
        }

        $query = Comment::where('project_id', $projectId)
            ->with(['user', 'replies.user']);

        // Filter private comments for students
        if ($user->isStudent()) {
            $query->where('is_private', false);
        }

        $comments = $query->whereNull('parent_comment_id')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $comments
        ]);
    }

    /**
     * Create a new comment
     */
    public function store(Request $request, $projectId)
    {
        $user = $request->user();
        $project = Project::find($projectId);

        if (!$project) {
            return response()->json([
                'success' => false,
                'message' => 'Project not found'
            ], 404);
        }

        if (!$project->canBeViewedBy($user)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to comment on this project'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'content' => 'required|string',
            'comment_type' => 'required|in:feedback,question,revision_request,approval,general',
            'submission_id' => 'nullable|exists:submissions,id',
            'is_private' => 'sometimes|boolean',
            'parent_comment_id' => 'nullable|exists:comments,id',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        // Only teachers and admins can create private comments
        $isPrivate = $request->is_private ?? false;
        if ($isPrivate && !$user->isTeacher() && !$user->isAdmin()) {
            $isPrivate = false;
        }

        $comment = Comment::create([
            'project_id' => $projectId,
            'submission_id' => $request->submission_id,
            'user_id' => $user->id,
            'comment_type' => $request->comment_type,
            'content' => $request->content,
            'is_private' => $isPrivate,
            'parent_comment_id' => $request->parent_comment_id,
        ]);

        // Log activity
        ActivityLog::log('comment_created', 'comment', $comment->id, [
            'project_id' => $projectId,
            'comment_type' => $request->comment_type,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Comment created successfully',
            'data' => $comment->load('user')
        ], 201);
    }

    /**
     * Update a comment
     */
    public function update(Request $request, $id)
    {
        $user = $request->user();
        $comment = Comment::find($id);

        if (!$comment) {
            return response()->json([
                'success' => false,
                'message' => 'Comment not found'
            ], 404);
        }

        // Only the comment author can edit
        if ($comment->user_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to edit this comment'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'content' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $comment->update(['content' => $request->content]);

        // Log activity
        ActivityLog::log('comment_updated', 'comment', $comment->id);

        return response()->json([
            'success' => true,
            'message' => 'Comment updated successfully',
            'data' => $comment
        ]);
    }

    /**
     * Delete a comment
     */
    public function destroy(Request $request, $id)
    {
        $user = $request->user();
        $comment = Comment::find($id);

        if (!$comment) {
            return response()->json([
                'success' => false,
                'message' => 'Comment not found'
            ], 404);
        }

        // Only the comment author or admin can delete
        if ($comment->user_id !== $user->id && !$user->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to delete this comment'
            ], 403);
        }

        // Log activity
        ActivityLog::log('comment_deleted', 'comment', $comment->id);

        $comment->delete();

        return response()->json([
            'success' => true,
            'message' => 'Comment deleted successfully'
        ]);
    }
}
