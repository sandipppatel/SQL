CREATE TABLE [dbo].[careerjet_jobs] (
    [id]              BIGINT         IDENTITY (1, 1) NOT NULL,
    [job_id]          NVARCHAR (255) NOT NULL,
    [title]           NVARCHAR (500) NOT NULL,
    [locations]       NVARCHAR (255) NULL,
    [description]     NTEXT          NULL,
    [salary]          NVARCHAR (100) NULL,
    [site]            NVARCHAR (100) NULL,
    [url]             NVARCHAR (MAX) NULL,
    [company]         NVARCHAR (255) NULL,
    [date]            DATETIME2 (7)  NULL,
    [scraped_at]      DATETIME2 (7)  DEFAULT (getdate()) NULL,
    [search_keywords] NVARCHAR (255) NULL,
    [search_location] NVARCHAR (255) NULL,
    [state]           NVARCHAR (100) NULL,
    [city]            NVARCHAR (100) NULL,
    [country]         NVARCHAR (100) DEFAULT ('United States') NULL,
    [total_hits]      INT            DEFAULT ((0)) NULL,
    [raw_data]        NVARCHAR (MAX) NULL,
    [updated_at]      DATETIME2 (7)  DEFAULT (getdate()) NULL,
    [url_hash]        AS             (CONVERT([nvarchar](64),hashbytes('SHA2_256',isnull([url],'')),(2))) PERSISTED,
    PRIMARY KEY CLUSTERED ([id] ASC),
    CONSTRAINT [unique_careerjet_job] UNIQUE NONCLUSTERED ([job_id] ASC, [url_hash] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_locations]
    ON [dbo].[careerjet_jobs]([locations] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_title]
    ON [dbo].[careerjet_jobs]([title] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_company]
    ON [dbo].[careerjet_jobs]([company] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_site]
    ON [dbo].[careerjet_jobs]([site] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_state]
    ON [dbo].[careerjet_jobs]([state] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_city]
    ON [dbo].[careerjet_jobs]([city] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_date]
    ON [dbo].[careerjet_jobs]([date] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_careerjet_scraped_at]
    ON [dbo].[careerjet_jobs]([scraped_at] ASC);


GO

