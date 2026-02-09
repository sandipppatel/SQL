CREATE TABLE [dbo].[SmartUserRankOnRequirement] (
    [RequirementID] INT              NOT NULL,
    [UserID]        INT              NOT NULL,
    [SmartRank]     INT              NOT NULL,
    [Score]         DECIMAL (9, 2)   NOT NULL,
    [ModifiedDate]  DATETIME         NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

CREATE NONCLUSTERED INDEX [IX_SmartUserRankOnRequirement_RequirementID]
    ON [dbo].[SmartUserRankOnRequirement]([RequirementID] ASC)
    INCLUDE([ModifiedDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

