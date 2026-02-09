CREATE TABLE [dbo].[usajobs_job] (
    [id]                             INT             IDENTITY (1, 1) NOT NULL,
    [position_id]                    NVARCHAR (255)  NOT NULL,
    [position_title]                 NVARCHAR (500)  NOT NULL,
    [position_uri]                   NTEXT           NULL,
    [apply_uri]                      NTEXT           NULL,
    [position_location_display]      NVARCHAR (255)  NULL,
    [city]                           NVARCHAR (100)  NULL,
    [state]                          NVARCHAR (100)  NULL,
    [location_zipcode]               NVARCHAR (20)   NULL,
    [latitude]                       DECIMAL (10, 8) NULL,
    [longitude]                      DECIMAL (11, 8) NULL,
    [organization_name]              NVARCHAR (255)  NULL,
    [department_name]                NVARCHAR (255)  NULL,
    [job_category]                   NVARCHAR (500)  NULL,
    [qualification_summary]          NTEXT           NULL,
    [position_start_date]            DATE            NULL,
    [position_end_date]              DATE            NULL,
    [position_formatted_description] NVARCHAR (MAX)  NULL,
    [user_area]                      NVARCHAR (MAX)  NULL,
    [job_summary]                    NVARCHAR (MAX)  NULL,
    [organization_codes]             NVARCHAR (255)  NULL,
    [relocation]                     NVARCHAR (10)   NULL,
    [hiring_path]                    NVARCHAR (MAX)  NULL,
    [total_openings]                 NVARCHAR (50)   NULL,
    [apply_online_url]               NTEXT           NULL,
    [detail_status_url]              NTEXT           NULL,
    [major_duties]                   NVARCHAR (MAX)  NULL,
    [education]                      NVARCHAR (MAX)  NULL,
    [raw_data]                       NVARCHAR (MAX)  NULL,
    [scraped_at]                     DATETIME2 (7)   NULL,
    [updated_at]                     DATETIME2 (7)   NULL,
    [status]                         NVARCHAR (20)   NULL,
    [validated_at]                   DATETIME2 (7)   NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
);


GO

CREATE NONCLUSTERED INDEX [IX_usajobs_main_search]
    ON [dbo].[usajobs_job]([state] ASC, [city] ASC, [job_category] ASC, [status] ASC)
    INCLUDE([position_id], [position_title], [position_end_date], [organization_name], [department_name]);


GO

CREATE NONCLUSTERED INDEX [IX_usajobs_scraped]
    ON [dbo].[usajobs_job]([scraped_at] ASC)
    INCLUDE([position_id], [state], [city], [status]);


GO

CREATE NONCLUSTERED INDEX [IX_usajobs_end_date]
    ON [dbo].[usajobs_job]([position_end_date] ASC)
    INCLUDE([position_id], [position_title], [status], [state], [city], [job_category]);


GO

CREATE NONCLUSTERED INDEX [IX_usajobs_position_title]
    ON [dbo].[usajobs_job]([position_title] ASC)
    INCLUDE([state], [city], [organization_name]);


GO

CREATE UNIQUE NONCLUSTERED INDEX [IX_usajob_position_id]
    ON [dbo].[usajobs_job]([position_id] ASC);


GO

