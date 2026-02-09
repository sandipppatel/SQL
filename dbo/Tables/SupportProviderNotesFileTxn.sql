CREATE TABLE [dbo].[SupportProviderNotesFileTxn] (
    [SupportProviderNotesFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderNotesID]        INT              NOT NULL,
    [FileName]                      VARCHAR (255)    NOT NULL,
    [FileType]                      VARCHAR (255)    NOT NULL,
    [FileExtension]                 VARCHAR (255)    NOT NULL,
    [FileContent]                   VARBINARY (MAX)  NOT NULL,
    [IsActive]                      BIT              CONSTRAINT [DF_SupportProviderNotesFileTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderNotesFileTxn] PRIMARY KEY CLUSTERED ([SupportProviderNotesFileTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderNotesFileTxn_SupportProviderNotes] FOREIGN KEY ([SupportProviderNotesID]) REFERENCES [dbo].[SupportProviderNotes] ([SupportProviderNotesID])
);


GO

