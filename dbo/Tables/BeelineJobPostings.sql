CREATE TABLE [dbo].[BeelineJobPostings] (
    [JobPostingId]  INT           IDENTITY (1, 1) NOT NULL,
    [JobUid]        VARCHAR (100) NOT NULL,
    [ClientUID]     VARCHAR (100) NOT NULL,
    [RequirementID] INT           NULL,
    PRIMARY KEY CLUSTERED ([JobPostingId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

