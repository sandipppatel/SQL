CREATE TABLE [dbo].[BeelineJobPostingsJson] (
    [JobUid]    NVARCHAR (100) NOT NULL,
    [JsonData]  NVARCHAR (MAX) NULL,
    [CreatedAt] DATETIME       DEFAULT (getdate()) NULL
);


GO

