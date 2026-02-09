CREATE TABLE [dbo].[RequirementEmailNotificationToHMLogTxn] (
    [RequirementEmailNotificationToHMID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailNotificationToUserID]          INT              NOT NULL,
    [RequirementID]                      INT              NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementEmailNotificationToHMLogTxn] PRIMARY KEY CLUSTERED ([RequirementEmailNotificationToHMID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [PK_RequirementEmailNotificationToHMLogTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

