CREATE TABLE [dbo].[VMSClientNameTxn] (
    [VMSClientNameTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [XmlNamePrefix]      VARCHAR (50)     NULL,
    [ClientID]           INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [CompanyID]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VMSClientNameTxn] PRIMARY KEY CLUSTERED ([VMSClientNameTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VMSClientNameTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

