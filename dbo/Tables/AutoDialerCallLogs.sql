CREATE TABLE [dbo].[AutoDialerCallLogs] (
    [AutoDialerCallLogID]           INT           IDENTITY (1, 1) NOT NULL,
    [MultipleSelectionID]           INT           NULL,
    [CallStatusID]                  TINYINT       NOT NULL,
    [CallStartTime]                 DATETIME      NOT NULL,
    [CallEndTime]                   DATETIME      NULL,
    [UserID]                        INT           NOT NULL,
    [UserPhoneNumber]               VARCHAR (50)  NOT NULL,
    [CandidatePhoneNumber]          VARCHAR (50)  NOT NULL,
    [IsAnsweredByHuman]             BIT           NOT NULL,
    [RequirementCallingScriptTxnID] INT           NULL,
    [RequirementVoiceNoteTxnID]     INT           NULL,
    [TwilioCallSID]                 VARCHAR (200) NOT NULL,
    [IsActive]                      BIT           NOT NULL,
    [CreatedDate]                   DATETIME      NOT NULL,
    [CreatedBy]                     INT           NOT NULL,
    [ModifiedDate]                  DATETIME      NULL,
    [ModifiedBy]                    INT           NULL,
    CONSTRAINT [PK_AutoDialerCallLogs] PRIMARY KEY CLUSTERED ([AutoDialerCallLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_AutoDialerCallLogs_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

