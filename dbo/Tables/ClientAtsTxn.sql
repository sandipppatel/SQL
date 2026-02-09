CREATE TABLE [dbo].[ClientAtsTxn] (
    [ClientAtsTxnID]  INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]        INT              NOT NULL,
    [MappingClientID] INT              NOT NULL,
    [CompanyID]       INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_ClientAtsTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

