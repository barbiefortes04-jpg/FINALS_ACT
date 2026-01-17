<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('projects', function (Blueprint $table) {
            $table->id();
            $table->string('title', 500);
            $table->text('description')->nullable();
            $table->foreignId('student_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('teacher_id')->nullable()->constrained('users')->onDelete('set null');
            $table->enum('status', [
                'draft',
                'pending_proposal',
                'proposal_approved',
                'proposal_rejected',
                'in_progress',
                'pending_review',
                'revision_required',
                'final_paper_submitted',
                'approved',
                'completed'
            ])->default('draft');
            $table->string('research_field', 200)->nullable();
            $table->text('keywords')->nullable()->comment('Comma-separated keywords');
            $table->date('start_date')->nullable();
            $table->date('submission_deadline')->nullable();
            $table->date('completion_date')->nullable();
            $table->string('grade', 10)->nullable();
            $table->timestamps();

            $table->index('student_id');
            $table->index('teacher_id');
            $table->index('status');
            $table->index('research_field');
            $table->fullText(['title', 'keywords']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('projects');
    }
};
