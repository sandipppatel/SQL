CREATE TABLE [dbo].[CandidateWorkExperienceTxn] (
    [CandidateWorkExperienceTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateId]                  INT              NOT NULL,
    [Company]                      NVARCHAR (100)   NOT NULL,
    [JobTitle]                     NVARCHAR (100)   NOT NULL,
    [StartDate]                    DATETIME         NOT NULL,
    [EndDate]                      DATETIME         NULL,
    [IsCurrentlyWorkingHere]       BIT              CONSTRAINT [DF_CandidateWorkExperienceTxn_IsCurrentlyWorkingHere] DEFAULT ((0)) NOT NULL,
    [Description]                  NVARCHAR (500)   NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateWorkExperienceTxn] PRIMARY KEY CLUSTERED ([CandidateWorkExperienceTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateWorkExperienceTxn_CandidateMaster] FOREIGN KEY ([CandidateId]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

