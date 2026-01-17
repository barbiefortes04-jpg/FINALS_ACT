<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Project extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'description',
        'student_id',
        'teacher_id',
        'status',
        'research_field',
        'keywords',
        'start_date',
        'submission_deadline',
        'completion_date',
        'grade',
    ];

    protected $casts = [
        'start_date' => 'date',
        'submission_deadline' => 'date',
        'completion_date' => 'date',
    ];

    /**
     * Get the student who owns this project
     */
    public function student()
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    /**
     * Get the teacher assigned to this project
     */
    public function teacher()
    {
        return $this->belongsTo(User::class, 'teacher_id');
    }

    /**
     * Get all submissions for this project
     */
    public function submissions()
    {
        return $this->hasMany(Submission::class);
    }

    /**
     * Get all comments for this project
     */
    public function comments()
    {
        return $this->hasMany(Comment::class);
    }

    /**
     * Scope to filter by status
     */
    public function scopeStatus($query, $status)
    {
        return $query->where('status', $status);
    }

    /**
     * Scope to filter projects visible to a user based on their role
     */
    public function scopeVisibleTo($query, User $user)
    {
        if ($user->isAdmin()) {
            return $query; // Admins see all projects
        }

        if ($user->isTeacher()) {
            return $query->where('teacher_id', $user->id);
        }

        if ($user->isStudent()) {
            return $query->where('student_id', $user->id);
        }

        return $query->whereRaw('1 = 0'); // No access
    }

    /**
     * Check if user can view this project
     */
    public function canBeViewedBy(User $user): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($user->isTeacher() && $this->teacher_id === $user->id) {
            return true;
        }

        if ($user->isStudent() && $this->student_id === $user->id) {
            return true;
        }

        return false;
    }

    /**
     * Check if user can edit this project
     */
    public function canBeEditedBy(User $user): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($user->isStudent() && $this->student_id === $user->id) {
            return true;
        }

        return false;
    }
}
