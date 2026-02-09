CREATE TABLE [dbo].[CompanyNotesFileTxn] (
    [CompanyNotesFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyNotesID]        INT              NOT NULL,
    [FileName]              VARCHAR (255)    NOT NULL,
    [FileType]              VARCHAR (255)    NOT NULL,
    [FileExtension]         VARCHAR (255)    NOT NULL,
    [FileContent]           VARBINARY (MAX)  NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_CompanyNotesFileTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyNotesFileTxn] PRIMARY KEY CLUSTERED ([CompanyNotesFileTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CompanyNotesFileTxn_CompanyNotes] FOREIGN KEY ([CompanyNotesID]) REFERENCES [dbo].[CompanyNotes] ([CompanyNotesID])
);


GO

