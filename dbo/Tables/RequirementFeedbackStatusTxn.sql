CREATE TABLE [dbo].[RequirementFeedbackStatusTxn] (
    [RequirementFeedbackStatusTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]                     INT              NOT NULL,
    [RequirementFeedbackStatusMasterId] INT              NOT NULL,
    [Comment]                           VARCHAR (1024)   NULL,
    [CreatedDate]                       DATETIME         CONSTRAINT [DF_RequirementFeedbackStatusTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                         INT              NOT NULL,
    [ModifiedDate]                      DATETIME         NULL,
    [ModifiedBy]                        INT              NULL,
    [IsMemberOrUser]                    INT              CONSTRAINT [DF_RequirementFeedbackStatusTxn_IsMemberOrUser] DEFAULT ((1)) NOT NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementFeedbackStatusTxn] PRIMARY KEY CLUSTERED ([RequirementFeedbackStatusTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementFeedbackStatusTxn_RequirementFeedbackStatusMaster] FOREIGN KEY ([RequirementFeedbackStatusMasterId]) REFERENCES [dbo].[RequirementFeedbackStatusMaster] ([RequirementFeedbackStatusMasterId]),
    CONSTRAINT [FK_RequirementFeedbackStatusTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

