<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared("
                CREATE OR REPLACE FUNCTION check_task_project_ownership()
                RETURNS TRIGGER AS \$\$
                BEGIN
                    IF NEW.project_id IS NOT NULL THEN
                        IF NOT EXISTS (
                            SELECT 1 FROM projects
                            WHERE id = NEW.project_id AND user_id = NEW.user_id
                        ) THEN
                            RAISE EXCEPTION 'Task user_id (%) does not match project user_id for project %', NEW.user_id, NEW.project_id;
                        END IF;
                    END IF;
                    RETURN NEW;
                END;
                \$\$ LANGUAGE plpgsql;

                DROP TRIGGER IF EXISTS trg_enforce_task_project_ownership ON tasks;
                CREATE TRIGGER trg_enforce_task_project_ownership
                BEFORE INSERT OR UPDATE OF project_id, user_id ON tasks
                FOR EACH ROW EXECUTE FUNCTION check_task_project_ownership();
            ");
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared('
                DROP TRIGGER IF EXISTS trg_enforce_task_project_ownership ON tasks;
                DROP FUNCTION IF EXISTS check_task_project_ownership();
            ');
        }
    }
};
