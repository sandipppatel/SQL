CREATE TABLE [dbo].[CallScriptScreenMaster] (
    [CallScriptScreenID]               INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallScriptID]                     INT              NOT NULL,
    [CallScriptScreenTitle]            VARCHAR (100)    NOT NULL,
    [CallScriptScreenDescription]      VARCHAR (500)    NULL,
    [CallScriptScreenContent]          VARCHAR (MAX)    NULL,
    [CallScriptScreenConversationText] VARCHAR (500)    NULL,
    [IsStartUpScreen]                  BIT              NOT NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_CallScriptScreenMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CallScriptScreenMaster] PRIMARY KEY CLUSTERED ([CallScriptScreenID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CallScriptScreenMaster_CallScriptMaster] FOREIGN KEY ([CallScriptID]) REFERENCES [dbo].[CallScriptMaster] ([CallScriptID])
);


GO

