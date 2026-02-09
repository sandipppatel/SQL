CREATE TABLE [dbo].[DomainMaster] (
    [DomainID]    INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]    INT              NOT NULL,
    [EmailDomain] VARCHAR (255)    NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([DomainID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

