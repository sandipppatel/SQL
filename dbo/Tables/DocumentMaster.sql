CREATE TABLE [dbo].[DocumentMaster] (
    [DocumentID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DocumentName] VARCHAR (255)    NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_DocumentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocumentMaster] PRIMARY KEY CLUSTERED ([DocumentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

