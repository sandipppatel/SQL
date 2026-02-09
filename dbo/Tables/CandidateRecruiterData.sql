CREATE TABLE [dbo].[CandidateRecruiterData] (
    [CandidateRecruiterDataID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [Name]                     VARCHAR (100)    NULL,
    [Email]                    VARCHAR (255)    NULL,
    [CreatedDate]              DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CompanyID]                INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [UserID]                   INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateRecruiterDataID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

