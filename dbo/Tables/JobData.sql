CREATE TABLE [dbo].[JobData] (
    [job_title]            NVARCHAR (255) NULL,
    [job_id]               NVARCHAR (50)  NOT NULL,
    [location]             NVARCHAR (255) NULL,
    [job_type]             NVARCHAR (100) NULL,
    [department]           NVARCHAR (100) NULL,
    [posted_date]          DATE           NULL,
    [salary_range]         NVARCHAR (100) NULL,
    [experience_required]  NVARCHAR (MAX) NULL,
    [education_required]   NVARCHAR (MAX) NULL,
    [travel_required]      NVARCHAR (50)  NULL,
    [remote_type]          NVARCHAR (50)  NULL,
    [job_description]      NVARCHAR (MAX) NULL,
    [key_responsibilities] NVARCHAR (MAX) NULL,
    [requirements]         NVARCHAR (MAX) NULL,
    [what_you_get]         NVARCHAR (MAX) NULL,
    [company_description]  NVARCHAR (MAX) NULL,
    [scraped_date]         DATE           NULL,
    [page_number]          INT            NULL,
    [Links]                NVARCHAR (500) NULL,
    PRIMARY KEY CLUSTERED ([job_id] ASC)
);


GO

