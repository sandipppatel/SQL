CREATE TABLE [dbo].[jooble_jobs] (
    [id]               BIGINT         IDENTITY (1, 1) NOT NULL,
    [job_id]           NVARCHAR (255) NOT NULL,
    [title]            NVARCHAR (500) NOT NULL,
    [location]         NVARCHAR (255) NULL,
    [city]             NVARCHAR (100) NULL,
    [state]            NVARCHAR (100) NULL,
    [location_zipcode] NVARCHAR (20)  NULL,
    [snippet]          NVARCHAR (MAX) NULL,
    [salary]           NVARCHAR (100) NULL,
    [source]           NVARCHAR (100) NULL,
    [type]             NVARCHAR (50)  NULL,
    [link]             NVARCHAR (MAX) NULL,
    [company]          NVARCHAR (255) NULL,
    [updated]          DATETIME2 (7)  NULL,
    [scraped_at]       DATETIME2 (7)  DEFAULT (getdate()) NULL,
    [search_keywords]  NVARCHAR (255) NULL,
    [search_location]  NVARCHAR (255) NULL,
    [country]          NVARCHAR (100) DEFAULT ('US') NULL,
    [raw_data]         NVARCHAR (MAX) NULL,
    [updated_at]       DATETIME2 (7)  DEFAULT (getdate()) NULL,
    [status]           NVARCHAR (20)  DEFAULT ('active') NULL,
    [validated_at]     DATETIME2 (7)  NULL,
    [link_hash]        AS             (CONVERT([nvarchar](64),hashbytes('SHA2_256',isnull([link],'')),(2))) PERSISTED,
    PRIMARY KEY CLUSTERED ([id] ASC),
    CONSTRAINT [unique_jooble_job] UNIQUE NONCLUSTERED ([job_id] ASC, [link_hash] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_updated]
    ON [dbo].[jooble_jobs]([updated] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_scraped_at]
    ON [dbo].[jooble_jobs]([scraped_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_title]
    ON [dbo].[jooble_jobs]([title] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_status]
    ON [dbo].[jooble_jobs]([status] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_validated_at]
    ON [dbo].[jooble_jobs]([validated_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_location]
    ON [dbo].[jooble_jobs]([location] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_city]
    ON [dbo].[jooble_jobs]([city] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_state]
    ON [dbo].[jooble_jobs]([state] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_zipcode]
    ON [dbo].[jooble_jobs]([location_zipcode] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_company]
    ON [dbo].[jooble_jobs]([company] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_source]
    ON [dbo].[jooble_jobs]([source] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_jooble_type]
    ON [dbo].[jooble_jobs]([type] ASC);


GO

