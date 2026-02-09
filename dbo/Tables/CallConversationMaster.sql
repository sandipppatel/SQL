CREATE TABLE [dbo].[CallConversationMaster] (
    [CallConversationMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CallConversationText]     VARCHAR (250)    NOT NULL,
    [CompanyID]                TINYINT          NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CallConversationMaster] PRIMARY KEY CLUSTERED ([CallConversationMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

