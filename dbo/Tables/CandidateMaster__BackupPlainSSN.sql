CREATE TABLE [dbo].[CandidateMaster__BackupPlainSSN] (
    [ID]            INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]   INT              NULL,
    [PlainSSN]      VARCHAR (1000)   NULL,
    [PlainPassword] VARCHAR (1000)   NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

