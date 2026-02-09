CREATE TABLE [dbo].[SkillSourceCleanup] (
    [ID]         INT              IDENTITY (1, 1) NOT NULL,
    [SkillSrcID] INT              NULL,
    [IsDel]      BIT              NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillSourceCleanup] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 85)
);


GO

