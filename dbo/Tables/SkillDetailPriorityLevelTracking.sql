CREATE TABLE [dbo].[SkillDetailPriorityLevelTracking] (
    [SkillDetailPriorityLevelTrackingID] INT             IDENTITY (1, 1) NOT NULL,
    [SkillDetailID]                      NVARCHAR (1000) NULL,
    [DateTime]                           DATETIME        DEFAULT (getdate()) NULL,
    [SPName]                             NVARCHAR (250)  NULL,
    PRIMARY KEY CLUSTERED ([SkillDetailPriorityLevelTrackingID] ASC) WITH (FILLFACTOR = 85)
);


GO

