CREATE TABLE [dbo].[ResumeParserJSONMaster] (
    [ResumeParserID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]    INT              NULL,
    [CreatedDate]    DATETIME         NULL,
    [UserId]         INT              NOT NULL,
    [ParsedBy]       VARCHAR (10)     NOT NULL,
    [JSONData]       NVARCHAR (MAX)   NULL,
    [ResumeName]     VARCHAR (200)    NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ResumeParserID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([UserId]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_ResumeName]
    ON [dbo].[ResumeParserJSONMaster]([ResumeName] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[ResumeParserJSONMaster]([CandidateID] ASC) WITH (FILLFACTOR = 85);


GO

