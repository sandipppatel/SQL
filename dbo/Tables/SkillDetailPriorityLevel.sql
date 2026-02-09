CREATE TABLE [dbo].[SkillDetailPriorityLevel] (
    [SkillDetailPriorityLevelID] INT              IDENTITY (1, 1) NOT NULL,
    [SkillDetailID]              INT              NULL,
    [PriorityLevel]              INT              NULL,
    [CreatedDate]                DATETIME         NULL,
    [ModifiedDate]               DATETIME         NULL,
    [UserID]                     INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SkillDetailPriorityLevelID] ASC) WITH (FILLFACTOR = 85),
    FOREIGN KEY ([SkillDetailID]) REFERENCES [dbo].[SkillDetail] ([SkillDetailID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SkillDetailPriorityLevel_SkillDetailID]
    ON [dbo].[SkillDetailPriorityLevel]([SkillDetailID] ASC) WITH (FILLFACTOR = 85);


GO

