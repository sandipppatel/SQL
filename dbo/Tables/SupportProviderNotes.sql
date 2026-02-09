CREATE TABLE [dbo].[SupportProviderNotes] (
    [SupportProviderNotesID]      INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderID]           INT              NOT NULL,
    [Notes]                       VARCHAR (MAX)    NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_SupportProviderNotes_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [SupportProviderContactTxnID] INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderNotes] PRIMARY KEY CLUSTERED ([SupportProviderNotesID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderNotes_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

