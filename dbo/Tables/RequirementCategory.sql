CREATE TABLE [dbo].[RequirementCategory] (
    [RequirementCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]         INT              NULL,
    [PrimaryCategoryID]     INT              NULL,
    [SecondaryCategoryID]   INT              NULL,
    [TertiaryCategoryID]    INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__RequirementCategory__C67764EC6F9DC8BF] PRIMARY KEY CLUSTERED ([RequirementCategoryID] ASC) WITH (FILLFACTOR = 80),
    CONSTRAINT [FK__RequirementCategory__267A6526] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

