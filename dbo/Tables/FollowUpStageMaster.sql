CREATE TABLE [dbo].[FollowUpStageMaster] (
    [FollowUpStageID]   INT              IDENTITY (1, 1) NOT NULL,
    [FollowUpStageText] VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FollowUpStageMaster] PRIMARY KEY CLUSTERED ([FollowUpStageID] ASC) WITH (FILLFACTOR = 90)
);


GO

