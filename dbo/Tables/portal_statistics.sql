CREATE TABLE [dbo].[portal_statistics] (
    [id]                     BIGINT          IDENTITY (1, 1) NOT NULL,
    [portal_name]            NVARCHAR (50)   NOT NULL,
    [total_jobs_scraped]     BIGINT          DEFAULT ((0)) NULL,
    [total_jobs_active]      BIGINT          DEFAULT ((0)) NULL,
    [last_successful_scrape] DATETIME2 (7)   NULL,
    [last_error_message]     NTEXT           NULL,
    [avg_jobs_per_scrape]    DECIMAL (10, 2) NULL,
    [scrape_frequency_hours] INT             DEFAULT ((24)) NULL,
    [updated_at]             DATETIME2 (7)   DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC),
    CONSTRAINT [unique_portal] UNIQUE NONCLUSTERED ([portal_name] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_portal_stats_portal_name]
    ON [dbo].[portal_statistics]([portal_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_portal_stats_last_successful_scrape]
    ON [dbo].[portal_statistics]([last_successful_scrape] ASC);


GO

