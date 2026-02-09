CREATE TABLE [dbo].[adzuna_jobs] (
    [id]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [job_id]                NVARCHAR (255)  NOT NULL,
    [title]                 NVARCHAR (500)  NOT NULL,
    [description]           NVARCHAR (MAX)  NULL,
    [company_display_name]  NVARCHAR (255)  NULL,
    [company_name]          NVARCHAR (255)  NULL,
    [location_display_name] NVARCHAR (255)  NULL,
    [location_area]         NVARCHAR (255)  NULL,
    [location_country]      NVARCHAR (50)   NULL,
    [city]                  NVARCHAR (100)  NULL,
    [state]                 NVARCHAR (100)  NULL,
    [location_county]       NVARCHAR (100)  NULL,
    [location_zipcode]      NVARCHAR (20)   NULL,
    [category_tag]          NVARCHAR (100)  NULL,
    [category_label]        NVARCHAR (100)  NULL,
    [salary_min]            DECIMAL (10, 2) NULL,
    [salary_max]            DECIMAL (10, 2) NULL,
    [salary_is_predicted]   BIT             NULL,
    [contract_type]         NVARCHAR (50)   NULL,
    [contract_time]         NVARCHAR (50)   NULL,
    [created_date]          DATETIME2 (7)   NULL,
    [redirect_url]          NTEXT           NULL,
    [latitude]              DECIMAL (10, 8) NULL,
    [longitude]             DECIMAL (11, 8) NULL,
    [adref]                 NVARCHAR (255)  NULL,
    [raw_data]              NVARCHAR (MAX)  NULL,
    [scraped_at]            DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [updated_at]            DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [status]                NVARCHAR (20)   DEFAULT ('active') NULL,
    [validated_at]          DATETIME2 (7)   NULL,
    CONSTRAINT [PK_adzuna_jobs_id] PRIMARY KEY CLUSTERED ([id] ASC),
    CONSTRAINT [UQ_adzuna_jobs_job_id] UNIQUE NONCLUSTERED ([job_id] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_contract_type]
    ON [dbo].[adzuna_jobs]([contract_type] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_job_id]
    ON [dbo].[adzuna_jobs]([job_id] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_scraped_at]
    ON [dbo].[adzuna_jobs]([scraped_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_created_date]
    ON [dbo].[adzuna_jobs]([created_date] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_company_name]
    ON [dbo].[adzuna_jobs]([company_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_status]
    ON [dbo].[adzuna_jobs]([status] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_validated_at]
    ON [dbo].[adzuna_jobs]([validated_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_location]
    ON [dbo].[adzuna_jobs]([location_display_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_city]
    ON [dbo].[adzuna_jobs]([city] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_state]
    ON [dbo].[adzuna_jobs]([state] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_county]
    ON [dbo].[adzuna_jobs]([location_county] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_zipcode]
    ON [dbo].[adzuna_jobs]([location_zipcode] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_adzuna_category]
    ON [dbo].[adzuna_jobs]([category_tag] ASC);


GO

