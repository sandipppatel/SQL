CREATE TABLE [dbo].[ExpenseMaster] (
    [ExpenseMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]        INT              NOT NULL,
    [CandidateID]     INT              NOT NULL,
    [RequirementID]   INT              NOT NULL,
    [Purpose]         VARCHAR (1000)   NULL,
    [PayFrom]         DATE             NULL,
    [PayTo]           DATE             NULL,
    [AdvanceTaken]    DECIMAL (8, 2)   NULL,
    [MainComment]     VARCHAR (1000)   NULL,
    [CreateDate]      DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [TotalExpense]    DECIMAL (10, 2)  NULL,
    [IsUpdate]        BIT              NULL,
    [IsActive]        BIT              NULL,
    [QBTimesheetID]   INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseMaster] PRIMARY KEY CLUSTERED ([ExpenseMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ExpenseMaster_CandidateID_to_CandidateMaster_CandidateID] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [ExpenseMaster_RequirementID_to_RequirementMaster_RequirementID] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [ExpenseMaster.ClientID_to_ClientMaster.ClientID] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [ExpenseMaster.ModifyBy_UserMaster.userID] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_ExpenseMaster_QBTimesheet] FOREIGN KEY ([QBTimesheetID]) REFERENCES [dbo].[QBTimesheet] ([QBTimesheetID])
);


GO

