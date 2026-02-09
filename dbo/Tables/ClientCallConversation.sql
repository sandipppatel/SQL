CREATE TABLE [dbo].[ClientCallConversation] (
    [ClientCallConversationID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                 INT              NOT NULL,
    [CandidateID]              INT              NULL,
    [RequirementID]            INT              NULL,
    [ClientHiringManagerID]    INT              NULL,
    [ReasonToCall]             VARCHAR (MAX)    NOT NULL,
    [CallSummary]              VARCHAR (MAX)    NULL,
    [TemplateID]               INT              NULL,
    [ContactNumber]            VARCHAR (20)     NULL,
    [UserID]                   INT              NOT NULL,
    [CallConversationDate]     DATETIME         NOT NULL,
    [ModifiedDate]             DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [CompanyID]                INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientCallConversation] PRIMARY KEY CLUSTERED ([ClientCallConversationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientCallConversation_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

