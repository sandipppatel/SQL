CREATE TABLE [dbo].[FollowUpTypeMaster] (
    [FollowUpTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [FollowUpTypeText] VARCHAR (50)     NOT NULL,
    [FollowUpStageID]  INT              NOT NULL,
    [CompanyID]        TINYINT          NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FollowUpTypeMaster] PRIMARY KEY CLUSTERED ([FollowUpTypeID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_FollowUpTypeMaster_FollowUpStageMaster] FOREIGN KEY ([FollowUpStageID]) REFERENCES [dbo].[FollowUpStageMaster] ([FollowUpStageID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1- interview,2 -hired ,3 -on Board', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'FollowUpTypeMaster', @level2type = N'COLUMN', @level2name = N'FollowUpStageID';


GO

