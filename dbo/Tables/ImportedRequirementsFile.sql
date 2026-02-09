CREATE TABLE [dbo].[ImportedRequirementsFile] (
    [ImportedRequirementsFileID]   INT              IDENTITY (1, 1) NOT NULL,
    [ImportedRequirementsFilename] VARCHAR (128)    NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [Contents]                     VARBINARY (MAX)  NOT NULL,
    [FileSize]                     INT              NOT NULL,
    [UploadedBy]                   INT              NOT NULL,
    [UploadedDate]                 DATETIME         NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKImportedRequirementsFile] PRIMARY KEY CLUSTERED ([ImportedRequirementsFileID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ImportedRequirementsFile_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

