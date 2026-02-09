CREATE TABLE [dbo].[themuse_jobs] (
    [id]                BIGINT          IDENTITY (1, 1) NOT NULL,
    [job_id]            NVARCHAR (255)  NOT NULL,
    [name]              NVARCHAR (500)  NOT NULL,
    [company_name]      NVARCHAR (255)  NULL,
    [company_id]        NVARCHAR (100)  NULL,
    [publication_date]  DATETIME2 (7)   NULL,
    [short_name]        NVARCHAR (500)  NULL,
    [model_type]        NVARCHAR (50)   NULL,
    [levels]            NVARCHAR (500)  NULL,
    [locations]         NVARCHAR (2000) NULL,
    [city]              NVARCHAR (100)  NULL,
    [state]             NVARCHAR (100)  NULL,
    [location_zipcode]  NVARCHAR (20)   NULL,
    [categories]        NVARCHAR (500)  NULL,
    [tags]              NVARCHAR (MAX)  NULL,
    [refs_landing_page] NTEXT           NULL,
    [contents]          NVARCHAR (MAX)  NULL,
    [live]              BIT             NULL,
    [raw_data]          NVARCHAR (MAX)  NULL,
    [scraped_at]        DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [search_location]   NVARCHAR (255)  NULL,
    [updated_at]        DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [status]            NVARCHAR (20)   DEFAULT ('active') NULL,
    [validated_at]      DATETIME2 (7)   NULL,
    CONSTRAINT [PK_themuse_jobs_id] PRIMARY KEY CLUSTERED ([id] ASC),
    CONSTRAINT [UQ_themuse_jobs_job_id] UNIQUE NONCLUSTERED ([job_id] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_scraped_at]
    ON [dbo].[themuse_jobs]([scraped_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_status]
    ON [dbo].[themuse_jobs]([status] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_job_id]
    ON [dbo].[themuse_jobs]([job_id] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_validated_at]
    ON [dbo].[themuse_jobs]([validated_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_name]
    ON [dbo].[themuse_jobs]([name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_company_name]
    ON [dbo].[themuse_jobs]([company_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_publication_date]
    ON [dbo].[themuse_jobs]([publication_date] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_levels]
    ON [dbo].[themuse_jobs]([levels] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_categories]
    ON [dbo].[themuse_jobs]([categories] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_city]
    ON [dbo].[themuse_jobs]([city] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_state]
    ON [dbo].[themuse_jobs]([state] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_zipcode]
    ON [dbo].[themuse_jobs]([location_zipcode] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_themuse_live]
    ON [dbo].[themuse_jobs]([live] ASC);


GO

