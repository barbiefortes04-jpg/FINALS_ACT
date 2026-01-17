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
        Schema::create('submissions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->onDelete('cascade');
            $table->foreignId('submitted_by')->constrained('users')->onDelete('cascade');
            $table->enum('submission_type', [
                'proposal',
                'chapter_1',
                'chapter_2',
                'chapter_3',
                'draft',
                'final_paper',
                'supplementary'
            ]);
            $table->string('file_name');
            $table->string('file_path', 500);
            $table->bigInteger('file_size')->comment('in bytes');
            $table->string('file_type', 50);
            $table->integer('version')->default(1);
            $table->text('notes')->nullable();
            $table->enum('status', ['pending', 'reviewed', 'approved', 'rejected'])->default('pending');
            $table->timestamps();

            $table->index('project_id');
            $table->index('submitted_by');
            $table->index('submission_type');
            $table->index('status');
            $table->index('version');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('submissions');
    }
};
