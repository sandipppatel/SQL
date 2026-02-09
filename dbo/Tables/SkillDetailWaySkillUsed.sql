CREATE TABLE [dbo].[SkillDetailWaySkillUsed] (
    [SkillDetailSkillUsedID] INT              IDENTITY (1, 1) NOT NULL,
    [SkillDetailID]          INT              NULL,
    [WaySkillUsed]           VARCHAR (200)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillDetailWaySkillUsed] PRIMARY KEY CLUSTERED ([SkillDetailSkillUsedID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_SkillDetailID_SkillDetail] FOREIGN KEY ([SkillDetailID]) REFERENCES [dbo].[SkillDetail] ([SkillDetailID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SkillDetailID]
    ON [dbo].[SkillDetailWaySkillUsed]([SkillDetailID] ASC)
    INCLUDE([WaySkillUsed]) WITH (FILLFACTOR = 85);


GO

