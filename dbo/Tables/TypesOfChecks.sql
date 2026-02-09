CREATE TABLE [dbo].[TypesOfChecks] (
    [TypeOfCheckID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientCheckID] INT              NOT NULL,
    [TypeOfCheck]   VARCHAR (2000)   NOT NULL,
    [TOCSummary]    VARCHAR (MAX)    NULL,
    [CreatedBy]     INT              NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [ModifiedBy]    INT              NULL,
    [ModifiedDate]  DATETIME         NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_TypesOfChecks_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TypesOfChecks] PRIMARY KEY CLUSTERED ([TypeOfCheckID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_TypesOfChecks_ClientChecks] FOREIGN KEY ([ClientCheckID]) REFERENCES [dbo].[ClientChecks] ([ClientCheckID])
);


GO

