CREATE TABLE [dbo].[CandidateCallConversationTxn] (
    [CandidateCallConversationTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallConversationID]             INT              NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [RequirementID]                  INT              NULL,
    [UserID]                         INT              NOT NULL,
    [CandidateCallConversationDate]  DATETIME         NOT NULL,
    [ContactNumber]                  VARCHAR (20)     NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_CandidateCallConversationTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCallConversationTxn] PRIMARY KEY CLUSTERED ([CandidateCallConversationTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateCallConversationTxn_CallConversation] FOREIGN KEY ([CallConversationID]) REFERENCES [dbo].[CallConversation] ([CallConversationID]),
    CONSTRAINT [FK_CandidateCallConversationTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateCallConversationTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_CandidateCallConversationTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateCallConversationTxn_CandidateCallConversationDate]
    ON [dbo].[CandidateCallConversationTxn]([CandidateCallConversationDate] ASC)
    INCLUDE([CallConversationID], [CandidateID], [UserID], [RequirementID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateCallConversationTxn_CandidateID]
    ON [dbo].[CandidateCallConversationTxn]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateCallConversationTxn_CompanyID_CandidateCallConversationDate]
    ON [dbo].[CandidateCallConversationTxn]([CompanyID] ASC, [CandidateCallConversationDate] ASC)
    INCLUDE([RequirementID], [UserID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateCallConversationTxn_UserID_CandidateCallConversationDate]
    ON [dbo].[CandidateCallConversationTxn]([UserID] ASC, [CandidateCallConversationDate] ASC)
    INCLUDE([CallConversationID], [RequirementID], [CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_CompanyID]
    ON [dbo].[CandidateCallConversationTxn]([RequirementID] ASC, [CompanyID] ASC)
    INCLUDE([CandidateCallConversationTxnID], [CallConversationID], [CandidateID], [UserID], [CandidateCallConversationDate]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateCallConversationTxn_CallConversationID]
    ON [dbo].[CandidateCallConversationTxn]([CallConversationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

