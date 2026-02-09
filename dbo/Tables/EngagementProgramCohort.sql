CREATE TABLE [dbo].[EngagementProgramCohort] (
    [EngagementProgramCohortID] INT              IDENTITY (1, 1) NOT NULL,
    [CohortName]                VARCHAR (200)    NULL,
    [CompanyID]                 INT              NOT NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementProgramCohort] PRIMARY KEY CLUSTERED ([EngagementProgramCohortID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EngagementProgramCohort_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

