CREATE TABLE [dbo].[CallScriptScreenSequence] (
    [CallScriptScreenSequenceID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallScriptScreenID]         INT              NOT NULL,
    [AgreeScreenSequence]        INT              NULL,
    [DisagreeScreenSequence]     INT              NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CallScriptScreenSequence_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CallScriptScreenSequence] PRIMARY KEY CLUSTERED ([CallScriptScreenSequenceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CallScriptScreenSequence_CallScriptScreenMaster] FOREIGN KEY ([CallScriptScreenID]) REFERENCES [dbo].[CallScriptScreenMaster] ([CallScriptScreenID])
);


GO

