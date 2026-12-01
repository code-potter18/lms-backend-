-- Additive migration for NexaLab Home Sample Collection
-- Safe & backward-compatible: adds 1 nullable/defaulted column on lab_order and 3 new tables.

ALTER TABLE "lab_order"
ADD COLUMN IF NOT EXISTS "collection_source" VARCHAR(50) DEFAULT 'DOCTOR_ORDER';

CREATE TABLE IF NOT EXISTS "home_collection_booking" (
    "id" BIGSERIAL NOT NULL,
    "booking_id" VARCHAR(100) NOT NULL,
    "patient_id" VARCHAR(100) NOT NULL,
    "patient_history_id" VARCHAR(100),
    "lab_order_id" VARCHAR(100),
    "branch_id" VARCHAR(100),
    "assigned_technician_id" VARCHAR(100),
    "assigned_at" TIMESTAMP(6),
    "scheduled_date" DATE NOT NULL,
    "preferred_slot" VARCHAR(50) NOT NULL,
    "priority" VARCHAR(50) DEFAULT 'Normal',
    "visit_status" VARCHAR(50) NOT NULL DEFAULT 'BOOKED',
    "house_no" VARCHAR(100),
    "street" VARCHAR(255),
    "area" VARCHAR(150),
    "city" VARCHAR(100),
    "state" VARCHAR(100),
    "pincode" VARCHAR(20),
    "landmark" VARCHAR(255),
    "contact_person" VARCHAR(150),
    "alternate_mobile" VARCHAR(50),
    "visit_instructions" TEXT,
    "accessibility_notes" TEXT,
    "reschedule_count" INTEGER NOT NULL DEFAULT 0,
    "created_by" VARCHAR(100),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "home_collection_booking_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "home_collection_booking_booking_id_key" UNIQUE ("booking_id"),
    CONSTRAINT "home_collection_booking_lab_order_id_key" UNIQUE ("lab_order_id"),
    CONSTRAINT "fk_hc_booking_patient" FOREIGN KEY ("patient_id") REFERENCES "patient_bio_data"("patient_id") ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT "fk_hc_booking_history" FOREIGN KEY ("patient_history_id") REFERENCES "patient_history"("patient_history_id") ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT "fk_hc_booking_order" FOREIGN KEY ("lab_order_id") REFERENCES "lab_order"("lab_order_id") ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT "fk_hc_booking_branch" FOREIGN KEY ("branch_id") REFERENCES "branch"("branch_id") ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT "fk_hc_booking_technician" FOREIGN KEY ("assigned_technician_id") REFERENCES "employees"("employee_id") ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE INDEX IF NOT EXISTS "idx_hc_booking_branch_date" ON "home_collection_booking"("branch_id", "scheduled_date");
CREATE INDEX IF NOT EXISTS "idx_hc_booking_tech_date" ON "home_collection_booking"("assigned_technician_id", "scheduled_date");
CREATE INDEX IF NOT EXISTS "idx_hc_booking_status" ON "home_collection_booking"("visit_status");
CREATE INDEX IF NOT EXISTS "idx_hc_booking_patient" ON "home_collection_booking"("patient_id");

CREATE TABLE IF NOT EXISTS "home_collection_status_log" (
    "id" BIGSERIAL NOT NULL,
    "log_id" VARCHAR(100) NOT NULL,
    "booking_id" VARCHAR(100) NOT NULL,
    "event_type" VARCHAR(50) NOT NULL,
    "from_status" VARCHAR(50),
    "to_status" VARCHAR(50),
    "technician_id" VARCHAR(100),
    "reason" TEXT,
    "notes" TEXT,
    "performed_by" VARCHAR(100),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "home_collection_status_log_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "home_collection_status_log_log_id_key" UNIQUE ("log_id"),
    CONSTRAINT "fk_hc_log_booking" FOREIGN KEY ("booking_id") REFERENCES "home_collection_booking"("booking_id") ON DELETE RESTRICT ON UPDATE NO ACTION
);

CREATE INDEX IF NOT EXISTS "idx_hc_log_booking" ON "home_collection_status_log"("booking_id", "created_at");

CREATE TABLE IF NOT EXISTS "home_collection_handover" (
    "id" BIGSERIAL NOT NULL,
    "handover_id" VARCHAR(100) NOT NULL,
    "booking_id" VARCHAR(100) NOT NULL,
    "lab_order_id" VARCHAR(100),
    "handed_over_by" VARCHAR(100),
    "handed_over_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "received_by" VARCHAR(100),
    "received_at" TIMESTAMP(6),
    "sample_condition" VARCHAR(100),
    "handover_notes" TEXT,
    "verified_sample_ids" TEXT,
    CONSTRAINT "home_collection_handover_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "home_collection_handover_handover_id_key" UNIQUE ("handover_id"),
    CONSTRAINT "fk_hc_handover_booking" FOREIGN KEY ("booking_id") REFERENCES "home_collection_booking"("booking_id") ON DELETE RESTRICT ON UPDATE NO ACTION
);

CREATE INDEX IF NOT EXISTS "idx_hc_handover_booking" ON "home_collection_handover"("booking_id");
