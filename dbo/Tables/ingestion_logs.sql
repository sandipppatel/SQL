CREATE TABLE [dbo].[ingestion_logs] (
    [id]            BIGINT         IDENTITY (1, 1) NOT NULL,
    [portal_name]   NVARCHAR (50)  NOT NULL,
    [start_time]    DATETIME2 (7)  NOT NULL,
    [end_time]      DATETIME2 (7)  NULL,
    [jobs_scraped]  INT            DEFAULT ((0)) NULL,
    [jobs_inserted] INT            DEFAULT ((0)) NULL,
    [jobs_updated]  INT            DEFAULT ((0)) NULL,
    [jobs_skipped]  INT            DEFAULT ((0)) NULL,
    [errors_count]  INT            DEFAULT ((0)) NULL,
    [status]        NVARCHAR (20)  DEFAULT ('running') NULL,
    [error_message] NTEXT          NULL,
    [search_params] NVARCHAR (MAX) NULL,
    [created_at]    DATETIME2 (7)  DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC),
    CHECK ([status]='failed' OR [status]='completed' OR [status]='running')
);


GO

CREATE NONCLUSTERED INDEX [idx_ingestion_portal_name]
    ON [dbo].[ingestion_logs]([portal_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_ingestion_status]
    ON [dbo].[ingestion_logs]([status] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_ingestion_start_time]
    ON [dbo].[ingestion_logs]([start_time] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_ingestion_created_at]
    ON [dbo].[ingestion_logs]([created_at] ASC);


GO

