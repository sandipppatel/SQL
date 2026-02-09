CREATE TABLE [dbo].[GreenhouseJobs] (
    [id]                        INT            IDENTITY (1, 1) NOT NULL,
    [Job ID]                    NVARCHAR (50)  NULL,
    [Job Title]                 NVARCHAR (255) NULL,
    [Location]                  NVARCHAR (255) NULL,
    [Posted Date]               DATETIME2 (7)  NULL,
    [Duration]                  NVARCHAR (100) NULL,
    [Shifts]                    NVARCHAR (255) NULL,
    [Skills Needed]             NVARCHAR (MAX) NULL,
    [Description]               NVARCHAR (MAX) NULL,
    [Key Responsibilities]      NVARCHAR (MAX) NULL,
    [Qualifications and Skills] NVARCHAR (MAX) NULL,
    [Apply Link]                NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([id] ASC)
);


GO

