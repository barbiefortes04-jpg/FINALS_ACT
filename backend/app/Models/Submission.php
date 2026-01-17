<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Submission extends Model
{
    use HasFactory;

    protected $fillable = [
        'project_id',
        'submitted_by',
        'submission_type',
        'file_name',
        'file_path',
        'file_size',
        'file_type',
        'version',
        'notes',
        'status',
    ];

    /**
     * Get the project this submission belongs to
     */
    public function project()
    {
        return $this->belongsTo(Project::class);
    }

    /**
     * Get the user who submitted this
     */
    public function submittedBy()
    {
        return $this->belongsTo(User::class, 'submitted_by');
    }

    /**
     * Get all comments for this submission
     */
    public function comments()
    {
        return $this->hasMany(Comment::class);
    }

    /**
     * Check if user can view this submission
     */
    public function canBeViewedBy(User $user): bool
    {
        return $this->project->canBeViewedBy($user);
    }

    /**
     * Get human-readable file size
     */
    public function getFileSizeHumanAttribute(): string
    {
        $bytes = $this->file_size;
        $units = ['B', 'KB', 'MB', 'GB'];
        $i = 0;

        while ($bytes >= 1024 && $i < count($units) - 1) {
            $bytes /= 1024;
            $i++;
        }

        return round($bytes, 2) . ' ' . $units[$i];
    }
}
