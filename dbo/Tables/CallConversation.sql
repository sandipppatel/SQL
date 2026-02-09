CREATE TABLE [dbo].[CallConversation] (
    [CallConversationID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallConversationText] VARCHAR (MAX)    NULL,
    [CallSummary]          VARCHAR (MAX)    NULL,
    [TemplateID]           INT              NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_CallConversation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [IsNotRespond]         BIT              CONSTRAINT [DF__CallConve__IsNot__3D84A7E5] DEFAULT ((0)) NULL,
    CONSTRAINT [PK_CallConversation] PRIMARY KEY CLUSTERED ([CallConversationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CallConversation_TemplateMaster] FOREIGN KEY ([TemplateID]) REFERENCES [dbo].[TemplateMaster] ([TemplateID])
);


GO

