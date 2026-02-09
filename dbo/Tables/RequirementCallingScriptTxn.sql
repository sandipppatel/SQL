CREATE TABLE [dbo].[RequirementCallingScriptTxn] (
    [RequirementCallingScriptTxnID] INT            IDENTITY (1, 1) NOT NULL,
    [RequirementId]                 INT            NOT NULL,
    [CallingScriptText]             VARCHAR (2000) NOT NULL,
    [CreatedDate]                   DATETIME       NOT NULL,
    [CreatedBy]                     INT            NOT NULL,
    [ModifiedDate]                  DATETIME       NULL,
    [ModifiedBy]                    INT            NULL,
    [IsActive]                      BIT            NOT NULL,
    [CompanyId]                     TINYINT        NOT NULL,
    CONSTRAINT [PK_RequirementCallingScriptTxn] PRIMARY KEY CLUSTERED ([RequirementCallingScriptTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementCallingScriptTxn_RequirementMaster] FOREIGN KEY ([RequirementCallingScriptTxnID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementCallingScriptTxn_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

