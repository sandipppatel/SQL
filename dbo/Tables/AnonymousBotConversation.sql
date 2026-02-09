CREATE TABLE [dbo].[AnonymousBotConversation] (
    [AnonymousbotConversationID] INT              IDENTITY (1, 1) NOT NULL,
    [AnonymousName]              VARCHAR (50)     NULL,
    [AnonymousEmail]             VARCHAR (50)     NULL,
    [AnonymousContact]           VARCHAR (50)     NULL,
    [JSSessionCode]              VARCHAR (50)     NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AnonymousbotConversation] PRIMARY KEY CLUSTERED ([AnonymousbotConversationID] ASC) WITH (FILLFACTOR = 90)
);


GO

