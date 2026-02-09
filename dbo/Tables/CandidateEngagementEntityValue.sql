CREATE TABLE [dbo].[CandidateEngagementEntityValue] (
    [CandidateEngagementEntityValueID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateEngagementID]            INT              NOT NULL,
    [CompanyEngagementModuleEntryID]   INT              NOT NULL,
    [EntityValue]                      VARCHAR (2000)   NOT NULL,
    [IsActive]                         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                        INT              NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEngagementEntityValue] PRIMARY KEY CLUSTERED ([CandidateEngagementEntityValueID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

