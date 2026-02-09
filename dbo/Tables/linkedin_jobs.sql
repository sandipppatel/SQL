CREATE TABLE [dbo].[linkedin_jobs] (
    [id]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [job_id]               NVARCHAR (255)  NOT NULL,
    [title]                NVARCHAR (500)  NOT NULL,
    [company_name]         NVARCHAR (255)  NULL,
    [company_id]           NVARCHAR (100)  NULL,
    [location]             NVARCHAR (255)  NULL,
    [description]          NTEXT           NULL,
    [employment_type]      NVARCHAR (50)   NULL,
    [seniority_level]      NVARCHAR (50)   NULL,
    [job_functions]        NTEXT           NULL,
    [industries]           NTEXT           NULL,
    [posted_date]          DATETIME2 (7)   NULL,
    [application_deadline] DATETIME2 (7)   NULL,
    [applicant_count]      INT             NULL,
    [view_count]           INT             NULL,
    [salary_min]           DECIMAL (10, 2) NULL,
    [salary_max]           DECIMAL (10, 2) NULL,
    [salary_currency]      NVARCHAR (10)   NULL,
    [work_arrangement]     NVARCHAR (50)   NULL,
    [skills]               NTEXT           NULL,
    [raw_data]             NVARCHAR (MAX)  NULL,
    [scraped_at]           DATETIME2 (7)   DEFAULT (getdate()) NULL,
    [updated_at]           DATETIME2 (7)   DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC),
    UNIQUE NONCLUSTERED ([job_id] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_location]
    ON [dbo].[linkedin_jobs]([location] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_employment_type]
    ON [dbo].[linkedin_jobs]([employment_type] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_seniority_level]
    ON [dbo].[linkedin_jobs]([seniority_level] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_posted_date]
    ON [dbo].[linkedin_jobs]([posted_date] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_application_deadline]
    ON [dbo].[linkedin_jobs]([application_deadline] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_scraped_at]
    ON [dbo].[linkedin_jobs]([scraped_at] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_job_id]
    ON [dbo].[linkedin_jobs]([job_id] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_title]
    ON [dbo].[linkedin_jobs]([title] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_linkedin_company_name]
    ON [dbo].[linkedin_jobs]([company_name] ASC);


GO

