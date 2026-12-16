CREATE TABLE IF NOT EXISTS "Employee" (
	"id" serial NOT NULL UNIQUE,
	"first_name" text NOT NULL,
	"last_name" text NOT NULL,
	"prefer_name" text,
	"personal_email" text NOT NULL,
	"work_email" text NOT NULL UNIQUE,
	"personal_phone" text NOT NULL,
	"text_contact" boolean NOT NULL DEFAULT false,
	"street_address" text NOT NULL,
	"city" text NOT NULL,
	"state" text NOT NULL DEFAULT 'IL',
	"zipcode" text NOT NULL,
	"dob" date NOT NULL,
	"image_path" text NOT NULL,
	"role" text NOT NULL,
	"role_type" text NOT NULL,
	"active_status" boolean NOT NULL DEFAULT true,
	"joined_date" date NOT NULL,
	PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Client" (
	"id" serial NOT NULL UNIQUE,
	"first_name" text NOT NULL,
	"last_name" text NOT NULL,
	"prefer_name" text,
	"email" text NOT NULL UNIQUE,
	"phone" text NOT NULL,
	"text_contact" boolean NOT NULL DEFAULT false,
	"street_address" text NOT NULL,
	"city" text NOT NULL,
	"state" text NOT NULL DEFAULT 'IL',
	"zipcode" text NOT NULL,
	"birthday" text NOT NULL,
	"last_active" date NOT NULL,
	"account_created" date NOT NULL,
	PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Product" (
	"id" serial NOT NULL UNIQUE,
	"name" text NOT NULL,
	"cost" integer NOT NULL,
	"sell_price" integer,
	"manufacturer" text NOT NULL,
	"type" text NOT NULL,
	"perishable" boolean NOT NULL DEFAULT true,
	PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "product_lots" (
	"lot_id" serial NOT NULL UNIQUE,
	"product_id" integer NOT NULL UNIQUE,
	"recieved_date" date NOT NULL,
	"expire_date" date,
	"qty" integer NOT NULL DEFAULT 1,
	PRIMARY KEY ("lot_id", "product_id")
);

CREATE TABLE IF NOT EXISTS "Payment" (
	"payment_id" serial NOT NULL UNIQUE,
	"payment_datetime" timestamp without time zone NOT NULL,
	"payment_type" text NOT NULL,
	"card_type" text,
	"amount" integer NOT NULL,
	PRIMARY KEY ("payment_id")
);

CREATE TABLE IF NOT EXISTS "Reciept" (
	"id" serial NOT NULL UNIQUE,
	"cust_id" integer NOT NULL,
	"emp_id" integer NOT NULL,
	"receipt_datetime" timestamp without time zone NOT NULL,
	"billing_zipcode" text NOT NULL,
	"receipt_total" integer NOT NULL,
	"payment_id" integer NOT NULL,
	PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Service" (
	"id" serial NOT NULL UNIQUE,
	"name" text NOT NULL,
	"time_to_complete" integer NOT NULL DEFAULT 20,
	"price" integer NOT NULL,
	PRIMARY KEY ("id")
);

-- Composite PK - receipt id, product id
CREATE TABLE IF NOT EXISTS "ReceiptLineProduct" (
	"receipt_id" integer NOT NULL,
	"product_id" integer NOT NULL,
	"qty_used" integer NOT NULL DEFAULT 1,
	PRIMARY KEY ("receipt_id", "product_id")
);

-- Composite PK - receipt id, product id
CREATE TABLE IF NOT EXISTS "ReceiptLineService" (
	"receipt_id" integer NOT NULL,
	"service_id" integer NOT NULL,
	"time_taken_multiplier" integer NOT NULL DEFAULT 1,
	PRIMARY KEY ("receipt_id", "service_id")
);

CREATE TABLE IF NOT EXISTS "Review" (
	"id" serial NOT NULL UNIQUE,
	"client_id" integer NOT NULL,
	"review_rating" integer NOT NULL,
	"review_text" text,
	"review_date" date NOT NULL,
	PRIMARY KEY ("id")
);

-- Technically you can setup foreign keys directly during creation
-- This fails if the table order is not perfect though so better to alter
ALTER TABLE "product_lots" ADD CONSTRAINT "product_lots_fk1" FOREIGN KEY ("product_id") REFERENCES "Product"("id");
ALTER TABLE "Reciept" ADD CONSTRAINT "Reciept_fk1" FOREIGN KEY ("cust_id") REFERENCES "Client"("id");
ALTER TABLE "Reciept" ADD CONSTRAINT "Reciept_fk2" FOREIGN KEY ("emp_id") REFERENCES "Employee"("id");
ALTER TABLE "Reciept" ADD CONSTRAINT "Reciept_fk6" FOREIGN KEY ("payment_id") REFERENCES "Payment"("payment_id");
ALTER TABLE "ReceiptLineProduct" ADD CONSTRAINT "ReceiptLineProduct_fk0" FOREIGN KEY ("receipt_id") REFERENCES "Reciept"("id");
ALTER TABLE "ReceiptLineProduct" ADD CONSTRAINT "ReceiptLineProduct_fk1" FOREIGN KEY ("product_id") REFERENCES "Product"("id");
ALTER TABLE "ReceiptLineService" ADD CONSTRAINT "ReceiptLineService_fk0" FOREIGN KEY ("receipt_id") REFERENCES "Reciept"("id");
ALTER TABLE "ReceiptLineService" ADD CONSTRAINT "ReceiptLineService_fk1" FOREIGN KEY ("service_id") REFERENCES "Service"("id");
ALTER TABLE "Review" ADD CONSTRAINT "Review_fk1" FOREIGN KEY ("client_id") REFERENCES "Client"("id");

-- Secondary way to add comments (to ensure they show up in GUI)
COMMENT ON COLUMN "Employee"."text_contact" IS 'True if they have opted-in for text contact, False if not';
COMMENT ON COLUMN "Employee"."zipcode" IS 'We don''t store the final 4 - those are auto-generated when needed so just need the base 5 numbers';
COMMENT ON COLUMN "Employee"."image_path" IS 'Could store image using BYTEA type or a large object but storing the relative path and name for loading within programs';
COMMENT ON COLUMN "Employee"."role" IS 'This might be split out into another table if we get more than a few roles';
COMMENT ON COLUMN "Employee"."role_type" IS 'Check: admin, contractor, or standard';
COMMENT ON COLUMN "Employee"."active_status" IS 'shows if employee is active or on vacation or otherwise unavialable';
COMMENT ON COLUMN "Client"."text_contact" IS 'True if they have opted-in for text contact, False if not';
COMMENT ON COLUMN "Client"."zipcode" IS 'We don''t store the final 4 - those are auto-generated when needed so just need the base 5 numbers';
COMMENT ON COLUMN "Client"."birthday" IS 'Saved as ##/## or 2 digit month with 2 digit day - for promotions';
COMMENT ON COLUMN "Client"."last_active" IS 'last scheduled appointment or interaction';
COMMENT ON COLUMN "Product"."sell_price" IS 'Not all product is sold';
COMMENT ON COLUMN "Product"."perishable" IS 'Does it expire or is it a chair or brush?';
COMMENT ON COLUMN "product_lots"."expire_date" IS 'not all things expire';
COMMENT ON COLUMN "Payment"."payment_type" IS 'Check for: Cash, Card, Check';
COMMENT ON COLUMN "Payment"."card_type" IS 'Cash & Check will be blank - for card check: gift, visa, master, discover, google, samsung, apple';
COMMENT ON COLUMN "Reciept"."billing_zipcode" IS 'This can be the same as client or different';
COMMENT ON COLUMN "Service"."time_to_complete" IS 'In minutes';
COMMENT ON TABLE "ReceiptLineProduct" IS 'Composite PK - receipt id, product id';
COMMENT ON TABLE "ReceiptLineService" IS 'Composite PK - receipt id, product id';
COMMENT ON COLUMN "ReceiptLineService"."time_taken_multiplier" IS 'if it takes 30 minutes and we take 50 that''s x2';
COMMENT ON COLUMN "Review"."review_rating" IS 'Add constraint - between 1 and 5';