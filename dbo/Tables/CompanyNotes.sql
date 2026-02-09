CREATE TABLE [dbo].[CompanyNotes] (
    [CompanyNotesID]      INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]           INT              NOT NULL,
    [Notes]               VARCHAR (MAX)    NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_CompanyNotes_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyContactTxnID] INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyNotes] PRIMARY KEY CLUSTERED ([CompanyNotesID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CompanyNotes_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

