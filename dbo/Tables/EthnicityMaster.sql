CREATE TABLE [dbo].[EthnicityMaster] (
    [EthnicityID]   INT              IDENTITY (1, 1) NOT NULL,
    [EthnicityText] VARCHAR (50)     NOT NULL,
    [CompanyID]     INT              NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EthnicityMaster] PRIMARY KEY CLUSTERED ([EthnicityID] ASC) WITH (FILLFACTOR = 90)
);


GO

