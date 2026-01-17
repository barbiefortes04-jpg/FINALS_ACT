<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Submission;
use App\Models\Project;
use App\Models\ActivityLog;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class SubmissionController extends Controller
{
    /**
     * Get all submissions for a project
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
                'message' => 'Unauthorized to view submissions'
            ], 403);
        }

        $submissions = Submission::where('project_id', $projectId)
            ->with('submittedBy')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $submissions
        ]);
    }

    /**
     * Upload a new submission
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

        // Only student who owns the project can submit
        if ($project->student_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to submit files for this project'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'file' => 'required|file|mimes:pdf,doc,docx|max:10240', // Max 10MB
            'submission_type' => 'required|in:proposal,chapter_1,chapter_2,chapter_3,draft,final_paper,supplementary',
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $file = $request->file('file');

        // Generate unique filename
        $filename = time() . '_' . $file->getClientOriginalName();
        $filePath = $file->storeAs('submissions/' . $projectId, $filename, 'public');

        // Get next version number for this submission type
        $lastVersion = Submission::where('project_id', $projectId)
            ->where('submission_type', $request->submission_type)
            ->max('version') ?? 0;

        $submission = Submission::create([
            'project_id' => $projectId,
            'submitted_by' => $user->id,
            'submission_type' => $request->submission_type,
            'file_name' => $file->getClientOriginalName(),
            'file_path' => $filePath,
            'file_size' => $file->getSize(),
            'file_type' => $file->getClientMimeType(),
            'version' => $lastVersion + 1,
            'notes' => $request->notes,
            'status' => 'pending',
        ]);

        // Log activity
        ActivityLog::log('submission_uploaded', 'submission', $submission->id, [
            'project_id' => $projectId,
            'submission_type' => $request->submission_type,
            'file_name' => $file->getClientOriginalName(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Submission uploaded successfully',
            'data' => $submission
        ], 201);
    }

    /**
     * Download a submission file
     */
    public function download(Request $request, $id)
    {
        $user = $request->user();
        $submission = Submission::with('project')->find($id);

        if (!$submission) {
            return response()->json([
                'success' => false,
                'message' => 'Submission not found'
            ], 404);
        }

        if (!$submission->canBeViewedBy($user)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to download this file'
            ], 403);
        }

        // Log activity
        ActivityLog::log('submission_downloaded', 'submission', $submission->id);

        return Storage::disk('public')->download($submission->file_path, $submission->file_name);
    }

    /**
     * Update submission status (teacher/admin only)
     */
    public function updateStatus(Request $request, $id)
    {
        $submission = Submission::find($id);

        if (!$submission) {
            return response()->json([
                'success' => false,
                'message' => 'Submission not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'status' => 'required|in:pending,reviewed,approved,rejected',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $submission->update(['status' => $request->status]);

        // Log activity
        ActivityLog::log('submission_status_updated', 'submission', $submission->id, [
            'status' => $request->status,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Submission status updated successfully',
            'data' => $submission
        ]);
    }

    /**
     * Delete a submission
     */
    public function destroy(Request $request, $id)
    {
        $user = $request->user();
        $submission = Submission::with('project')->find($id);

        if (!$submission) {
            return response()->json([
                'success' => false,
                'message' => 'Submission not found'
            ], 404);
        }

        // Only student who owns the project or admin can delete
        if ($submission->project->student_id !== $user->id && !$user->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized to delete this submission'
            ], 403);
        }

        // Delete file from storage
        Storage::disk('public')->delete($submission->file_path);

        // Log activity
        ActivityLog::log('submission_deleted', 'submission', $submission->id, [
            'file_name' => $submission->file_name,
        ]);

        $submission->delete();

        return response()->json([
            'success' => true,
            'message' => 'Submission deleted successfully'
        ]);
    }
}
