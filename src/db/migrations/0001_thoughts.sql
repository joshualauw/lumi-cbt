CREATE TABLE `belief_ratings` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`thought_id` integer NOT NULL,
	`value` integer NOT NULL,
	`created_at` integer NOT NULL,
	FOREIGN KEY (`thought_id`) REFERENCES `thoughts`(`id`) ON UPDATE no action ON DELETE cascade,
	CONSTRAINT "belief_ratings_value_range" CHECK("belief_ratings"."value" BETWEEN 0 AND 10)
);
--> statement-breakpoint
CREATE INDEX `belief_ratings_thought_created_idx` ON `belief_ratings` (`thought_id`,`created_at`);--> statement-breakpoint
CREATE TABLE `thoughts` (
	`id` integer PRIMARY KEY AUTOINCREMENT NOT NULL,
	`situation` text NOT NULL,
	`anxious_thought` text NOT NULL,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL
);
