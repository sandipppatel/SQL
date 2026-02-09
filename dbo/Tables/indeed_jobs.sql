CREATE TABLE [dbo].[indeed_jobs] (
    [id]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [job_key]               NVARCHAR (255)  NOT NULL,
    [job_title]             NVARCHAR (500)  NOT NULL,
    [company]               NVARCHAR (255)  NULL,
    [city]                  NVARCHAR (100)  NULL,
    [state]                 NVARCHAR (100)  NULL,
    [country]               NVARCHAR (100)  NULL,
    [formatted_location]    NVARCHAR (255)  NULL,
    [source]                NVARCHAR (100)  NULL,
    [date_posted]           DATE            NULL,
    [snippet]               NTEXT           NULL,
    [url]                   NTEXT           NULL,
    [latitude]              DECIMAL (10, 8) NULL,
    [longitude]             DECIMAL (11, 8) NULL,
    [job_type]              NVARCHAR (50)   NULL,
    [salary]                NVARCHAR (100)  NULL,
    [sponsored]             BIT             NULL,
    [expired]               BIT             NULL,
    [indeedapply]           BIT             NULL,
    [formattedrelativetime] NVARCHAR (100)  NULL,
    [raw_data]              NVARCHAR (MAX)  NULL,
    [scraped_at]            DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [updated_at]            DATETIME2 (7)   DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC),
    UNIQUE NONCLUSTERED ([job_key] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_job_key]
    ON [dbo].[indeed_jobs]([job_key] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_job_title]
    ON [dbo].[indeed_jobs]([job_title] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_company]
    ON [dbo].[indeed_jobs]([company] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_city]
    ON [dbo].[indeed_jobs]([city] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_state]
    ON [dbo].[indeed_jobs]([state] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_country]
    ON [dbo].[indeed_jobs]([country] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_date_posted]
    ON [dbo].[indeed_jobs]([date_posted] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_job_type]
    ON [dbo].[indeed_jobs]([job_type] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_sponsored]
    ON [dbo].[indeed_jobs]([sponsored] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_expired]
    ON [dbo].[indeed_jobs]([expired] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_indeed_scraped_at]
    ON [dbo].[indeed_jobs]([scraped_at] ASC);


GO

