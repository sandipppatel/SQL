CREATE TABLE [dbo].[RequirementVoiceNoteTxn] (
    [RequirementVoiceNoteTxnID] INT             IDENTITY (1, 1) NOT NULL,
    [RequirementID]             INT             NULL,
    [UserID]                    INT             NOT NULL,
    [Path]                      NVARCHAR (1000) NOT NULL,
    [IsActive]                  BIT             NOT NULL,
    [CreatedBy]                 INT             NOT NULL,
    [CreatedDate]               DATETIME        NOT NULL,
    [ModifiedBy]                INT             NULL,
    [ModifiedDate]              DATETIME        NULL,
    [ScreenType]                INT             NULL,
    [CombinationID]             INT             NULL,
    [SummaryMsg]                VARCHAR (700)   NULL,
    [SmsText]                   VARCHAR (700)   NULL,
    CONSTRAINT [PK_RequirementVoiceNoteTxn] PRIMARY KEY CLUSTERED ([RequirementVoiceNoteTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementVoiceNoteTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

