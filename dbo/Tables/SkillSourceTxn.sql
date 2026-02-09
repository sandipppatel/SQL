CREATE TABLE [dbo].[SkillSourceTxn] (
    [SkillSourceTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillID]          INT              NOT NULL,
    [SkillSourceID]    INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillSourceTxn] PRIMARY KEY CLUSTERED ([SkillSourceTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

