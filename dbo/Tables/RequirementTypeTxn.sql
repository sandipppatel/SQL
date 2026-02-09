CREATE TABLE [dbo].[RequirementTypeTxn] (
    [RequirementTypeTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementId]        INT              NOT NULL,
    [CandidateTypeId]      TINYINT          NOT NULL,
    [UserID]               INT              NULL,
    [ModifiedBy]           INT              NULL,
    [CreatedDate]          DATETIME         NULL,
    [ModifiedDate]         DATETIME         NULL,
    [RequirementNotes]     VARCHAR (300)    NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementTypeTxn] PRIMARY KEY CLUSTERED ([RequirementTypeTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_RequirementType_RequirementMaster] FOREIGN KEY ([RequirementId]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementTypeTxn_CandidateTypeMaster] FOREIGN KEY ([CandidateTypeId]) REFERENCES [dbo].[CandidateTypeMaster] ([CandidateTypeId])
);


GO

