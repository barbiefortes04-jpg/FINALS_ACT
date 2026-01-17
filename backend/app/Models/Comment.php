<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Comment extends Model
{
    use HasFactory;

    protected $fillable = [
        'project_id',
        'submission_id',
        'user_id',
        'comment_type',
        'content',
        'is_private',
        'parent_comment_id',
    ];

    protected $casts = [
        'is_private' => 'boolean',
    ];

    /**
     * Get the project this comment belongs to
     */
    public function project()
    {
        return $this->belongsTo(Project::class);
    }

    /**
     * Get the submission this comment is for
     */
    public function submission()
    {
        return $this->belongsTo(Submission::class);
    }

    /**
     * Get the user who made this comment
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Get the parent comment
     */
    public function parentComment()
    {
        return $this->belongsTo(Comment::class, 'parent_comment_id');
    }

    /**
     * Get all replies to this comment
     */
    public function replies()
    {
        return $this->hasMany(Comment::class, 'parent_comment_id');
    }

    /**
     * Check if user can view this comment
     */
    public function canBeViewedBy(User $user): bool
    {
        // Private comments can only be viewed by mentors and admins
        if ($this->is_private && !$user->isTeacher() && !$user->isAdmin()) {
            return false;
        }

        return $this->project->canBeViewedBy($user);
    }
}
