create type "public"."entity_type_enum" as enum ('marca', 'persona', 'producto');

create type "public"."platform_type_enum" as enum ('x', 'instagram', 'fb', 'tiktok', 'youtube');

create type "public"."post_type_enum" as enum ('propio', 'tercero', 'respuesta');

create type "public"."relevance_type_enum" as enum ('mencion', 'propio');

create type "public"."type_query_enum" as enum ('mencion_tercero', 'respuesta_a_tercero', 'post_propio', 'respuesta_a_propio', 'query');

create table "public"."authors" (
    "id" uuid not null default gen_random_uuid(),
    "platform" platform_type_enum not null,
    "platform_specific_id" text not null,
    "username" text,
    "display_name" text,
    "profile_image_url" text,
    "bio" text,
    "location" text,
    "website_url" text,
    "followers_count" integer default 0,
    "following_count" integer default 0,
    "posts_count" integer default 0,
    "account_created_at" timestamp with time zone,
    "is_verified" boolean default false,
    "last_scraped_at" timestamp with time zone,
    "created_at" timestamp with time zone default now()
);


create table "public"."clients" (
    "id" uuid not null default gen_random_uuid(),
    "name" text not null,
    "details" jsonb,
    "created_at" timestamp with time zone default now()
);


create table "public"."comments" (
    "id" uuid not null default gen_random_uuid(),
    "post_id" uuid not null,
    "platform_specific_id" text not null,
    "content" text,
    "author_id" text,
    "author_name" text,
    "published_at" timestamp with time zone not null,
    "sentiment_score" integer,
    "category" text,
    "created_at" timestamp with time zone default now()
);


create table "public"."entities" (
    "id" uuid not null default gen_random_uuid(),
    "client_id" uuid not null,
    "name" text not null,
    "type" entity_type_enum not null,
    "handle_x" text,
    "handle_instagram" text,
    "handle_fb" text,
    "handle_tiktok" text,
    "handle_youtube" text,
    "created_at" timestamp with time zone default now(),
    "id_x" text
);


create table "public"."entity_keywords" (
    "entity_id" uuid not null,
    "keyword_id" uuid not null
);


create table "public"."job_tracker" (
    "job_id" uuid not null default gen_random_uuid(),
    "total_tasks" integer not null,
    "completed_tasks" integer not null default 0,
    "status" text default 'running'::text,
    "parameters" jsonb,
    "created_at" timestamp with time zone default now(),
    "completed_at" timestamp with time zone,
    "final_step_triggered" boolean not null default false
);


create table "public"."keywords" (
    "id" uuid not null default gen_random_uuid(),
    "keyword_text" text not null,
    "created_at" timestamp with time zone default now()
);


create table "public"."post_entities" (
    "post_id" uuid not null,
    "entity_id" uuid not null,
    "relevance_type" relevance_type_enum
);


create table "public"."posts" (
    "id" uuid not null default gen_random_uuid(),
    "platform" platform_type_enum not null,
    "platform_specific_id" text not null,
    "url" text not null,
    "content" text,
    "author_id" text,
    "author_name" text,
    "published_at" timestamp with time zone not null,
    "type" post_type_enum not null,
    "parent_post_id" uuid,
    "platform_data" jsonb,
    "ai_analysis_summary" text,
    "ai_analysis_sentiment" numeric,
    "retrieved_at" timestamp with time zone default now(),
    "searchterm" text,
    "related_to_entity_id" uuid not null,
    "type_query" type_query_enum,
    "ai_emotion" text,
    "ai_reasoning" text
);


create table "public"."reactions" (
    "id" uuid not null default gen_random_uuid(),
    "post_id" uuid,
    "comment_id" uuid,
    "reactor_id" text not null,
    "reaction_type" text not null,
    "reacted_at" timestamp with time zone default now()
);


CREATE UNIQUE INDEX authors_pkey ON public.authors USING btree (id);

CREATE UNIQUE INDEX authors_platform_id_unique ON public.authors USING btree (platform, platform_specific_id);

CREATE UNIQUE INDEX clients_pkey ON public.clients USING btree (id);

CREATE UNIQUE INDEX comments_pkey ON public.comments USING btree (id);

CREATE UNIQUE INDEX comments_post_id_unique ON public.comments USING btree (post_id, platform_specific_id);

CREATE UNIQUE INDEX entities_pkey ON public.entities USING btree (id);

CREATE UNIQUE INDEX entity_keywords_pkey ON public.entity_keywords USING btree (entity_id, keyword_id);

CREATE INDEX idx_authors_platform_specific_id ON public.authors USING btree (platform, platform_specific_id);

CREATE INDEX idx_authors_username ON public.authors USING btree (platform, username);

CREATE INDEX idx_comments_published_at ON public.comments USING btree (published_at DESC);

CREATE INDEX idx_entities_client_id ON public.entities USING btree (client_id);

CREATE INDEX idx_job_tracker_job_id ON public.job_tracker USING btree (job_id);

CREATE INDEX idx_posts_published_at ON public.posts USING btree (published_at DESC);

CREATE UNIQUE INDEX job_tracker_pkey ON public.job_tracker USING btree (job_id);

CREATE UNIQUE INDEX keywords_keyword_text_key ON public.keywords USING btree (keyword_text);

CREATE UNIQUE INDEX keywords_pkey ON public.keywords USING btree (id);

CREATE UNIQUE INDEX post_entities_pkey ON public.post_entities USING btree (post_id, entity_id);

CREATE UNIQUE INDEX posts_pkey ON public.posts USING btree (id);

CREATE UNIQUE INDEX posts_platform_id_unique ON public.posts USING btree (platform, platform_specific_id);

CREATE UNIQUE INDEX posts_platform_platform_specific_id_key ON public.posts USING btree (platform, platform_specific_id);

CREATE UNIQUE INDEX posts_url_key ON public.posts USING btree (url);

CREATE UNIQUE INDEX reactions_pkey ON public.reactions USING btree (id);

alter table "public"."authors" add constraint "authors_pkey" PRIMARY KEY using index "authors_pkey";

alter table "public"."clients" add constraint "clients_pkey" PRIMARY KEY using index "clients_pkey";

alter table "public"."comments" add constraint "comments_pkey" PRIMARY KEY using index "comments_pkey";

alter table "public"."entities" add constraint "entities_pkey" PRIMARY KEY using index "entities_pkey";

alter table "public"."entity_keywords" add constraint "entity_keywords_pkey" PRIMARY KEY using index "entity_keywords_pkey";

alter table "public"."job_tracker" add constraint "job_tracker_pkey" PRIMARY KEY using index "job_tracker_pkey";

alter table "public"."keywords" add constraint "keywords_pkey" PRIMARY KEY using index "keywords_pkey";

alter table "public"."post_entities" add constraint "post_entities_pkey" PRIMARY KEY using index "post_entities_pkey";

alter table "public"."posts" add constraint "posts_pkey" PRIMARY KEY using index "posts_pkey";

alter table "public"."reactions" add constraint "reactions_pkey" PRIMARY KEY using index "reactions_pkey";

alter table "public"."authors" add constraint "authors_platform_id_unique" UNIQUE using index "authors_platform_id_unique";

alter table "public"."comments" add constraint "comments_post_id_fkey" FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE not valid;

alter table "public"."comments" validate constraint "comments_post_id_fkey";

alter table "public"."comments" add constraint "comments_post_id_unique" UNIQUE using index "comments_post_id_unique";

alter table "public"."comments" add constraint "comments_sentiment_score_check" CHECK (((sentiment_score >= 1) AND (sentiment_score <= 10))) not valid;

alter table "public"."comments" validate constraint "comments_sentiment_score_check";

alter table "public"."entities" add constraint "entities_client_id_fkey" FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE not valid;

alter table "public"."entities" validate constraint "entities_client_id_fkey";

alter table "public"."entity_keywords" add constraint "entity_keywords_entity_id_fkey" FOREIGN KEY (entity_id) REFERENCES entities(id) ON DELETE CASCADE not valid;

alter table "public"."entity_keywords" validate constraint "entity_keywords_entity_id_fkey";

alter table "public"."entity_keywords" add constraint "entity_keywords_keyword_id_fkey" FOREIGN KEY (keyword_id) REFERENCES keywords(id) ON DELETE CASCADE not valid;

alter table "public"."entity_keywords" validate constraint "entity_keywords_keyword_id_fkey";

alter table "public"."keywords" add constraint "keywords_keyword_text_key" UNIQUE using index "keywords_keyword_text_key";

alter table "public"."post_entities" add constraint "post_entities_entity_id_fkey" FOREIGN KEY (entity_id) REFERENCES entities(id) ON DELETE CASCADE not valid;

alter table "public"."post_entities" validate constraint "post_entities_entity_id_fkey";

alter table "public"."post_entities" add constraint "post_entities_post_id_fkey" FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE not valid;

alter table "public"."post_entities" validate constraint "post_entities_post_id_fkey";

alter table "public"."posts" add constraint "posts_parent_post_id_fkey" FOREIGN KEY (parent_post_id) REFERENCES posts(id) ON DELETE SET NULL not valid;

alter table "public"."posts" validate constraint "posts_parent_post_id_fkey";

alter table "public"."posts" add constraint "posts_platform_id_unique" UNIQUE using index "posts_platform_id_unique";

alter table "public"."posts" add constraint "posts_platform_platform_specific_id_key" UNIQUE using index "posts_platform_platform_specific_id_key";

alter table "public"."posts" add constraint "posts_related_to_entity_id_fkey" FOREIGN KEY (related_to_entity_id) REFERENCES entities(id) not valid;

alter table "public"."posts" validate constraint "posts_related_to_entity_id_fkey";

alter table "public"."posts" add constraint "posts_url_key" UNIQUE using index "posts_url_key";

alter table "public"."reactions" add constraint "reaction_target_check" CHECK (((post_id IS NOT NULL) OR (comment_id IS NOT NULL))) not valid;

alter table "public"."reactions" validate constraint "reaction_target_check";

alter table "public"."reactions" add constraint "reactions_comment_id_fkey" FOREIGN KEY (comment_id) REFERENCES comments(id) ON DELETE CASCADE not valid;

alter table "public"."reactions" validate constraint "reactions_comment_id_fkey";

alter table "public"."reactions" add constraint "reactions_post_id_fkey" FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE not valid;

alter table "public"."reactions" validate constraint "reactions_post_id_fkey";


