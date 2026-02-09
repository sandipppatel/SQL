CREATE TABLE [dbo].[DomainExcludeMaster] (
    [DomainExcludeID] INT              IDENTITY (1, 1) NOT NULL,
    [DomainName]      VARCHAR (255)    NULL,
    [IsActive]        BIT              DEFAULT ((1)) NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([DomainExcludeID] ASC) WITH (FILLFACTOR = 90)
);


GO

