CREATE TABLE [dbo].[UserRequirementActivityTxn] (
    [UserRequirementActivityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                       INT              NOT NULL,
    [RequirementID]                INT              NOT NULL,
    [JobActivityTypeID]            TINYINT          NOT NULL,
    [JobActivityDate]              DATETIME         CONSTRAINT [DF_UserRequirementActivityTxn_JobActivityDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]                    INT              CONSTRAINT [DF_UserRequirementActivityTxn_CompanyID] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserRequirementActivityTxn] PRIMARY KEY CLUSTERED ([UserRequirementActivityTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserRequirementActivityTxn_JobActivityType] FOREIGN KEY ([JobActivityTypeID]) REFERENCES [dbo].[JobActivityType] ([JobActivityTypeID]),
    CONSTRAINT [FK_UserRequirementActivityTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_UserRequirementActivityTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

